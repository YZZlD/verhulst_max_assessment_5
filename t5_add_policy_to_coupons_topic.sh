#!/usr/bin/env bash
set -euo pipefail

ENDPOINT_URL="http://localhost:4566"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"
ACCOUNT_ID="000000000000"
TOPIC_NAME="coupons"
TOPIC_ARN="arn:aws:sns:${REGION}:${ACCOUNT_ID}:${TOPIC_NAME}"

POLICY_JSON=$(cat <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyNonEmailSubscriptions",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "sns:Subscribe",
      "Resource": "${TOPIC_ARN}",
      "Condition": {
        "StringNotEquals": {
          "sns:Protocol": "email"
        }
      }
    }
  ]
}
EOF
)

aws sns set-topic-attributes \
  --topic-arn "$TOPIC_ARN" \
  --attribute-name Policy \
  --attribute-value "$POLICY_JSON" \
  --region "$REGION" \
  --endpoint-url "$ENDPOINT_URL"

echo "Policy applied to topic '$TOPIC_ARN' (only 'email' protocol allowed for subscriptions)."