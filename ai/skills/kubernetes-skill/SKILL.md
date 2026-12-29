---
name: kubernetes-skill
description: Kubernetes manifest API versions, PSS restricted security contexts, resource sizing, NetworkPolicy, probes, PDB, GitOps reconciliation, and validation commands.
---

# Kubernetes API and Hardening Reference

## Stable `apiVersion` Drift Gotchas

| Resource | Do not use | Use |
| --- | --- | --- |
| Ingress | `extensions/v1beta1`, `networking.k8s.io/v1beta1` | `networking.k8s.io/v1` (requires `pathType`, `ingressClassName`, `service.name`, `service.port.number`/`name`) |
| NetworkPolicy | legacy beta | `networking.k8s.io/v1` |
| Gateway API | deprecated alpha/beta | `gateway.networking.k8s.io/v1` |
| HorizontalPodAutoscaler | `autoscaling/v2beta1`, `v2beta2` | `autoscaling/v2` (`target.averageUtilization`) |
| PodDisruptionBudget | `policy/v1beta1` | `policy/v1` (`spec.selector` is immutable; supports `unhealthyPodEvictionPolicy`) |
| CronJob / Job | `batch/v1beta1` | `batch/v1` |
| EndpointSlice | `discovery.k8s.io/v1beta1` | `discovery.k8s.io/v1` |
| FlowSchema / PriorityLevelConfiguration | `v1beta1`-`v1beta3` | `flowcontrol.apiserver.k8s.io/v1` |
| Role / ClusterRole / Bindings | legacy beta | `rbac.authorization.k8s.io/v1` |
| StorageClass / CSIDriver / CSINode | `v1beta1` | `storage.k8s.io/v1` |
| ValidatingWebhookConfiguration | `v1beta1` | `admissionregistration.k8s.io/v1` |

## Pod Security Standards (`restricted`)

Set these fields on workloads unless the runtime explicitly requires an exception:

```yaml
spec:
  automountServiceAccountToken: false
  securityContext:
    runAsNonRoot: true
    seccompProfile:
      type: RuntimeDefault
  containers:
    - name: app
      securityContext:
        allowPrivilegeEscalation: false
        readOnlyRootFilesystem: true
        capabilities:
          drop: ["ALL"]
```

- Mount writable `emptyDir` volumes for `/tmp` or cache paths when `readOnlyRootFilesystem: true` is set.
- Pin images by immutable tag or digest (`@sha256:...`). Never deploy `:latest`.

## Resources, Probes, and Availability

- Set `resources.requests.cpu`, `resources.requests.memory`, and `resources.limits.memory` on every container. Omit `resources.limits.cpu` to prevent CFS throttling unless strict multi-tenant CPU isolation requires it.
- Separate `startupProbe`, `readinessProbe`, and `livenessProbe`. Do not point `livenessProbe` at slow or downstream dependency checks because restarts cause cascading outages.
- Add a `PodDisruptionBudget` (`policy/v1`) for replicated services, and keep `spec.selector` aligned with pod template labels.
- Keep `Service.spec.selector`, `NetworkPolicy.spec.podSelector`, and `containerPort`/`targetPort` aligned across manifests.

## NetworkPolicy Defaults

- Start namespaces with a default-deny ingress and egress `NetworkPolicy` (`podSelector: {}`, `policyTypes: ["Ingress", "Egress"]`).
- When egress is denied, allow DNS to cluster DNS on both `UDP` and `TCP` port `53`.
- Add explicit `ingress`/`egress` rules using namespace and pod selectors plus explicit ports.

## GitOps (Argo CD and Flux)

- Treat Git as source of truth; use SOPS or an external secret operator instead of plaintext Secrets in Git.
- Argo CD: sync waves order resources inside one sync operation, not across separate Applications. Keep `ignoreDifferences` narrow. Keep hook Jobs idempotent with deletion policies. Avoid broad auto-prune on bootstrap layers.
- Flux: distinguish `Kustomization` CRs from `kustomization.yaml`. Use `dependsOn` for ordering and configure Helm remediation.

## Validation

- Server-side dry run: `kubectl apply --dry-run=server --server-side --force-conflicts -f <files>` (use `-f` instead of `-k` when `kustomization.yaml` uses `ksops`).
- Schema check: `kubeconform -kubernetes-version <ver> -strict <manifests/>` (include CRD schemas when needed).
- GitOps diff: `argocd app diff <app>` or `flux diff kustomization <name> --path <path>`.
