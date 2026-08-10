# Alarm-Monitor (Cloud-Computing Extension)

Cloud-Computing extension of the **Alarm-Monitor** bachelor-thesis project
([moritz-schuessler/bachelor-thesis](https://github.com/moritz-schuessler/bachelor-thesis)):
a fire-brigade crew-tracking app (Next.js + NestJS + MQTT + BLE-Scanner).

The thesis version runs locally on a single machine. **For the Cloud-Computing module the
application was adapted to run as a scalable cloud application on AWS**, provisioned entirely
with Terraform: the database moved from SQLite to managed Postgres, the MQTT broker moved to
AWS IoT Core, the frontend became a static export behind
CloudFront, and the backend runs on EC2 instances behind an Application Load Balancer whose
instance count is a single Terraform variable.

## AWS services

All of the following are created by Terraform in `infra/`.

| Service             | Resource                                                      | Role                                                                                              |
| ------------------- | ------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| **S3**              | `alarm-monitor-dev-web-<account-id>`                          | Hosts the static frontend export; private, reachable only through CloudFront                      |
| **S3**              | `alarm-monitor-tfstate-<account-id>`                          | Terraform remote state (bootstrap stack; versioning, encryption, S3 lockfile)                     |
| **CloudFront**      | distribution + Origin Access Control                          | HTTPS entry point. Default behaviour serves S3, an ordered `/api/*` behaviour forwards to the ALB |
| **VPC**             | VPC, 2 public subnets (2 AZs), Internet Gateway, route tables | Network foundation                                                                                |
| **Security Groups** | `alb`, `backend`, `postgres`                                  | Least-privilege chaining: internet → ALB → backend → database                                     |
| **EC2**             | `backend-N`                                                   | Runs the backend container pulled from ECR                                                        |
| **ELB (ALB)**       | ALB, target group, listener                                   | HTTP :80 → backend :3001, health check `GET /api/stations`, round-robin                           |
| **ECR**             | `alarm-monitor-dev-backend`                                   | Backend container image                                                                           |
| **RDS**             | `alarm-monitor-dev-postgres` (PostgreSQL 16, `db.t4g.micro`)  | Managed database, private, TLS enforced                                                           |
| **IAM**             | EC2 role, instance profile, policy attachments                | Grants the backend ECR pull and SSM access                                                        |
| **AWS IoT Core**    | Things, certificates, policies                                | MQTT broker with X.509 client-certificate authentication                                          |

### Request flow

```
Browser ──HTTPS──► CloudFront ──┬── /*      ──► S3 (static export)
                                └── /api/*  ──► ALB ──► backend EC2 :3001 ──► RDS
                                                            ▲
Scanner ──MQTT/TLS :8883──► AWS IoT Core ───────────────────┘
```

The frontend calls the API with **relative** URLs, so browser and API share one origin. That
avoids mixed-content blocking and makes the `Secure` session cookie work.

---

## Deploying to AWS

### Prerequisites

- Terraform ≥ 1.10, AWS CLI v2, Docker, pnpm
- An AWS account and an IAM user with the permissions listed below

### Required IAM permissions

Terraform fails **mid-apply** on a missing permission, which can leave resources
half-destroyed. Attach everything up front:

| Policy                                 | Needed for                                          |
| -------------------------------------- | --------------------------------------------------- |
| `AmazonEC2FullAccess`                  | EC2 instances, VPC-adjacent resources               |
| `AmazonVPCFullAccess`                  | VPC, subnets, gateways, security groups             |
| `AmazonS3FullAccess`                   | Frontend bucket, Terraform state bucket (bootstrap) |
| `CloudFrontFullAccess`                 | Distribution and OAC                                |
| `ElasticLoadBalancingFullAccess`       | ALB, target group, listener                         |
| `AmazonEC2ContainerRegistryFullAccess` | ECR repository, image push                          |
| `AmazonRDSFullAccess`                  | RDS instance and subnet group                       |
| `AWSIoTFullAccess`                     | IoT things, certificates, policies                  |
| `IAMFullAccess`                        | Creates the EC2 instance role and instance profile  |

### 1. Bootstrap remote state (one-time)

Terraform state lives in S3 instead of a local `terraform.tfstate`. The bootstrap stack
(`infra/bootstrap/`, local state only) creates the state bucket; locking uses an S3 lockfile
(`use_lockfile = true`).

```bash
cd infra/bootstrap
terraform init && terraform apply

cd ..
cp remote-state.hcl.example remote-state.hcl
# Replace ACCOUNT_ID in remote-state.hcl with your AWS account ID

terraform init -backend-config=remote-state.hcl
```

If Terraform asks to migrate or reconfigure the backend:

| Situation                                    | Command                                                          |
| -------------------------------------------- | ---------------------------------------------------------------- |
| First time, local `terraform.tfstate` exists | `terraform init -migrate-state -backend-config=remote-state.hcl` |
| Backend settings changed, same bucket/key    | `terraform init -reconfigure -backend-config=remote-state.hcl`   |

`remote-state.hcl` is gitignored.

### 2. Configure

```bash
cd infra
cp terraform.tfvars.example terraform.tfvars
```

Set at least `auth_secret` and `postgres_password`. `terraform.tfvars` is gitignored.

> **RDS password rules:** 8–128 characters and no `/`, `@`, `"` or space. RDS rejects the
> master password otherwise, and it fails only once the instance is being created.

Export the profile used for every command below:

```bash
export AWS_PROFILE=<your-profile>
export AWS_REGION=eu-central-1
```

### 3. First apply

```bash
terraform apply
```

The first apply creates everything including the (still empty) ECR repository. The backend
instance will come up unhealthy at this point — there is no image yet.

### 4. Build and push the backend image

The image must be built for `linux/amd64` even on an Apple-Silicon machine:

```bash
cd ..
ECR=$(terraform -chdir=infra output -raw ecr_repository_url)
aws ecr get-login-password | docker login --username AWS --password-stdin "${ECR%%/*}"
docker build --platform linux/amd64 -f apps/backend/Dockerfile -t "${ECR}:latest" .
docker push "${ECR}:latest"
```

### 5. Roll the backend onto the new image

`user_data` only runs on **first** boot, and a reboot does not re-run it. Terraform replaces
the instance automatically when `user_data` changes, but a new image alone is not a Terraform
change — force it:

```bash
terraform -chdir=infra apply -replace='module.compute.aws_instance.backend[0]'
```

On boot the instance pulls the image, runs `db:push` to create the schema, starts the API, and
seeds the database once (see _Seeding_ below). Give it ~3–4 minutes.

### 6. Deploy the frontend

```bash
pnpm --filter @alarm-monitor/web build
aws s3 sync apps/web/out/ "s3://$(terraform -chdir=infra output -raw web_bucket_name)/" --delete
aws cloudfront create-invalidation \
  --distribution-id "$(terraform -chdir=infra output -raw web_cloudfront_distribution_id)" \
  --paths '/*'
```

### 7. Verify

```bash
# ALB target should be "healthy"
aws elbv2 describe-target-health \
  --target-group-arn "$(aws elbv2 describe-target-groups \
      --names alarm-monitor-dev-backend \
      --query 'TargetGroups[0].TargetGroupArn' --output text)" \
  --output table

curl "$(terraform -chdir=infra output -raw web_cloudfront_domain)/api/stations"
```

Open the CloudFront URL in a browser — that is the application.

### Debugging a failing instance

`user_data` and the container logs are streamed to the serial console:

```bash
INSTANCE=$(aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=alarm-monitor-dev-backend-1" \
            "Name=instance-state-name,Values=running" \
  --query 'Reservations[0].Instances[0].InstanceId' --output text)

aws ec2 get-console-output --instance-id "$INSTANCE" --latest --output text | tail -60
```

Logs also live on the instance in `/var/log/alarm-monitor-bootstrap.log` and
`/var/log/alarm-monitor-backend.log`.

### Seeding

The backend seeds the database on first create, guarded twice: only instance `[0]` seeds, and
only when `GET /api/stations` returns an empty list. This matters because the seed script
**deletes every table before inserting** — without the guards, scaling up or replacing an
instance would wipe live data.

---

## Scaling

The number of backend instances behind the ALB is one variable. In `infra/terraform.tfvars`:

```hcl
app_instance_count = 3
```

```bash
terraform -chdir=infra apply
```

Scaling up is purely additive — existing instances are untouched, new ones are created and
registered with the target group. Scaling back down destroys only the highest indices.

```bash
# watch them join
watch -n 10 "aws elbv2 describe-target-health \
  --target-group-arn <target-group-arn> \
  --query 'TargetHealthDescriptions[].TargetHealth.State' --output text"
```

A new instance needs roughly **2–3 minutes** to become healthy, most of it spent pulling the
container image from ECR. Plan for that when demoing live.

The target group uses round-robin without stickiness, and each backend derives a unique MQTT
client ID from its EC2 instance ID — IoT Core disconnects duplicate client IDs, so this is
required for more than one instance.

---

## IoT devices (AWS IoT Core)

Devices authenticate with X.509 client certificates instead of a username and password.
Terraform creates one thing, certificate and policy each for the backend (subscribe) and the
scanner (publish). The backend's certificate is installed automatically by `user_data`; the
scanner's has to be placed on the device.

### Export the scanner credentials

```bash
mkdir -p certs
terraform -chdir=infra output -raw iot_scanner_certificate_pem > certs/scanner.cert.pem
terraform -chdir=infra output -raw iot_scanner_private_key     > certs/scanner.key.pem
curl -fsSL -o certs/AmazonRootCA1.pem https://www.amazontrust.com/repository/AmazonRootCA1.pem
chmod 600 certs/scanner.key.pem
```

> These are private keys — keep `certs/` out of version control.

### Publish without a device

Useful to test the backend subscription on its own:

```bash
aws iot-data publish \
  --topic 'firetrucks/Mustergemeinde 1-44-1/crew' \
  --cli-binary-format raw-in-base64-out \
  --payload '{"crew":["<beacon-uuid>"]}'
```

> **Beacon UUIDs must already exist in the database.** The backend resolves each ID to a
> firefighter via its beacon; unknown IDs are silently dropped and the crew stays empty. Read
> real IDs from the `beacons` table.

---

## MQTT environment variables

Set on backend and scanner alike. When all three are unset, both fall back to a plain broker.

| Variable           | Description                                                                |
| ------------------ | -------------------------------------------------------------------------- |
| **MQTT_CA_FILE**   | Path to the Amazon root CA certificate                                     |
| **MQTT_CERT_FILE** | Path to the device certificate                                             |
| **MQTT_KEY_FILE**  | Path to the device private key                                             |
| **MQTT_CLIENT_ID** | Backend only — must be unique per connection; set from the EC2 instance ID |

---

## Changes after 8 Aug 2026

Optional **custom domain** support: a subdomain in Cloudflare can point at the app instead of
the default `*.cloudfront.net` URL. The same URL keeps working after `terraform destroy` and a
fresh `apply`, because Terraform manages the DNS record and always targets the current
CloudFront distribution.

### What was added

- ACM certificate in **us-east-1** (required for CloudFront custom domains)
- CloudFront alternate domain name + custom TLS certificate
- Cloudflare CNAME (and ACM validation records) managed by Terraform
- `web_app_url` output returns the custom HTTPS URL when configured, otherwise the CloudFront URL
- Terraform remote state in S3

Leave the domain variables empty to keep the previous behaviour (CloudFront default domain only).

### Additional IAM permission

Attach before `terraform apply` when using a custom domain:

| Policy                            | Needed for                                         |
| --------------------------------- | -------------------------------------------------- |
| `AWSCertificateManagerFullAccess` | Request and validate ACM certificates in us-east-1 |

### Terraform variables

Set in `terraform.tfvars` (all optional — omit or leave empty to disable):

| Variable               | Description                                        |
| ---------------------- | -------------------------------------------------- |
| `web_domain`           | Public hostname for the app (FQDN)                 |
| `cloudflare_zone_id`   | Zone ID from the Cloudflare dashboard              |
| `cloudflare_zone_name` | Root zone name (e.g. `example.com`)                |
| `cloudflare_api_token` | API token with **Zone → DNS → Edit** for that zone |

If a CNAME for the same hostname already exists in Cloudflare, delete it or
`terraform import` it before the first apply — otherwise Terraform reports a duplicate record.
