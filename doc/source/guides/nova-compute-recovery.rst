Recovering an existing Nova compute host safely
=================================================

Purpose
=======

Use this procedure when libvirt still contains guest domains but nova-compute
refuses to start with an error similar to:

  My hypervisor has existing instances, but I appear to be a new service in this database.
  Possible database configuration error, refusing to start!

This is a diagnosis and recovery guide, not a DevStack reset. It is designed
to preserve existing libvirt guests and their disk files.

Important limitations
=====================

A Keystone project name or newly created project does not restore the old
project UUID. Changing a VM's project owner does not repair a missing Nova
instance record, compute service record, cell mapping, or Placement allocation.

The error above proves a mismatch between local hypervisor state and Nova's
database/service view. It does not prove that the Nova database is empty or
identify which database is correct.

Do not assume that project, VM, image, volume, and network records were all
deleted together. These services have separate persistence and ownership data.

Safety rules
============

Until the audit is complete:

* Do not run stack.sh, unstack.sh, or clean.sh.
* Do not run nova-manage db sync or change database connection settings as an experiment.
* Do not start or restart devstack@n-cpu while the mismatch remains.
* Do not run virsh destroy, virsh undefine, openstack server delete, or delete
  anything under /opt/stack/data/nova/instances.
* Do not edit Nova, Keystone, Neutron, Cinder, or Placement database rows directly.
* Preserve DevStack and all existing VM disk files.
* Never share passwords, database URLs, RabbitMQ URLs, or tokens in diagnostic output.

Step 1: Run the read-only audit
===============================

Run as the stack user on the DevStack server. Load the local admin credentials:

  cd /opt/stack/devstack
  source openrc admin admin

Run the audit script included in this branch:

  bash tools/nova-recovery-audit.sh | tee ~/nova-recovery-audit.txt

The script reports safe Nova configuration fields, service states, libvirt
domain names and UUIDs, instance directory entries, registered Nova cells,
and the OpenStack view of compute services, hypervisors, servers, and projects.
It does not change services or databases.

If the installed OpenStack client does not support --all-projects for server
list, retain the rest of the report and inspect the supported options with:

  openstack server list --help

Step 2: Preserve and identify the existing guests
=================================================

Compare UUIDs from virsh list --all --uuid with instance UUIDs visible through
Nova and the directories under /opt/stack/data/nova/instances. Record each
domain name, UUID, power state, disk path, and corresponding Nova server UUID.

A domain visible in libvirt but absent from the Nova API must not be re-imported
until its original Nova record, cell, host, and disk association are understood.
Do not create a duplicate server record.

Step 3: Identify the correct Nova database and cell
===================================================

Review the redacted audit output locally alongside protected copies of:

* /etc/nova/nova.conf
* /etc/nova/nova-cpu.conf
* relevant DevStack local.conf backups
* database backups and their timestamps
* Nova service logs around the first failure

Confirm that API and compute configurations refer to the intended Nova database
and that the compute service's cell is registered. Use nova-manage
cell_v2 list_cells and verified backup metadata to determine whether the old
cell database still exists.

Do not infer the correct database from its name alone. Confirm its backup
timestamp, schema state, service records, instance records, and matching cell
mapping before considering restoration.

Step 4: Choose a recovery path
==============================

A. Verified old Keystone and Nova backups exist
-----------------------------------------------

Prefer a coordinated restore of matching Keystone, Nova API, and Nova cell
database backups using a documented backup/restore procedure. Restore to a
protected staging copy first where possible. Verify project UUIDs, instance
UUIDs, compute host/service records, cell mappings, and Placement state before
reconnecting services.

Restoring Keystone alone will not recreate missing Nova instance records.
Never overwrite a live database without a separate verified backup and an
explicit maintenance plan.

B. Nova database is intact but compute host mapping/configuration differs
-------------------------------------------------------------------------

Correct only the proven mismatch using the supported Nova administrative
workflow for the installed Nova release. Preserve the existing host identity
and cell association. Before restarting compute, verify instance UUIDs and
service/host records against libvirt domains, and verify Placement inventory
and allocations.

C. Nova records are genuinely missing but libvirt guests and disks remain
-------------------------------------------------------------------------

Treat this as an instance recovery/migration task, not a project ownership
change. First make verified copies of guest disks and libvirt XML. Determine
a supported import/rebuild procedure for the exact Nova release and storage
and network backends. Reconcile instance UUID, flavor, image metadata, network
ports, volumes, security groups, metadata, and Placement allocations. Do not
invent Nova database rows.

Step 5: Restore project ownership only after VM records are healthy
====================================================================

If the old Keystone project backup is recoverable, restoring the original
project UUID is generally preferable to creating a same-name replacement.
If it is not recoverable, handle ownership service by service using supported
APIs and administrative permissions.

* Glance images: inspect owner and visibility; reassign only if supported by
  the installed API/client and after confirming image data.
* Neutron networks, ports, routers, and subnets: inspect relationships before
  changing ownership. Changing a network owner does not automatically repair
  all port and router references.
* Cinder volumes: use the supported volume transfer workflow where available.
* Nova servers: restore or reconcile Nova records first. Changing a Keystone
  project UUID cannot recreate a missing server record.

Step 6: Validate after an approved recovery
============================================

After the database, cell, and host diagnosis and an approved recovery, verify:

* openstack compute service list --service nova-compute --long
* openstack hypervisor list --long
* openstack server list --all-projects --long
* virsh list --all
* openstack network list --long
* openstack port list --long
* openstack volume list --long
* openstack image list --long

Confirm original guest UUIDs, disk paths, power states, networks, volumes,
and project ownership. A running libvirt domain alone does not prove that
Nova has recovered control of it.

DevStack-specific note
======================

DevStack is a development/testing deployment tool, not a database backup and
restore orchestrator. This branch adds no automatic database restore, service
restart, resource transfer, or destructive cleanup. The audit script is
intentionally read-only so its output can be reviewed before any
environment-specific recovery is attempted.
