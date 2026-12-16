# Telco Cloud Training Environment

This directory defines a **new, isolated training stack** on top of the existing DevStack installation. It does not repair Nova, restore deleted database rows, or modify existing instances.

## Current readiness

The latest operator checks showed:

- Nova compute service list, hypervisor list and server list returned no rows.
- Glance image list returned no images.
- Existing flavors and the `public` and `private` networks are present.
- Heat requests returned HTTP 503.

Therefore **do not deploy yet**. Restore Nova Compute/Conductor and Heat API first, and upload a suitable Ubuntu cloud image to Glance. The preflight script checks the required API visibility before deployment.

## Design

- One Ubuntu Server VM, initially intended as a Kubernetes single-node training host.
- Kubernetes installed later with `kubeadm` and `containerd`.
- Open5GS 5G Core deployed after Kubernetes networking is validated.
- Heat owns the VM and its dedicated SSH security group as one stack.
- The template attaches to an existing Neutron network; it does not create a duplicate network, subnet, router, or floating IP.
- Existing flavors are reused. The suggested starting flavor is `m1.medium` (2 vCPU / 4 GiB RAM), subject to actual host capacity.

This is a functional training target, not a production 5G NFVI profile. The current hypervisor host was previously measured at 2 vCPU and about 7.7 GiB RAM total, so it cannot safely host this VM alongside DevStack without first increasing host capacity or freeing resources. Do not resize or delete existing VMs to make room until their disks are backed up and their purpose is confirmed.

## Credentials and VM login

**Never commit VM passwords, private SSH keys, OpenStack passwords, database passwords, application secrets, or populated local environment files.** This repository contains only templates and non-secret examples.

The template creates a dedicated `labadmin` account with SSH public-key authentication and password login locked. Generate a key pair locally if needed:

```bash
ssh-keygen -t ed25519 -a 64 -f ~/.ssh/telco-lab
```

Supply the contents of `~/.ssh/telco-lab.pub` at deployment. Keep `~/.ssh/telco-lab` private and off GitHub. Connect using:

```bash
ssh -i ~/.ssh/telco-lab labadmin@<VM_ADDRESS>
```

If an interactive password is required for console/sudo use, set it from the VM console after first boot with `sudo passwd labadmin`. Do not place a plaintext password in a Heat template, Git file, shell history, or cloud-init user-data. SSH key authentication is the default.

## Configuration

Copy `config/lab.env.example` to `config/lab.env` on the DevStack host and fill in the real values locally. The populated file is ignored by Git.

Required values:

- `LAB_IMAGE_ID`: existing Ubuntu cloud image UUID in Glance.
- `LAB_NETWORK_ID`: UUID of an existing network that the deployment project is authorized to use.
- `LAB_SSH_CIDR`: your trusted public source IP in CIDR form (avoid `0.0.0.0/0`).
- `LAB_SSH_PUBLIC_KEY_FILE`: local path to the SSH public key.

The template defaults to the existing `m1.medium` flavor. Verify actual flavor visibility and host capacity before using it.

## Safe workflow

1. Diagnose and repair Nova Compute/Conductor and Heat API; do not run DevStack reset scripts.
2. Confirm which project owns the selected network and whether the deployment project can use it.
3. Upload one Ubuntu cloud image to Glance; do not create duplicate images.
4. Run the read-only preflight:

   ```bash
   cd /opt/stack/devstack
   source openrc admin admin
   bash training/scripts/preflight.sh
   ```

5. Review the parameters, then explicitly deploy:

   ```bash
   bash training/scripts/deploy.sh
   ```

6. Inspect the stack and VM:

   ```bash
   openstack stack show telco-training
   openstack stack resource list telco-training
   openstack server list
   ```

7. Only use `openstack stack delete telco-training` if you intend to delete resources created by this training stack. Never delete the pre-existing `public` or `private` networks as part of this workflow.

## No duplicate resources

The fixed stack name is `telco-training`. The deploy script refuses to create another stack with that name. The template references existing network, image and flavor IDs/names rather than recreating them. A later change should use `openstack stack update` against the same stack, after reviewing the change set.

## Legacy resource recovery

Old project ownership and UUIDs must be recovered from verified Keystone/Nova/Glance/Neutron/Cinder backups, not reconstructed from names. A new project with the same display name is not the same project. Do not import old resource IDs into this template unless their current existence and ownership have been verified.

## Files

- `heat/telco-training.yaml`: Heat template for one VM and one dedicated SSH security group.
- `config/lab.env.example`: non-secret configuration example.
- `scripts/preflight.sh`: read-only readiness checks.
- `scripts/deploy.sh`: explicit deployment after preflight.
- `.gitignore`: excludes populated local config and private key material.
