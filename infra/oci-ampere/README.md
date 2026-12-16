# ARM64 benchmark host

This OpenTofu module provisions an Oracle Cloud Ampere A1 instance running Ubuntu 24.04. Cloud-init installs Docker, Phoronix Test Suite, and the dependencies for manual captures.

| Setting | Default |
| --- | --- |
| CPU and memory | 4 OCPUs, 24 GB |
| Boot volume | 50 GB |
| Virtual network | `10.0.0.0/16` |
| Public subnet | `10.0.1.0/24` |

## Capture access

The capture workflow connects over SSH. The subnet security list allows inbound SSH from the configured `ssh_ingress_cidr`.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../assets/diagrams/arm64-ssh-dark.png">
  <img src="../../assets/diagrams/arm64-ssh.png" alt="GitHub Actions reaches the ARM64 host through an OCI ingress rule that allows SSH from the configured source range. The job uses Docker on the host and copies the captures back." width="700">
</picture>

[Edit the diagram](../../assets/diagrams/arm64-ssh.html).

The [ARM64 capture job](../../.github/workflows/capture-benchmarks.yml) uses the `OCI_AMPERE_HOST` and `OCI_AMPERE_SSH_KEY` repository secrets. It runs the Ubuntu, Fedora, and Debian containers and retrieves their capture artifacts. The host also provides a bare Ubuntu capture command for manual runs.

## Provision the host

You need an OCI account with an API signing key, OpenTofu 1.6 or later (or compatible Terraform), and an SSH key pair. If you use the OCI CLI, `oci setup config` walks through creating the API key and configuration. Register the public API key with OCI before provisioning.

From this directory, copy the example variables file. Fill in the OCI connection settings, SSH public key, and allowed SSH source range before applying the plan. Check current capacity and pricing in your OCI account.

```bash
cp terraform.tfvars.example terraform.tfvars
tofu init
tofu plan
tofu apply
```

Use `tofu output ssh_command` to get the SSH command. On the host, wait for cloud-init. To run a manual Ubuntu capture, use the `ubuntu` account.

```bash
cloud-init status --wait
/usr/local/bin/lbh-capture
```

If provisioning reports a capacity error, retry later or select another available domain in [`main.tf`](main.tf). Cloud-init runs on first boot. For changes on an existing host, apply the relevant commands manually or provision a replacement.

## Remove the host

`tofu destroy` removes the resources managed by this module. Save any captures you need before removing the instance.
