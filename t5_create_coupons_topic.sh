#!/usr/bin/env bash
set -euo pipefail

ENDPOINT_URL="http://localhost:4566"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"
TOPIC_NAME="coupons"

TOPIC_ARN=$(aws sns create-topic \
  --name "$TOPIC_NAME" \
  --region "$REGION" \
  --endpoint-url "$ENDPOINT_URL" \
  --query 'TopicArn' \
  --output text)

echo "SNS Topic created: $TOPIC_ARN"