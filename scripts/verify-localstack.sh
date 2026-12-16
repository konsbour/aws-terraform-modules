#!/usr/bin/env bash
# After "terraform apply" of environments/dev against LocalStack, checks that
# the resources really exist with the expected settings, using the AWS CLI.
set -euo pipefail

export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION="${AWS_REGION:-us-east-1}"
ENDPOINT="${LOCALSTACK_ENDPOINT:-http://localhost:4566}"
ENV="${ENVIRONMENT:-dev}"
aws_ls() { aws --endpoint-url "$ENDPOINT" --output text "$@"; }

failed=0
report() { # $1 = description, $2 = 0 ok / 1 failed
  if [[ "$2" -eq 0 ]]; then printf '  [OK]   %s\n' "$1"; else printf '  [FAIL] %s\n' "$1"; failed=1; fi
}
equals() { # $1 = description, $2 = expected, $3 = actual
  if [[ "$3" == "$2" ]]; then report "$1: $3" 0; else report "$1: got '$3', expected '$2'" 1; fi
}

vpc=$(aws_ls ec2 describe-vpcs --filters "Name=tag:Environment,Values=$ENV" "Name=tag:ManagedBy,Values=terraform" --query 'Vpcs[0].VpcId')
if [[ "$vpc" == vpc-* ]]; then report "VPC tagged Environment=$ENV: $vpc" 0; else report "VPC tagged Environment=$ENV not found" 1; fi

private=$(aws_ls ec2 describe-subnets --filters "Name=vpc-id,Values=$vpc" "Name=tag:Tier,Values=private" --query 'length(Subnets)')
equals "Private subnets" "2" "$private"

# Flow logs and EC2 instances are switched off on LocalStack (see environments/*/main.tf);
# the modules' unit tests cover them instead.

# shellcheck disable=SC2016  # backticks are JMESPath literals, not shell
sg_ingress=$(aws_ls ec2 describe-security-groups --filters "Name=vpc-id,Values=$vpc" "Name=tag:Name,Values=awslab-$ENV-web" \
  --query 'SecurityGroups[0].IpPermissions[?FromPort==`80`].IpRanges[0].CidrIp | [0]')
if [[ "$sg_ingress" == "0.0.0.0/0" || -z "$sg_ingress" || "$sg_ingress" == "None" ]]; then
  report "Web security group allows HTTP only from inside the VPC (got: ${sg_ingress:-none})" 1
else
  report "Web security group allows HTTP only from $sg_ingress" 0
fi

bucket=$(aws_ls s3api list-buckets --query "Buckets[?contains(Name, 'awslab-$ENV-artifacts')].Name | [0]")
if [[ -n "$bucket" && "$bucket" != "None" ]]; then report "Artifacts bucket: $bucket" 0; else report "Artifacts bucket not found" 1; fi

equals "Bucket encryption" "aws:kms" \
  "$(aws_ls s3api get-bucket-encryption --bucket "$bucket" --query 'ServerSideEncryptionConfiguration.Rules[0].ApplyServerSideEncryptionByDefault.SSEAlgorithm')"
equals "Bucket versioning" "Enabled" "$(aws_ls s3api get-bucket-versioning --bucket "$bucket" --query 'Status')"
equals "Public access blocked" "True" \
  "$(aws_ls s3api get-public-access-block --bucket "$bucket" --query 'PublicAccessBlockConfiguration.BlockPublicPolicy')"

echo
if [[ "$failed" -eq 0 ]]; then echo "All checks passed."; else echo "Some checks failed."; fi
exit "$failed"
