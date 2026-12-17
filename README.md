# replaydb-api-go

Go-gRPC-Client für [replaydb](https://github.com/replay-db/replaydb) —
generiert mit `protoc-gen-go`/`protoc-gen-go-grpc` aus
[`replaydb.proto`](replaydb.proto).

## Installation

```sh
go get github.com/replay-db/replaydb-api-go
```

## Verwendung

```go
package main

import (
	"context"
	"crypto/rand"
	"encoding/json"
	"fmt"
	"log"

	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials/insecure"

	pb "github.com/replay-db/replaydb-api-go"
)

func main() {
	conn, err := grpc.NewClient("localhost:50051",
		grpc.WithTransportCredentials(insecure.NewCredentials()))
	if err != nil {
		log.Fatal(err)
	}
	defer conn.Close()
	client := pb.NewReplayDBClient(conn)

	// Events an einen Stream anfügen
	eventID := make([]byte, 16)
	_, _ = rand.Read(eventID)
	payload, _ := json.Marshal(map[string]string{"name": "Ada"})
	resp, err := client.Append(context.Background(), &pb.AppendRequest{
		Appends: []*pb.StreamAppend{{
			Stream: "user-123",
			Events: []*pb.NewEvent{{
				EventId:   eventID,
				EventType: "user.registered.v1",
				Payload:   payload,
			}},
		}},
	})
	if err != nil {
		log.Fatal(err)
	}
	fmt.Println("committet bis global_seq", resp.LastGlobalSeq)

	// Stream lesen (server-streaming)
	stream, err := client.ReadStream(context.Background(), &pb.ReadStreamRequest{
		Stream: "user-123",
	})
	if err != nil {
		log.Fatal(err)
	}
	for {
		page, err := stream.Recv()
		if err != nil {
			break
		}
		for _, ev := range page.Events {
			fmt.Println(ev.StreamVersion, ev.EventType)
		}
	}
}
```

## Umfang

Das Modul exportiert `NewReplayDBClient` sowie alle Message-Typen der
replaydb-gRPC-API: Event-Store (Append/ReadStream/ReadAll), das
bidirektionale Subscribe-Protokoll, Named Subscriptions mit Checkpoints,
WASM-Projektionen, Read-Model-Query, Snapshots und Admin (ServerStats,
Backup/Restore, ListStreams).

## Regenerieren

Die Stubs werden beim Release des Hauptrepos automatisch neu generiert, wenn
sich `replaydb.proto` geändert hat (Workflow `SDK-Sync` im
[Hauptrepo](https://github.com/replay-db/replaydb)). Die Generator-Logik liegt
zentral im Hauptrepo (`scripts/generate-sdks.sh`), nicht in diesem Repo.
Manuell aus einem Hauptrepo-Checkout:

```sh
go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
bash scripts/generate-sdks.sh generate go <pfad-zu-diesem-checkout>
go mod tidy
```

## Versionierung

Dieses Modul folgt der API-Version des Servers (0.1.0).
