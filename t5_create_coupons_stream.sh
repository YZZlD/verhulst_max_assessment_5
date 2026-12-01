#!/usr/bin/env bash
set -euo pipefail

ENDPOINT_URL="http://localhost:4566"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"
STREAM_NAME="coupons"
SHARD_COUNT=5

aws kinesis create-stream \
  --stream-name "$STREAM_NAME" \
  --shard-count "$SHARD_COUNT" \
  --region "$REGION" \
  --endpoint-url "$ENDPOINT_URL"

aws kinesis wait stream-exists \
  --stream-name "$STREAM_NAME" \
  --region "$REGION" \
  --endpoint-url "$ENDPOINT_URL"

echo "Kinesis stream '$STREAM_NAME' created with $SHARD_COUNT shards."