#!/usr/bin/env bash
# Regeneriert replaydb.pb.go / replaydb_grpc.pb.go aus replaydb.proto.
# Voraussetzungen: protoc, protoc-gen-go und protoc-gen-go-grpc im PATH.
set -euo pipefail
cd "$(dirname "$0")/.."

protoc -I . \
  --go_out=. --go_opt=paths=source_relative \
  --go_opt=Mreplaydb.proto=github.com/replay-db/replaydb-api-go\;replaydb \
  --go-grpc_out=. --go-grpc_opt=paths=source_relative \
  --go-grpc_opt=Mreplaydb.proto=github.com/replay-db/replaydb-api-go\;replaydb \
  replaydb.proto
