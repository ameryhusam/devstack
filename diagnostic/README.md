# Whole-project diagnostic

This directory contains the single read-only collector for the telecom cloud lab.

## Run

As the DevStack stack user:

    cd /opt/stack/devstack
    git fetch github
    git switch training-orchestration-20261216
    git pull --ff-only github training-orchestration-20261216
    bash -n diagnostic/run.sh
    source /opt/stack/devstack/openrc admin admin
    bash diagnostic/run.sh --upload

The script asks for the literal confirmation YES before publishing anything.

## Coverage

- Host OS, kernel, CPU, memory, storage, KVM, SCTP and network interfaces.
- Libvirt domains, disk paths, interfaces, pools and Nova instance directories.
- OpenStack API inventory: compute, servers, projects, images, networks, subnets,
  routers, ports, volumes and endpoints.
- Nova safe configuration fields from nova.conf and nova-cpu.conf, file permissions,
  systemd effective unit metadata, cells, host mappings, Placement API visibility,
  and filtered compute/conductor error journals.
- OpenStack service units, database/message-broker state, OVN and OVS.
- Kubernetes tools, nodes, namespaces, pods, services, deployments, storage
  classes, CRI and Helm, when installed.
- Open5GS / LTE processes, service units, listening sockets and source-tree Git
  state, when present.
- Prometheus and Grafana state, when present.
- Repository state and backup file metadata (filenames, sizes and timestamps).

Missing components are reported as NOT_INSTALLED or NOT_FOUND; they are not
automatically treated as failures.

## Report model

Local reports are kept under:

    ~/diagnostic/<UTC timestamp>/

A local convenience copy is replaced on every run:

    ~/diagnostic/latest.md

When --upload is confirmed, the script updates the current Git branch with:

- diagnostic/reports/latest.md — overwritten on every upload.
- diagnostic/reports/services/<service>/latest.txt — latest report per module.
- diagnostic/reports/history/<UTC timestamp>/ — immutable historical snapshot.

Thus the latest view is easy to locate, while history allows before/after
comparison and regression tracking.

## Safety and privacy

The collector is read-only. It does not start/stop/restart services, modify
configuration, execute database writes, change OpenStack resources, or alter
guest disks. It uses sudo only for read-only host inspection.

Do not upload reports to a public repository. Reports include operational
metadata such as hostnames, IP and MAC addresses, resource UUIDs, service
names, and disk paths. Database URLs, RabbitMQ URLs, tokens, passwords and complete
configuration files are not collected. Nova configuration collection uses an
allow-list of non-secret settings and explicitly redacts connection values. Review the report before confirming
upload.

The upload uses a temporary Git worktree and stages only diagnostic/reports/.
It does not stage other working-tree changes or local.conf files. If a remote
branch update conflicts, Git push fails rather than force-overwriting it.
