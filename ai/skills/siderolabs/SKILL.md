---
name: siderolabs
description: Deploy and operate Kubernetes clusters on Talos Linux and Omni with talosctl and omnictl.
---

# Talos Linux and Omni CLI Reference

Docs: https://docs.siderolabs.com/talos/v1.12/overview/what-is-talos and https://docs.siderolabs.com/omni/getting-started/getting-started.

## Create a Talos Cluster (`talosctl`)

1. Boot nodes with an Image Factory Talos image (`https://factory.talos.dev/`).
2. `talosctl gen config <cluster> <endpoint> --install-disk <disk>`
3. `talosctl apply-config --insecure --nodes <ip> --file <config.yaml>`
4. `talosctl bootstrap --nodes <control-plane-ip>` (run once).
5. `talosctl kubeconfig --nodes <control-plane-ip>`
6. `talosctl health --nodes <control-plane-ip>`
7. `kubectl get nodes`

## Create an Omni-Managed Cluster (`omnictl`)

1. Boot nodes with Omni boot media so they register in Omni.
2. `omnictl cluster template validate -f <template.yaml>`
3. `omnictl cluster template sync -f <template.yaml>`
4. `omnictl kubeconfig -c <cluster-name>`
5. `omnictl talosconfig --cluster <cluster-name>`
6. Merge configs in `fish`:
   ```fish
   talosctl config merge $HOME/Downloads/talosconfig.yaml
   env KUBECONFIG=$HOME/.kube/config:$HOME/Downloads/talos-default-kubeconfig.yaml kubectl config view --flatten > $HOME/.kube/config
   ```
7. `kubectl get nodes`

## Key Commands and Config Paths

- `talosctl logs <service>`
- `talosctl upgrade --image <installer-image>`
- `talosctl patch mc --nodes <ip> -p <json>`
- `talosctl rollback`
- `talosctl reset` (destructive wipe; warn the user first).
- `omnictl apply --file <resource-file>`
- `omnictl cluster delete <cluster-name>` (destructive).
- `omnictl config info`
- `talosctl` config: `~/.talos/config`.
- `omnictl` config: `~/.talos/omni/config` (Linux), `~/Library/Application Support/omni/config` (macOS), `%USERPROFILE%\.talos\omni\config` (Windows).

## Gotchas

- No SSH on Talos; never suggest SSH commands.
- No in-node file edits (`/etc`, `/var`, editors, or shell sessions).
- No package managers (`apt`, `yum`, `apk`, `pacman`) and no `kubeadm`.
- Do not modify system certificates or systemd units; Talos is API-driven only.
- Run `talosctl bootstrap` once; never put it in retry loops.
- Do not bypass Omni reconciliation on Omni-managed clusters.
- Always warn explicitly before destructive commands such as `talosctl reset` or `omnictl cluster delete`.
