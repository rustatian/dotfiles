---
name: securing-s3-buckets
description: Create, audit, encrypt, log, and remediate AWS S3 buckets with aws s3api, CloudTrail, GuardDuty, Access Analyzer, and AWS Config. Not for self-hosted RustFS, general S3 data operations, or S3 Tables.
---

# AWS S3 Bucket Security API Reference

Scope: AWS S3 only (not self-hosted RustFS). Confirm credentials with `aws sts get-caller-identity`.

## Bucket Creation and Defaults

- Create with account-regional namespace (`--create-bucket-configuration LocationConstraint=<region>` is required outside `us-east-1`):
  `aws s3api create-bucket --bucket <prefix>-<account-id>-<region>-an --bucket-namespace account-regional --region <region>`
- New AWS S3 buckets enable Block Public Access and `BucketOwnerEnforced` (ACLs disabled) by default; do not weaken them.
- Enable versioning: `aws s3api put-bucket-versioning --bucket <bucket> --versioning-configuration Status=Enabled`
- Enable ABAC: `aws s3api put-bucket-abac --bucket <bucket> --abac-status Status=Enabled`
- Public access block (when remediating older buckets): `aws s3api put-public-access-block --bucket <bucket> --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true`

## Encryption (`put-bucket-encryption`)

- Default to SSE-S3 with `BucketKeyEnabled: true` and `SSE-C` blocked:
  `'{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"},"BucketKeyEnabled":true,"BlockedEncryptionTypes":{"EncryptionType":["SSE-C"]}}]}'`
- For SSE-KMS, always use a customer-managed key by full ARN (never `aws/s3` or an alias; the API accepts both without error, so verify with `get-bucket-encryption`):
  `'{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"aws:kms","KMSMasterKeyID":"arn:aws:kms:<region>:<account>:key/<key-id>"},"BucketKeyEnabled":true,"BlockedEncryptionTypes":{"EncryptionType":["SSE-C"]}}]}'`
- On CMK key policies, scope S3 usage statement (`kms:Encrypt`, `kms:Decrypt`, `kms:ReEncrypt*`, `kms:GenerateDataKey*`, `kms:DescribeKey`) with `Condition.StringEquals`: `{"kms:ViaService": "s3.<region>.amazonaws.com", "kms:CallerAccount": "<account-id>"}`.
- Re-encrypt existing objects with `aws s3 cp s3://<bucket>/ s3://<bucket>/ --recursive --sse AES256 --metadata-directive REPLACE`.

## Bucket Policies (`put-bucket-policy`)

- `put-bucket-policy` replaces the entire policy document. Always call `aws s3api get-bucket-policy --bucket <bucket> --output text` first (ignore `NoSuchBucketPolicy`), back up if present, merge into `Statement[]`, and validate JSON (`python3 -m json.tool`) before applying.
- HTTPS-only statement:
  `{"Sid":"DenyInsecureTransport","Effect":"Deny","Principal":"*","Action":"s3:*","Resource":["arn:aws:s3:::<bucket>/*","arn:aws:s3:::<bucket>"],"Condition":{"Bool":{"aws:SecureTransport":"false"}}}`
- S3 server access log delivery statement (on the target logging bucket; see `aws-iam` for confused-deputy rules):
  `{"Sid":"S3LogDelivery","Effect":"Allow","Principal":{"Service":"logging.s3.amazonaws.com"},"Action":["s3:PutObject"],"Resource":"arn:aws:s3:::<logging-bucket>/*","Condition":{"StringEquals":{"aws:SourceAccount":"<account-id>"},"ArnLike":{"aws:SourceArn":"arn:aws:s3:::<bucket>"}}}`

## Logging, Audit, and Monitoring

- Server access logging: `aws s3api put-bucket-logging --bucket <bucket> --bucket-logging-status '{"LoggingEnabled":{"TargetBucket":"<logging-bucket>","TargetPrefix":"<bucket>/"}}'`
- CloudTrail data events: look up each trail's home region first with `aws cloudtrail describe-trails --query 'trailList[*].[Name,HomeRegion]'` and pass `--region <trail-home-region>` to `get-event-selectors` / `put-event-selectors` (not the bucket region). Data resource selector: `'[{"ReadWriteType":"All","IncludeManagementEvents":true,"DataResources":[{"Type":"AWS::S3::Object","Values":["arn:aws:s3:::<bucket>/*"]}]}]'`.
- Audit read-only getters: `get-public-access-block`, `get-bucket-acl`, `get-bucket-ownership-controls`, `get-bucket-encryption`, `get-bucket-versioning`, `get-bucket-logging`, `get-object-lock-configuration` (`ObjectLockConfigurationNotFoundError` means not configured, not failure), `get-bucket-replication`, `get-bucket-policy`.
- GuardDuty: call `aws guardduty list-detectors` first (`create-detector --enable` fails with `BadRequestException` if one exists); verify `S3_DATA_EVENTS` is `ENABLED` via `get-detector`.
- Access Analyzer: `aws accessanalyzer list-findings --analyzer-arn <arn> --filter '{"resourceType":{"eq":["AWS::S3::Bucket"]}}'`.
- Core AWS Config rules: `s3-bucket-public-read-prohibited`, `s3-bucket-ssl-requests-only`, `s3-bucket-versioning-enabled`, `s3-bucket-logging-enabled`.
- Debug `AccessDenied` with `aws iam simulate-principal-policy --policy-source-arn <role-arn> --action-names s3:GetObject --resource-arns arn:aws:s3:::<bucket>/key`.
