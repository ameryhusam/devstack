Nova compute recovery and whole-project diagnostics
=====================================================

Purpose
=======

This guide covers the Nova compute mismatch where libvirt contains existing
guest domains but nova-compute refuses to start because it appears to be a new
service in the Nova database. The recovery process must preserve existing
guests, disks, DevStack, and service databases.

The project-wide diagnostic collector is maintained in diagnostic/README.md
and diagnostic/run.sh. Use that collector as the normal entry point; the older
tools/nova-recovery-audit.sh path is retained only as a compatibility wrapper.

Whole-project diagnostic workflow
=================================

Run as the stack user:

  cd /opt/stack/devstack
  git fetch github
  git switch training-orchestration-20261216
  git pull --ff-only github training-orchestration-20261216
  bash -n diagnostic/run.sh
  source /opt/stack/devstack/openrc admin admin
  bash diagnostic/run.sh --upload

The collector asks for the literal confirmation YES before publishing reports.
It creates a local timestamped report under ~/diagnostic/ and updates the
GitHub report area only after confirmation.

Report layout
-------------

* diagnostic/reports/latest.md is replaced on every confirmed upload.
* diagnostic/reports/services/<module>/latest.txt contains the latest output
  for each diagnostic module.
* diagnostic/reports/history/<UTC timestamp>/ preserves each run for
  before/after comparison.

The collector covers host OS and hardware, KVM/SCTP, libvirt and guest disks,
OpenStack APIs and service units, Nova configuration allow-list fields from
nova.conf and nova-cpu.conf, file ownership/mode, effective systemd unit
metadata, Nova cells and host mappings, Placement visibility, Kubernetes,
containerd and Helm, Open5GS/LTE processes, OVN/OVS, monitoring, repository
state, and backup-file metadata. Components that are absent are marked
NOT_INSTALLED or NOT_FOUND rather than assumed to be broken.

The collector is read-only. It does not restart services, modify configuration,
write databases, change OpenStack resources, or modify guest disks. It does
not collect full Nova configuration files, database URLs, RabbitMQ URLs, or
authentication tokens. Reports still contain operational metadata such as
hostnames, resource UUIDs, IP/MAC addresses, service names, and disk paths.
Keep the GitHub repository private and review reports before upload.

Nova-specific interpretation
=============================

The message:

  My hypervisor has existing instances, but I appear to be a new service in this database.
  Possible database configuration error, refusing to start!

proves a mismatch between local hypervisor state and Nova's database/service
view. It does not prove that the Nova database is empty or identify the
correct database.

Compare these sources:

* The exact configuration file passed to nova-compute by the systemd unit,
  including /etc/nova/nova-cpu.conf when present; do not assume that the
  filename alone proves which configuration file the service loads.
* Safe [DEFAULT] identity and path settings (host, my_ip, compute_driver,
  state_path, instances_path) and [libvirt] settings (virt_type, cpu_mode,
  cpu_model), compared with nova.conf. Never expose transport_url,
  connection_uri, database connection strings, passwords, or tokens.
* The effective systemd ExecStart, FragmentPath, DropInPaths and
  EnvironmentFiles metadata for devstack@n-cpu.service.
* Libvirt domain UUIDs, states, disk paths, and interfaces.
* Nova API server records and compute service records.
* Nova cell registry and host mappings.
* Nova cell database and API database configuration (inspect protected local
  configuration; never publish connection strings).
* Instance directories under /opt/stack/data/nova/instances.
* Placement inventories and allocations.
* Relevant database backup timestamps and service logs.

A Libvirt domain that exists without a corresponding Nova API server record
must not be re-imported until its original cell, host, disk association,
network ports, volumes, and metadata are understood.

Safety rules
============

Until the diagnosis is complete:

* Do not run stack.sh, unstack.sh, or clean.sh.
* Do not run nova-manage db sync as an experiment.
* Do not start or restart devstack@n-cpu while the mismatch remains.
* Do not run virsh destroy, virsh undefine, openstack server delete, or delete
  anything under /opt/stack/data/nova/instances.
* Do not edit Nova, Keystone, Neutron, Cinder, or Placement database rows
  directly.
* Do not overwrite a live database with a backup before validating the backup
  and preparing a coordinated restore plan.
* Preserve existing guest disk files and DevStack.

Recovery decision paths
=======================

A. Verified coordinated backups exist
-------------------------------------

Prefer a coordinated restore of matching Keystone, Nova API, and Nova cell
database backups using a documented procedure. Validate in a protected
staging environment first where possible. Confirm project UUIDs, instance
UUIDs, compute host/service records, cell mappings, and Placement state.

Restoring Keystone alone does not recreate Nova instance records. A newly
created project with the same name does not restore the original project UUID.

B. Nova database is intact but host or cell mapping differs
-----------------------------------------------------------

First verify that nova-compute loads the intended configuration file and that
its host, my_ip, compute_driver, virt_type, state_path and instances_path are
consistent with the existing Libvirt host and Nova service records. Compare
transport configuration privately without publishing credentials. Correct
only a proven mismatch using the supported administrative workflow for the
installed Nova release. Preserve the existing host identity and cell
association. Before restarting compute, verify server UUIDs against Libvirt
domains and verify Placement inventory and allocations.

C. Nova records are genuinely missing but Libvirt guests and disks remain
---------------------------------------------------------------------------

Treat this as an instance recovery or migration task, not a project ownership
change. First create verified copies of guest disks and Libvirt XML. Determine
a supported import/rebuild procedure for the installed Nova release and the
storage/network backends. Reconcile instance UUID, flavor, image metadata,
network ports, volumes, security groups, metadata, and Placement allocations.
Do not invent Nova database rows.

Project ownership recovery
==========================

Restore the original Keystone project UUID from a verified backup if possible.
Otherwise, handle ownership service by service using supported APIs:

* Glance: inspect image owner and visibility; reassign only if supported and
  after confirming the image data.
* Neutron: inspect network, port, router, and subnet relationships before
  changing ownership.
* Cinder: use the supported volume transfer workflow where available.
* Nova: restore or reconcile server records before changing ownership.

A project ownership change cannot recreate a missing VM record, compute service
record, cell mapping, or Placement allocation.

Validation after approved recovery
==================================

After a reviewed and approved recovery, verify:

* openstack compute service list --service nova-compute --long
* openstack hypervisor list --long
* openstack server list --all-projects --long
* virsh list --all
* openstack network list --long
* openstack port list --long
* openstack volume list --long
* openstack image list --long

Confirm original guest UUIDs, disk paths, power states, network ports,
volumes, and project ownership. A running Libvirt domain alone does not prove
that Nova has recovered control of it.

No automated recovery
=====================

This branch provides diagnostics and documented decision paths only. It does
not automatically restore databases, restart Nova, transfer resources, or
rebuild guest records. Any state-changing repair must be based on the uploaded
diagnostic evidence and an explicit, reviewed recovery plan.
