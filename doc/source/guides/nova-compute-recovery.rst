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

Diagnostic workflow
===================

The audit collector is maintained at:

  tools/nova-recovery-audit.sh

It is intended to be the single collection entry point. It gathers a consistent
read-only snapshot of the host, Nova configuration (safe fields only), systemd
states, Nova cell and host mappings, libvirt domain UUIDs/states/disk paths,
instance-directory metadata, filtered Nova error excerpts, and the OpenStack
API view of compute services, hypervisors, servers, projects, images, networks,
ports, subnets, routers, and volumes. It also inventories likely backup
filenames without reading backup contents.

The collector does not query or print database credentials, RabbitMQ URLs,
tokens, or complete configuration files. It does not write to any OpenStack
database, alter configuration, start or stop services, or modify guest disks.

Step 1: Update the diagnostic script
====================================

Run as the stack user:

  cd /opt/stack/devstack
  git fetch github
  git switch vm-review-20261216
  git pull --ff-only github vm-review-20261216
  bash -n tools/nova-recovery-audit.sh

Do not switch to master for this workflow. The diagnostic changes are kept on
vm-review-20261216.

Step 2: Collect one report
==========================

Load the DevStack admin credentials and run the collector:

  source /opt/stack/devstack/openrc admin admin
  bash tools/nova-recovery-audit.sh

The report is saved under:

  ~/nova-diagnostics/nova-audit-<UTC timestamp>.txt

The report directory and file are private to the stack user by default. The
collector prints the exact path at the end. To choose a different path:

  bash tools/nova-recovery-audit.sh --output /path/to/nova-audit.txt

Run the collector again after a material configuration or service-state change.
Each run creates a new timestamped report; it does not overwrite the previous
report unless an explicit --output path is supplied.

Step 3: Optional upload to GitHub
=================================

The repository must be private and the stack user's Git remote authentication
must already be configured. No token or password is embedded in the script.

To collect and then request an upload:

  bash tools/nova-recovery-audit.sh --upload

The script displays the target and requires the operator to type YES. It uploads
only the generated report, not source files, local.conf files, credentials, or
other untracked content. Reports are committed to the dedicated branch:

  diagnostics/nova-audit

Report path:

  diagnostics/reports/nova-audit-<UTC timestamp>.txt

The upload uses the configured Git remote named github by default. Override
the remote or report branch only when deliberately configured:

  DIAG_GIT_REMOTE=github DIAG_GIT_BRANCH=diagnostics/nova-audit \
    bash tools/nova-recovery-audit.sh --upload

A report still contains operational metadata such as host name, resource UUIDs,
IP addresses, MAC addresses, and local disk paths. Review the report before
uploading it. Do not upload it to a public repository. The explicit YES prompt
is a final confirmation, not a guarantee that all environment-specific
sensitive information has been removed.

If Git authentication, remote access, or push permissions are unavailable,
the script retains the local report and reports the upload failure. It does
not alter the DevStack working branch. The upload uses a temporary Git
worktree and adds only the report file.

Step 4: Analyze and update
==========================

After upload, provide the report branch name and report filename (or the
GitHub URL). The diagnostic report should be analyzed against the previous
reports to identify changes over time. The next diagnostic revision should be
based on the unresolved evidence gaps, not on assumptions.

The diagnostic phases are:

1. Environment identity and software versions.
2. Safe Nova configuration and effective host-related settings.
3. API, conductor, and compute service states.
4. Registered Nova cells and host mappings.
5. Libvirt domains, UUIDs, power states, disk paths, and interfaces.
6. Nova instance-directory metadata.
7. Filtered Nova compute/conductor error excerpts.
8. OpenStack API inventory and resource ownership.
9. Backup inventory metadata.
10. Comparison with prior reports and a decision on the next safe read-only
   checks or an explicitly approved recovery action.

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

Step 5: Preserve and identify the existing guests
=================================================

Compare UUIDs from virsh list --all --uuid with instance UUIDs visible through
Nova and the directories under /opt/stack/data/nova/instances. Record each
domain name, UUID, power state, disk path, and corresponding Nova server UUID.

A domain visible in libvirt but absent from the Nova API must not be re-imported
until its original Nova record, cell, host, and disk association are understood.
Do not create a duplicate server record.

Step 6: Identify the correct Nova database and cell
====================================================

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

Step 7: Choose a recovery path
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

Step 8: Restore project ownership only after VM records are healthy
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

Step 9: Validate after an approved recovery
===========================================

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
