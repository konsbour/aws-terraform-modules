# aws-terraform-modules

[![ci](https://github.com/konsbour/aws-terraform-modules/actions/workflows/ci.yml/badge.svg)](https://github.com/konsbour/aws-terraform-modules/actions/workflows/ci.yml)

Reusable **Terraform modules for AWS** (network, encrypted S3 bucket, hardened web servers), composed into **dev** and **prod** environments. Every module has unit tests with a mocked AWS provider, the code is scanned for misconfigurations with Trivy, and CI applies the dev environment for real against **LocalStack**, an AWS emulator, so the whole pipeline runs without an AWS account or any cost.

## Layout

```
modules/
  network/       VPC, public + private subnet per AZ, IGW, route tables, locked default SG, VPC flow logs
  s3_bucket/     private bucket: KMS encryption (key rotation on), versioning, public access block, lifecycle rules
  web_server/    EC2 instances: IMDSv2 only, encrypted gp3 root volume, no public IP, SSM instead of SSH,
                 security group that only allows HTTP(S) from given CIDRs
environments/
  dev/           1 instance, 2 AZs, 10.10.0.0/16  -> defaults in variables.tf
  prod/          3 instances, 3 AZs, 10.20.0.0/16 -> defaults in variables.tf
scripts/
  verify-localstack.sh   checks the applied resources with the AWS CLI
```

```mermaid
flowchart TB
    subgraph env[environments/dev or prod]
      N[module network] --> W[module web_server]
      S[module s3_bucket]
    end
    subgraph aws[AWS or LocalStack]
      VPC[VPC + subnets + flow logs]
      EC2[EC2 instances in private subnets]
      B[(S3 bucket + KMS key)]
    end
    N --> VPC
    W --> EC2
    S --> B
```

The environments use the **same modules with different inputs**; only the defaults in `variables.tf` change between dev and prod (kept in code, since they hold no secrets). Each environment has its **own state**, so a change in dev can never touch prod.

## Run it

Against **LocalStack** (free, no AWS account):

```bash
docker run -d -p 4566:4566 localstack/localstack:4.12
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1
export TF_VAR_ami_id=$(aws --endpoint-url http://localhost:4566 ec2 describe-images --owners amazon --query 'Images[0].ImageId' --output text)

cd environments/dev
terraform init
terraform plan  -var use_localstack=true
terraform apply -var use_localstack=true
bash ../../scripts/verify-localstack.sh
terraform destroy -var use_localstack=true
```

Against **real AWS**: log in (`aws sso login`, a profile, or an OIDC role in CI), uncomment the S3 backend in `versions.tf`, and run the same commands without `-var use_localstack=true`. The AMI is then looked up automatically (latest Amazon Linux 2023).

## Security choices

| Where | Choice | Why |
|---|---|---|
| web_server | `http_tokens = "required"` | IMDSv2 only, blocks the classic SSRF path to instance credentials |
| web_server | Encrypted gp3 root volume, no public IP, no SSH key | Access through SSM Session Manager, nothing listening for SSH |
| web_server | Ingress only from `allowed_http_cidrs`, `0.0.0.0/0` rejected by validation | The environments allow only the VPC CIDR |
| web_server | Egress HTTPS only | Package updates and SSM; documented Trivy exception |
| s3_bucket | KMS key with rotation, versioning, all public access blocked, ACLs disabled | Private by default, recoverable, encrypted with a customer-managed key |
| network | Locked default security group, flow logs, private subnets without internet route | Nothing uses the default SG by accident; traffic is auditable |

Trivy runs on every push and fails on HIGH or CRITICAL findings. The two accepted exceptions are marked in the code with a comment that explains them.

## Tests and CI

| Stage | What it proves |
|---|---|
| `terraform fmt`, `validate` (every module and environment), `tflint` | Formatting, syntax, lint rules |
| `terraform test` in each module | Unit tests with `mock_provider "aws"`: subnet CIDR math, hardening settings, round-robin placement, and that bad inputs (open ingress, invalid CIDR, uppercase bucket names, too many instances) are rejected |
| Trivy | No HIGH / CRITICAL misconfigurations |
| LocalStack limits | With `use_localstack = true`, flow logs, detailed monitoring and the EC2 instances themselves are turned off, because the free LocalStack edition does not handle them with this provider version (instance creation hangs). The web module still creates its security group, IAM role and instance profile there, and the instance settings (IMDSv2, encrypted disk, no public IP) are checked by the unit tests. Against real AWS everything is on |
| `localstack` job | Real `terraform apply` of dev against LocalStack, AWS CLI checks of VPC, subnets, web security group, bucket encryption, versioning and public access block, then `destroy` |

LocalStack is pinned to `4.12`, the last community image that starts without a LocalStack account.

## Next steps

- Application Load Balancer and Auto Scaling group in front of the web servers
- NAT gateway or VPC endpoints for the private subnets
- Remote state in S3 with locking, and a CI job that posts `terraform plan` on pull requests
