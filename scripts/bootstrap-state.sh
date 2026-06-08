#!/usr/bin/env bash
set -euo pipefail

ACCOUNT_ID=$(AWS_PROFILE=akos-terraform aws sts get-caller-identity --query Account --output text)
REGION="eu-central-1"
BUCKET="gitops-stack-2026-tfstate-${ACCOUNT_ID}"
TABLE="gitops-stack-2026-tfstate-lock"

echo "Creating S3 state bucket: ${BUCKET}"
if AWS_PROFILE=akos-terraform aws s3api head-bucket --bucket "${BUCKET}" 2>/dev/null; then
  echo "  Already exists, skipping."
else
  AWS_PROFILE=akos-terraform aws s3api create-bucket \
    --bucket "${BUCKET}" \
    --region "${REGION}" \
    --create-bucket-configuration LocationConstraint="${REGION}"
  AWS_PROFILE=akos-terraform aws s3api put-bucket-versioning \
    --bucket "${BUCKET}" \
    --versioning-configuration Status=Enabled
  AWS_PROFILE=akos-terraform aws s3api put-bucket-encryption \
    --bucket "${BUCKET}" \
    --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
  AWS_PROFILE=akos-terraform aws s3api put-public-access-block \
    --bucket "${BUCKET}" \
    --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
  AWS_PROFILE=akos-terraform aws s3api put-bucket-policy \
    --bucket "${BUCKET}" \
    --policy "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Sid\":\"DenyInsecureTransport\",\"Effect\":\"Deny\",\"Principal\":\"*\",\"Action\":\"s3:*\",\"Resource\":[\"arn:aws:s3:::${BUCKET}\",\"arn:aws:s3:::${BUCKET}/*\"],\"Condition\":{\"Bool\":{\"aws:SecureTransport\":\"false\"}}}]}"
  echo "  Created."
fi

echo "Creating DynamoDB lock table: ${TABLE}"
if AWS_PROFILE=akos-terraform aws dynamodb describe-table --table-name "${TABLE}" --region "${REGION}" 2>/dev/null; then
  echo "  Already exists, skipping."
else
  AWS_PROFILE=akos-terraform aws dynamodb create-table \
    --table-name "${TABLE}" \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "${REGION}"
  echo "  Created."
fi

echo "Done. Remote state backend is ready."
