#!/usr/bin/env bash
#
# Nova recovery diagnostic collector.
# Read-only against OpenStack, Nova, libvirt and guest files.
# Optional upload sends ONLY the generated report to a dedicated GitHub branch.
#
set -Eeuo pipefail
umask 077

TOP_DIR="${TOP_DIR:-/opt/stack/devstack}"
NOVA_MANAGE="${NOVA_MANAGE:-/opt/stack/data/venv/bin/nova-manage}"
REMOTE="${DIAG_GIT_REMOTE:-github}"
UPLOAD_BRANCH="${DIAG_GIT_BRANCH:-diagnostics/nova-audit}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_DIR="${DIAG_OUT_DIR:-$HOME/nova-diagnostics}"
REPORT="$OUT_DIR/nova-audit-$STAMP.txt"
UPLOAD=0

usage() {
    cat <<'EOF'
Usage:
  bash tools/nova-recovery-audit.sh [--upload] [--output /path/report.txt]

Options:
  --upload              After collection, ask before uploading the report to
                        the private repository's diagnostics/nova-audit branch.
  --output PATH         Write report to PATH (parent directory is created).
  -h, --help            Show this help.

Run as the stack user. Source openrc admin admin before running.
The collector does not start/stop services, modify configuration, or write DB.
EOF
}

while (($#)); do
    case "$1" in
        --upload) UPLOAD=1; shift ;;
        --output)
            [[ $# -ge 2 ]] || { echo "ERROR: --output requires a path" >&2; exit 2; }
            REPORT="$2"; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "ERROR: unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done

if [[ "$(id -un)" != "stack" ]]; then
    echo "ERROR: run as the stack user, not root." >&2
    exit 2
fi

mkdir -p "$(dirname "$REPORT")"
: > "$REPORT"
chmod 600 "$REPORT"
exec > >(tee -a "$REPORT") 2>&1

section() { printf '\n\n========== %s ==========\n' "$1"; }
run_ro() {
    local label="$1" rc=0
    shift
    printf '\n--- %s ---\n' "$label"
    "$@" 2>&1 || rc=$?
    printf '[exit_code=%s]\n' "$rc"
    return 0
}
have() { command -v "$1" >/dev/null 2>&1; }

section "REPORT METADATA"
printf 'report_id=%s\n' "$STAMP"
printf 'collected_utc=%s\n' "$(date -u +%FT%TZ)"
printf 'run_user=%s\nhostname=%s\n' "$(id -un)" "$(hostname -f 2>/dev/null || hostname)"
printf 'kernel=%s\n' "$(uname -r)"
printf 'os_release='
. /etc/os-release 2>/dev/null || true
printf '%s %s (%s)\n' "${PRETTY_NAME:-unknown}" "${VERSION_ID:-}" "${VERSION_CODENAME:-}"
printf 'devstack_dir=%s\n' "$TOP_DIR"
printf 'report_file=%s\n' "$REPORT"
printf 'openstack_auth_loaded=%s\n' "${OS_AUTH_URL:+yes}"
printf 'NOTE=Passwords, DB URLs, RabbitMQ URLs and tokens are intentionally not collected.\n'

section "SOFTWARE VERSIONS"
for bin in openstack virsh mysql git; do
    if have "$bin"; then
        printf '%s=%s\n' "$bin" "$(command -v "$bin")"
    else
        printf '%s=not-found\n' "$bin"
    fi
done
if have openstack; then run_ro "OpenStack client version" openstack --version; fi
if [[ -x "$NOVA_MANAGE" ]]; then
    run_ro "Nova version" "$NOVA_MANAGE" --version
fi

section "NOVA CONFIGURATION - SAFE FIELDS ONLY"
for cfg in /etc/nova/nova.conf /etc/nova/nova-cpu.conf; do
    [[ -r "$cfg" ]] || { echo "not-readable=$cfg"; continue; }
    echo "[$cfg]"
    awk '
      /^[[:space:]]*\[/ { section=$0 }
      /^[[:space:]]*(host|my_ip|compute_driver|virt_type|instances_path|enabled|rpc_response_timeout)[[:space:]]*=/ {
        print section " " $0
      }
      /^[[:space:]]*(connection|transport_url)[[:space:]]*=/ {
        key=$0
        sub(/^[[:space:]]*/, "", key)
        sub(/[[:space:]]*=.*/, "", key)
        print section " " key "=<configured; value withheld>"
      }
    ' "$cfg"
done

section "SYSTEMD SERVICE STATES"
for unit in devstack@n-api.service devstack@n-cond-cell1.service devstack@n-cpu.service \
            devstack@placement-api.service devstack@q-svc.service; do
    run_ro "$unit" systemctl show "$unit" --no-pager \
        -p Id -p LoadState -p ActiveState -p SubState -p Result
done

section "NOVA CELL REGISTRY AND HOST MAPPINGS"
if [[ -x "$NOVA_MANAGE" ]]; then
    run_ro "nova-manage cell_v2 list_cells" \
        "$NOVA_MANAGE" --config-file /etc/nova/nova.conf cell_v2 list_cells
    run_ro "nova-manage cell_v2 list_hosts" \
        "$NOVA_MANAGE" --config-file /etc/nova/nova.conf cell_v2 list_hosts
else
    echo "nova-manage not found: $NOVA_MANAGE"
fi

section "LIBVIRT DOMAINS"
if have virsh; then
    run_ro "virsh list --all" sudo virsh list --all
    run_ro "virsh list --all --uuid" sudo virsh list --all --uuid
    while IFS= read -r uuid; do
        [[ "$uuid" =~ ^[0-9a-fA-F-]{36}$ ]] || continue
        domain="instance-$uuid"
        section "LIBVIRT DOMAIN $uuid"
        run_ro "domain info" sudo virsh dominfo "$domain"
        run_ro "domain block devices (paths only)" sudo virsh domblklist "$domain" --details
        run_ro "domain interfaces" sudo virsh domiflist "$domain"
    done < <(sudo virsh list --all --uuid 2>/dev/null || true)
else
    echo "virsh not found"
fi

section "NOVA INSTANCE DIRECTORY INVENTORY"
INSTANCE_DIR="/opt/stack/data/nova/instances"
if [[ -d "$INSTANCE_DIR" ]]; then
    run_ro "instance directory metadata" sudo find "$INSTANCE_DIR" -mindepth 1 -maxdepth 2 \
        -printf '%y %u:%g %s %TY-%Tm-%TdT%TH:%TM %p\n'
else
    echo "not-found=$INSTANCE_DIR"
fi

section "NOVA LOG EXCERPTS - FILTERED"
for logfile in /var/log/nova/nova-compute.log /var/log/nova/nova-conductor.log; do
    if [[ -r "$logfile" ]]; then
        echo "[$logfile]"
        # Keep only diagnostic patterns and redact URI credentials and common secrets.
        tail -n 250 "$logfile" 2>/dev/null |
          grep -Ei 'ERROR|CRITICAL|Traceback|InvalidConfiguration|existing instances|compute node|cell|hypervisor' |
          sed -E \
            -e 's#(://[^:/[:space:]]+:)[^@/[:space:]]+@#\1<REDACTED>@#g' \
            -e 's#(password|passwd|token|secret)([=:][[:space:]]*)[^[:space:],;]+#\1\2<REDACTED>#Ig' |
          tail -n 80 || true
    else
        echo "not-readable=$logfile"
    fi
done

section "OPENSTACK CONTROL PLANE"
if have openstack && [[ -n "${OS_AUTH_URL:-}" ]]; then
    run_ro "compute services" openstack compute service list --long
    run_ro "hypervisors" openstack hypervisor list --long
    run_ro "servers visible to admin" openstack server list --all-projects --long
    run_ro "projects" openstack project list --long
    run_ro "images" openstack image list --long
    run_ro "networks" openstack network list --long
    run_ro "routers" openstack router list --long
    run_ro "ports" openstack port list --long
    run_ro "subnets" openstack subnet list
    run_ro "volumes" openstack volume list --long
else
    echo "Admin credentials not detected. Run: source $TOP_DIR/openrc admin admin"
fi

section "DATABASE BACKUP INVENTORY - FILENAMES ONLY"
for dir in /opt/stack/data/backups /var/backups /root; do
    [[ -d "$dir" ]] || continue
    echo "[$dir]"
    find "$dir" -maxdepth 2 -type f \
      \( -iname '*nova*' -o -iname '*keystone*' -o -iname '*mysql*' -o -iname '*mariadb*' \) \
      -printf '%TY-%Tm-%TdT%TH:%TM %s %p\n' 2>/dev/null | sed -n '1,100p'
done

section "END OF REPORT"
cat <<'EOF'
Collection completed. This script performed read-only inspection.
It did not start/stop services, alter configuration, modify databases,
change resource ownership, or modify guest disks.
Do not restart nova-compute or run DevStack reset scripts until the report
has been reviewed and a recovery path has been approved.
EOF

printf '\nREPORT_PATH=%s\n' "$REPORT"

if ((UPLOAD)); then
    section "OPTIONAL GITHUB UPLOAD"
    echo "Target repository: ameryhusam/devstack"
    echo "Target branch: $UPLOAD_BRANCH"
    echo "Only this report file will be committed; no source/config files are added."
    echo "The report contains infrastructure identifiers and paths."
    read -r -p "Upload this report to the private GitHub repository? Type YES: " answer
    if [[ "$answer" != "YES" ]]; then
        echo "Upload skipped. Report remains at: $REPORT"
        exit 0
    fi

    if ! have git || ! git -C "$TOP_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        echo "ERROR: Git repository not available at $TOP_DIR; report was not uploaded."
        exit 3
    fi
    if ! git -C "$TOP_DIR" remote get-url "$REMOTE" >/dev/null 2>&1; then
        echo "ERROR: Git remote '$REMOTE' is not configured; report was not uploaded."
        exit 3
    fi
    if ! git -C "$TOP_DIR" config user.name >/dev/null ||
       ! git -C "$TOP_DIR" config user.email >/dev/null; then
        echo "ERROR: Git author identity is not configured for this repository."
        echo "Configure git user.name and user.email as stack, then rerun with --upload."
        exit 3
    fi

    TMP_WORKTREE="$(mktemp -d "${TMPDIR:-/tmp}/nova-audit-upload.XXXXXX")"
    cleanup() {
        git -C "$TOP_DIR" worktree remove --force "$TMP_WORKTREE" >/dev/null 2>&1 || true
        rm -rf "$TMP_WORKTREE"
    }
    trap cleanup EXIT

    if git -C "$TOP_DIR" ls-remote --exit-code --heads "$REMOTE" "$UPLOAD_BRANCH" >/dev/null 2>&1; then
        git -C "$TOP_DIR" fetch "$REMOTE" "refs/heads/$UPLOAD_BRANCH"
        BASE_REF=FETCH_HEAD
    else
        BASE_REF=HEAD
    fi

    git -C "$TOP_DIR" worktree add --detach "$TMP_WORKTREE" "$BASE_REF"
    mkdir -p "$TMP_WORKTREE/diagnostics/reports"
    cp "$REPORT" "$TMP_WORKTREE/diagnostics/reports/nova-audit-$STAMP.txt"
    chmod 600 "$TMP_WORKTREE/diagnostics/reports/nova-audit-$STAMP.txt"
    git -C "$TMP_WORKTREE" add -- "diagnostics/reports/nova-audit-$STAMP.txt"
    git -C "$TMP_WORKTREE" commit -m "Add Nova diagnostic report $STAMP"
    git -C "$TMP_WORKTREE" push "$REMOTE" "HEAD:refs/heads/$UPLOAD_BRANCH"
    echo "UPLOAD_SUCCESS=1"
    echo "REPORT_BRANCH=$UPLOAD_BRANCH"
    echo "REPORT_PATH=diagnostics/reports/nova-audit-$STAMP.txt"
else
    echo "UPLOAD_NOT_REQUESTED=1"
    echo "To upload after review, rerun with --upload."
fi
