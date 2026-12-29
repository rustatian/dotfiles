---
name: route53
description: Amazon Route 53 DNS records, routing policies, health checks, DNS Firewall, Profiles, VPC Resolver, Outposts Resolver, and Global Resolver API rules and constants. Not for CloudFront or non-DNS networking.
---

# Amazon Route 53 API Reference

## Control-Plane Regions and Transport

- Route 53 Domains API calls always use `--region us-east-1`.
- CloudWatch alarms for `AWS/Route53` `HealthCheckStatus` always use `--region us-east-1`.
- Route 53 Global Resolver (`route53globalresolver`) control-plane API calls always use `--region us-east-2`.
- Use IAM roles or temporary credentials (not long-lived IAM user keys). Recommend DoT or DoH over plaintext Do53.
- Encrypt query-log and notification destinations at rest (KMS on CloudWatch Logs and SNS, SSE-S3/SSE-KMS on S3, SSE on Data Firehose).

## Public DNS Records and Aliases

- Never put a `CNAME` at the zone apex; use an `AliasTarget` (`A`/`AAAA`) or IP record.
- Alias records have no `TTL` field. Set `EvaluateTargetHealth: true` only when target health should drive failover.
- CloudFront fixed alias hosted zone ID: `Z2FDTNDATAQYW2`.
- ALB/NLB zone ID: read `CanonicalHostedZoneId` from `aws elbv2 describe-load-balancers` (for example `us-east-1` ALB: `Z35SXDOTRQ7X7K`). Classic ELB uses `CanonicalHostedZoneNameID` from `aws elb describe-load-balancers`.
- Split `TXT` record values into quoted strings of at most 255 characters each.
- Poll `aws route53 get-change --id <change-id>` until status moves from `PENDING` to `INSYNC` (~60s).

## Weighted and Failover Routing

- Weighted (`Weight`, `SetIdentifier`): integer `0` to `255`. If all records in a set have weight `0`, traffic distributes equally. A weight-`0` backup fallback requires health checks on the nonzero records.
- Failover (`Failover: PRIMARY|SECONDARY`, `SetIdentifier`): attach `HealthCheckId` on `PRIMARY` (or `AliasTarget` with `EvaluateTargetHealth: true`). Typical `TTL`: `60`.

## Health Checks and Alarms

- Immutable fields after creation: protocol (`Type`), `Port`, and `IPAddress` (recreate to change).
- Endpoint types: `HTTP`, `HTTPS`, `TCP` (`IPAddress` or `FullyQualifiedDomainName`, `RequestInterval: 30`, `FailureThreshold: 3`).
- `CALCULATED`: uses `ChildHealthChecks` and `HealthThreshold`.
- `CLOUDWATCH_METRIC`: uses `AlarmIdentifier` and `InsufficientDataHealthStatus: Unhealthy|LastKnownStatus`.
- CloudWatch alarm: `--namespace AWS/Route53 --metric-name HealthCheckStatus --dimensions Name=HealthCheckId,Value=<id> --statistic Minimum --period 60 --threshold 1 --comparison-operator LessThanThreshold --evaluation-periods 1 --region us-east-1`.
- Restrict origin security groups with AWS-managed prefix list `com.amazonaws.<region>.route53-healthchecks`.
- SNS encryption: `aws sns create-topic --attributes KmsMasterKeyId=<kms-key-id>`.

## DNS Firewall (`route53resolver`)

- VPC Resolver listens at VPC CIDR base + `.2` (`AmazonProvidedDNS`).
- Association priority ranges: local and Profiles `100` to `9900` (console panel `101` to `9899`); Firewall Manager `1` to `99` (first) and `9901` to `10000` (last). Lower number wins.
- Actions: `ALLOW`, `ALERT`, `BLOCK` with `NXDOMAIN`, `NODATA`, or `OVERRIDE` (`--block-override-dns-type CNAME`, `--block-override-ttl`).
- Wildcard `*.example.com` matches the leftmost label only and excludes the apex (`example.com`).
- Set `FirewallDomainRedirectionAction` to `INSPECT_REDIRECTION_DOMAIN` or `TRUST_REDIRECTION_DOMAIN`.
- Query logs record `firewall_rule_group_id`, `firewall_rule_action`, and `firewall_domain_list_id` for `ALERT`/`BLOCK`; they omit `ALLOW`.
- Managed lists: `AWSManagedDomainsMalwareDomainList`, `AWSManagedDomainsBotnetCommandandControl`, `AWSManagedDomainsAggregateThreatList`, `AWSManagedDomainsAmazonGuardDutyThreatList`.
- Test domain: `controldomain1.<listname>.firewall.route53resolver.<region>.amazonaws.com`.
- Advanced protection (`DGA`, `DNS Tunneling`, threat/content categories) uses confidence `HIGH|MEDIUM|LOW`.
- Default behavior is fail-closed unless fail-open is enabled on the VPC resolver config.
- CLI: `create-firewall-rule-group`, `create-firewall-domain-list`, `update-firewall-domains`, `import-firewall-domains --operation REPLACE`, `create-firewall-rule`, `associate-firewall-rule-group`, `list-firewall-rule-group-associations`, `list-firewall-rules`, `create-resolver-query-log-config`, `associate-resolver-query-log-config`.

## Route 53 Profiles and RAM (`route53profiles`, `ram`)

- Built-in RAM sharing permission: `AWSRAMPermissionRoute53ProfileAllowAssociation`.
- Required IAM action for attachment: `route53profiles:AssociateResourceToProfile`.
- Priority property: `--resource-properties '{"priority": <100-9900>}'`. Query log resource type: `resolverquerylogconfig`.
- Wait for `get-profile-association` to move from `UPDATING` to `COMPLETE`.
- Key quotas per account/Region: 5 rule groups/Profile (non-adjustable), 2 query log configs/Profile (non-adjustable), 5 Profiles (adjustable), 1000 resolver rules/Profile (adjustable), 5000 PHZs/Profile (adjustable), 1000 VPCs/Profile (adjustable).

## Hybrid VPC Resolver Endpoints (`route53resolver`)

- Pass `--creator-request-id <uuid>` for idempotency.
- Require at least 2 subnets in distinct Availability Zones (`--direction INBOUND|OUTBOUND`).
- Scope endpoint security group rules on port `53` (TCP/UDP) to on-premises CIDR ranges or known DNS server IPs, never `0.0.0.0/0`.
- Forward rules use `create-resolver-rule --rule-type FORWARD --target-ips Ip=<ip>,Port=53` and `associate-resolver-rule`. Share across accounts with `ram`.

## VPC Resolver on Outposts

- Requires 4+ reserved EC2 instances plus 2 per endpoint (`create-outpost-resolver --outpost-arn ... --preferred-instance-type ...`).
- IPv4 only. On Service Link disconnect, cache serves up to 7 days before returning `SERVFAIL`.
- Unsupported on Outposts: health checks, DNS Firewall, Traffic Flow, and hosted zones.

## Route 53 Global Resolver (`route53globalresolver`)

- Control-plane region is always `us-east-2`. Wait for status `CREATING` -> `OPERATIONAL`.
- `--ip-address-type IPV4|DUAL_STACK` (2 anycast IPv4, plus 2 IPv6 for dual-stack).
- Protocols are uppercase: `DO53|DOT|DOH`. TLS SNI must match `dnsName` from `get-global-resolver`.
- Access tokens (`create-access-token`): DoT/DoH only, `--expires-at` 30 to 365 days; returned `value` is secret and non-retrievable (store in Secrets Manager).
- DNS view flags accept `ENABLED|DISABLED`: `--dnssec-validation`, `--edns-client-subnet`, `--firewall-rules-fail-open`.
- Domain lists: managed list types are `THREAT|CONTENT`; `update-firewall-domains` accepts at most 1000 domains per call; bulk load uses `import-firewall-domains --operation ADD`.
- `--dns-advanced-protection DGA|DNS_TUNNELING|DICTIONARY_DGA` supports `ALERT|BLOCK` only with `--confidence-threshold LOW|MEDIUM|HIGH`.
- `BLOCK` `OVERRIDE` supports `CNAME` only. Query logs use OCSF format.
