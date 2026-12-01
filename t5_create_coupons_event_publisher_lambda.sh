#!/usr/bin/env bash
set -euo pipefail

ENDPOINT_URL="http://localhost:4566"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"
FUNCTION_NAME="coupons_event_publisher"
ROLE_ARN="arn:aws:iam::000000000000:role/lambda-execution-role"
ZIP_FILE="/tmp/coupons_event_publisher.zip"
WORK_DIR="/tmp/build_coupons_event_publisher"

rm -rf "$WORK_DIR" "$ZIP_FILE"
mkdir -p "$WORK_DIR"

cp coupons_event_publisher.js "$WORK_DIR/index.js"

cat <<'EOF' > "$WORK_DIR/package.json"
{
  "name": "coupons_event_publisher",
  "version": "1.0.0",
  "main": "index.js",
  "dependencies": {
    "@aws-sdk/client-kinesis": "^3.0.0"
  }
}
EOF

(cd "$WORK_DIR" && npm install --omit=dev --silent && zip -qr "$ZIP_FILE" .)

if aws lambda get-function \
  --function-name "$FUNCTION_NAME" \
  --region "$REGION" \
  --endpoint-url "$ENDPOINT_URL" >/dev/null 2>&1; then

  aws lambda update-function-code \
    --function-name "$FUNCTION_NAME" \
    --zip-file "fileb://$ZIP_FILE" \
    --region "$REGION" \
    --endpoint-url "$ENDPOINT_URL" >/dev/null

  aws lambda wait function-updated \
    --function-name "$FUNCTION_NAME" \
    --region "$REGION" \
    --endpoint-url "$ENDPOINT_URL"

  aws lambda update-function-configuration \
    --function-name "$FUNCTION_NAME" \
    --environment "Variables={STREAM_NAME=coupons}" \
    --region "$REGION" \
    --endpoint-url "$ENDPOINT_URL" >/dev/null
else
  aws lambda create-function \
    --function-name "$FUNCTION_NAME" \
    --runtime nodejs20.x \
    --role "$ROLE_ARN" \
    --handler index.handler \
    --zip-file "fileb://$ZIP_FILE" \
    --environment "Variables={STREAM_NAME=coupons}" \
    --region "$REGION" \
    --endpoint-url "$ENDPOINT_URL" >/dev/null
fi

echo "Lambda '$FUNCTION_NAME' updated successfully."