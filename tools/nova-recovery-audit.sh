#!/usr/bin/env bash
#
# Read-only audit for a Nova compute host with existing libvirt guests.
# Run as stack after sourcing the admin openrc. No state is modified.

set -Eeuo pipefail

if [[ "$(id -un)" != "stack" ]]; then
    echo "ERROR: run as the stack user, not root." >&2
    exit 2
fi

TOP_DIR="${TOP_DIR:-/opt/stack/devstack}"
NOVA_MANAGE="${NOVA_MANAGE:-/opt/stack/data/venv/bin/nova-manage}"

section() { printf '\n===== %s =====\n' "$1"; }
run_ro() {
    local label="$1"
    shift
    printf '\n--- %s ---\n' "$label"
    "$@" 2>&1 || printf '[command returned non-zero: %s]\n' "$label"
}

section "IDENTITY"
printf 'user=%s\nhost=%s\ndevstack_dir=%s\nutc=%s\n' "$(id -un)" "$(hostname -f 2>/dev/null || hostname)" "$TOP_DIR" "$(date -u +%FT%TZ)"

section "NOVA CONFIGURATION (SECRETS HIDDEN)"
for cfg in /etc/nova/nova.conf /etc/nova/nova-cpu.conf; do
    [[ -r "$cfg" ]] || continue
    echo "[$cfg]"
    awk '
      /^[[:space:]]*\[/ { section=$0 }
      /^[[:space:]]*(host|my_ip|compute_driver|virt_type|instances_path|transport_url|connection)[[:space:]]*=/ {
        line=$0
        key=line
        sub(/^[[:space:]]*/, "", key)
        sub(/[[:space:]]*=.*/, "", key)
        if (key == "connection" || key == "transport_url")
          print section " " key "=<configured; value hidden>"
        else
          print section " " line
      }
    ' "$cfg"
done

section "NOVA SERVICES"
for unit in devstack@n-api.service devstack@n-cond-cell1.service devstack@n-cpu.service; do
    systemctl show "$unit" --no-pager -p Id -p LoadState -p ActiveState -p SubState -p Result 2>&1 || true
done

section "LIBVIRT DOMAINS (READ ONLY)"
if command -v virsh >/dev/null 2>&1; then
    run_ro "virsh list --all" sudo virsh list --all
    run_ro "virsh list --all --uuid" sudo virsh list --all --uuid
else
    echo "virsh not found"
fi

section "NOVA INSTANCE FILES"
INSTANCE_DIR="/opt/stack/data/nova/instances"
if [[ -d "$INSTANCE_DIR" ]]; then
    find "$INSTANCE_DIR" -mindepth 1 -maxdepth 2 -printf '%y %p\n' 2>&1 | sed -n '1,200p'
else
    echo "Not found: $INSTANCE_DIR"
fi

section "NOVA CELL REGISTRY"
if [[ -x "$NOVA_MANAGE" ]]; then
    run_ro "nova-manage cell_v2 list_cells" "$NOVA_MANAGE" --config-file /etc/nova/nova.conf cell_v2 list_cells
else
    echo "nova-manage not found: $NOVA_MANAGE"
fi

section "OPENSTACK CONTROL PLANE"
if command -v openstack >/dev/null 2>&1 && [[ -n "${OS_AUTH_URL:-}" ]]; then
    run_ro "compute services" openstack compute service list --service nova-compute --long
    run_ro "hypervisors" openstack hypervisor list --long
    run_ro "servers visible to admin" openstack server list --all-projects --long
    run_ro "projects" openstack project list --long
else
    echo "Admin OpenStack credentials not detected. Source openrc admin admin and rerun."
fi

section "END"
cat <<'EOF'
Read-only audit completed. No service or database was modified.
Do not run stack.sh, unstack.sh, clean.sh, nova-manage db sync,
nova-compute, virsh destroy/undefine, or delete instance files until
the database, cell, host mapping, and domain UUIDs are reconciled.
EOF
