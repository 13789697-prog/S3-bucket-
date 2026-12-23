#!/usr/bin/env bash
set -euo pipefail
BUCKET="${1:?bucket name required}"
REGION="${2:-eu-central-1}"
FILE="sample.txt"

if [ "$REGION" = "us-east-1" ]; then
  aws s3api create-bucket --bucket "$BUCKET" --region "$REGION"
else
  aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" \
    --create-bucket-configuration LocationConstraint="$REGION"
fi

aws s3api put-public-access-block --bucket "$BUCKET" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

aws s3 cp "$FILE" "s3://$BUCKET/$FILE"
aws s3 ls "s3://$BUCKET/"
aws s3 presign "s3://$BUCKET/$FILE" --expires-in 3600
