# Legacy OpenStack resource recovery notes

This file records safe recovery rules for the existing lab. It intentionally does not recreate old resource IDs.

## Current observations

- The current OpenStack CLI showed no Nova compute services, hypervisors, servers, or Glance images.
- Existing flavors were returned by Nova.
- Existing Neutron networks named `public` and `private` were returned.
- Heat API calls returned HTTP 503.
- Two Libvirt guests and their Nova instance directories were previously observed on the host, both shut off.
- Nova database root access using passwordless `sudo mysql` was denied. No database content was inspected by that failed command.

## What can be reused directly

- Existing flavor definitions can be reused by name/ID after confirming they remain visible to the deployment project.
- Existing Neutron networks can be reused by UUID only after checking their owning project, shared/external flags, subnet configuration, and RBAC policy.
- Existing Glance images can be reused only if they still exist and are accessible. Current `openstack image list` returned empty.
- Old VM disks can potentially be recovered, but a Libvirt domain without matching Nova/Placement/Neutron records is not automatically a valid Nova server.

## What must not be duplicated blindly

- Projects: a new project with the same name does not restore the old project UUID or ownership relationships.
- Networks/subnets/routers: do not recreate by name until existing UUIDs, ownership, ports and routes have been reconciled.
- Images: do not upload duplicate images without checking their checksum, visibility, and existing Glance records.
- Flavors: existing flavors are already present; do not create another set of m1.* or ds* flavors.
- VM instances: do not create a replacement while old disks/domains are still being evaluated.

## Required recovery evidence

1. A verified backup of Keystone, Nova API, Nova cell0/cell1, Glance, Neutron and Cinder databases where applicable.
2. Libvirt domain XML and disk copies for both existing guests.
3. Nova cell mappings, host mappings, compute service records, Placement resource providers and instance mappings.
4. Project ownership and resource associations from service APIs and verified backups.
5. A reviewed restore plan with a rollback point.

## MySQL access

Do not assume the MySQL root account uses Unix socket authentication. Use the configured DevStack database credentials through the supported local environment/configuration after verifying their source and permissions. Never paste database passwords into chat or commit them to Git. Do not reset database passwords as a diagnostic shortcut.

## Destructive operations are prohibited until evidence is complete

Do not run `stack.sh`, `unstack.sh`, `clean.sh`, `nova-manage db sync`, SQL DELETE/UPDATE, `virsh undefine`, `virsh destroy`, `openstack server delete`, or remove Nova instance directories as part of this recovery without a separately reviewed, explicit plan and verified backups.
