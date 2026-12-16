#!/usr/bin/env bash
# Whole-project read-only diagnostic collector. Run as stack.
set -Eeuo pipefail
umask 077
REPO_DIR="${REPO_DIR:-/opt/stack/devstack}"
REMOTE="${DIAG_GIT_REMOTE:-github}"
BRANCH="${DIAG_GIT_BRANCH:-training-orchestration-20261216}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
LOCAL_ROOT="${DIAG_LOCAL_ROOT:-$HOME/diagnostic}"
RUN_DIR="$LOCAL_ROOT/$STAMP"
UPLOAD=0
while (($#)); do
  case "$1" in
    --upload) UPLOAD=1; shift ;;
    -h|--help) echo "Usage: bash diagnostic/run.sh [--upload]"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done
[[ "$(id -un)" == stack ]] || { echo "Run as stack, not root." >&2; exit 2; }
[[ -d "$REPO_DIR/.git" ]] || { echo "DevStack repository not found: $REPO_DIR" >&2; exit 2; }
mkdir -p "$RUN_DIR"; chmod 700 "$LOCAL_ROOT" "$RUN_DIR"
have(){ command -v "$1" >/dev/null 2>&1; }
run(){ printf '\n$'; printf ' %q' "$@"; printf '\n'; local rc=0; "$@" 2>&1 || rc=$?; echo "[exit_code=$rc]"; return 0; }
section(){ printf '\n========== %s ==========\n' "$1"; }

collect_system(){
 section "HOST"; date -u +%FT%TZ; hostnamectl 2>/dev/null | sed -n '1,16p' || true
 uname -a; grep -E '^(PRETTY_NAME|VERSION_ID|VERSION_CODENAME)=' /etc/os-release || true
 section "CPU MEMORY STORAGE"; run nproc; run free -h; run df -hT
 run lsblk -o NAME,TYPE,SIZE,FSTYPE,MOUNTPOINTS
 section "VIRTUALIZATION"; systemd-detect-virt 2>&1 || true
 [[ -e /dev/kvm ]] && ls -l /dev/kvm || echo "/dev/kvm absent"
 modinfo sctp 2>/dev/null | sed -n '1,8p' || echo "SCTP module unavailable"
 grep -w sctp /proc/modules 2>/dev/null || true
 section "NETWORK"; run ip -brief link; run ip -brief address; run ip route
 section "FAILED UNITS"; run systemctl --failed --no-pager
}
collect_virtualization(){
 section "LIBVIRT"
 if have virsh; then
  run sudo virsh version; run sudo virsh list --all; run sudo virsh pool-list --all
  while read -r uuid; do
   [[ "$uuid" =~ ^[0-9a-fA-F-]{36}$ ]] || continue
   echo "DOMAIN $uuid"; sudo virsh dominfo "instance-$uuid" 2>&1 || true
   sudo virsh domblklist "instance-$uuid" --details 2>&1 || true
   sudo virsh domiflist "instance-$uuid" 2>&1 || true
  done < <(sudo virsh list --all --uuid 2>/dev/null || true)
 else echo "virsh NOT_INSTALLED"; fi
 section "NOVA INSTANCE FILES"
 if [[ -d /opt/stack/data/nova/instances ]]; then
  sudo find /opt/stack/data/nova/instances -mindepth 1 -maxdepth 2 -printf '%y %u:%g %s %TY-%Tm-%TdT%TH:%TM %p\n' 2>&1 | sed -n '1,250p'
 else echo "Nova instances directory NOT_FOUND"; fi
}
collect_openstack(){
 section "OPENSTACK API"
 if ! have openstack; then echo "CLI NOT_INSTALLED"; return; fi
 run openstack --version
 if [[ -z "${OS_AUTH_URL:-}" ]]; then echo "Admin auth not loaded; source /opt/stack/devstack/openrc admin admin"; return; fi
 echo "OS_AUTH_URL is set; value withheld"
 for args in "compute service list --long" "hypervisor list --long" "server list --all-projects --long" "project list --long" "image list --long" "network list --long" "subnet list" "router list --long" "port list --long" "volume list --long" "endpoint list"; do
  echo "--- openstack $args ---"
  # Split only fixed command strings declared in this script.
  read -r -a cmd <<< "$args"
  openstack "${cmd[@]}" 2>&1 || true
 done
}
collect_nova(){
 section "NOVA CONFIGURATION FILE INVENTORY"
 for cfg in /etc/nova/nova.conf /etc/nova/nova-cpu.conf /opt/stack/etc/nova/nova.conf /opt/stack/etc/nova/nova-cpu.conf; do
  [[ -e "$cfg" ]] || continue
  echo "[$cfg]"
  sudo stat -c 'owner=%U:%G mode=%a size=%s modified=%y' "$cfg" 2>&1 || true
  if ! sudo test -r "$cfg"; then echo "NOT_READABLE_EVEN_WITH_SUDO"; continue; fi
  # Print only an allow-list of non-secret Nova settings. All connection
  # strings, passwords, tokens, URLs and credentials are deliberately omitted.
  sudo awk '
   /^[[:space:]]*\[/ { section=$0 }
   /^[[:space:]]*[#;]/ { next }
   /^[[:space:]]*$/ { next }
   {
    line=$0
    if (line !~ /^[[:space:]]*[A-Za-z0-9_.-]+[[:space:]]*=/) next
    key=line
    sub(/^[[:space:]]*/, "", key)
    sub(/[[:space:]]*=.*/, "", key)
    value=line
    sub(/^[^=]*=[[:space:]]*/, "", value)
    if ((section=="[DEFAULT]" || section=="[default]") &&
        key ~ /^(host|my_ip|compute_driver|state_path|instances_path|enabled_apis|use_neutron|firewall_driver|cpu_allocation_ratio|ram_allocation_ratio|reserved_host_memory_mb|vif_plugging_timeout|vif_plugging_is_fatal)$/) {
      print section " " key "=" value
    } else if (section=="[libvirt]" &&
        key ~ /^(virt_type|cpu_mode|cpu_model|images_type|disk_cachemodes|hw_machine_type)$/) {
      print section " " key "=" value
    } else if (key ~ /^(transport_url|connection|connection_uri|password|username|auth_url|memcached_servers|metadata_proxy_shared_secret|service_password)$/) {
      print section " " key "=<REDACTED>"
    }
   }' "$cfg" 2>&1
 done
 section "NOVA COMPUTE SYSTEMD DEFINITION"
 for unit in devstack@n-cpu.service; do
  systemctl show "$unit" --no-pager \
   -p LoadState -p ActiveState -p SubState -p Result \
   -p FragmentPath -p DropInPaths -p EnvironmentFiles -p ExecStart 2>&1 || true
 done
 section "NOVA CELLS AND HOST REGISTRATION"
 NM=/opt/stack/data/venv/bin/nova-manage
 if [[ -x "$NM" ]]; then
  run "$NM" --config-file /etc/nova/nova.conf cell_v2 list_cells
  run "$NM" --config-file /etc/nova/nova.conf cell_v2 list_hosts
 else echo "nova-manage NOT_FOUND at $NM"; fi
 section "NOVA SERVICE AND PLACEMENT API VIEWS"
 if have openstack && [[ -n "${OS_AUTH_URL:-}" ]]; then
  run openstack compute service list --service nova-compute --long
  run openstack hypervisor list --long
  run openstack resource provider list
  run openstack endpoint list --service placement
 else echo "OpenStack admin authentication not loaded"; fi
 section "NOVA SERVICE STATES"
 for u in devstack@n-api devstack@n-api-meta devstack@n-cond-cell1 devstack@n-cpu; do
  run systemctl show "$u.service" --no-pager -p LoadState -p ActiveState -p SubState -p Result
 done
 section "NOVA COMPUTE JOURNAL - RECENT ERRORS"
 for u in devstack@n-cpu devstack@n-cond-cell1 devstack@n-api; do
  echo "[$u]"
  sudo journalctl -u "$u.service" --since "2 hours ago" --no-pager 2>/dev/null |
   grep -Ei 'ERROR|CRITICAL|Traceback|InvalidConfiguration|exception|failed|refusing to start|hypervisor' |
   sed -E 's#(://[^:/[:space:]]+:)[^@/[:space:]]+@#\1<REDACTED>@#g; s#(password|passwd|token|secret)[=:][^[:space:]]+#\1=<REDACTED>#Ig' |
   tail -n 100 || true
 done
}

collect_infra(){
 section "OPENSTACK SERVICE PROCESSES"
 systemctl list-units --all --type=service --no-pager 2>/dev/null |
  grep -Ei 'devstack@|apache2|mariadb|mysql|rabbitmq|ovn|ovs|libvirt|placement|keystone|glance|neutron|cinder|nova' | sed -n '1,220p' || true
 for u in mariadb mysql rabbitmq-server; do run systemctl show "$u.service" --no-pager -p LoadState -p ActiveState -p SubState -p Result; done
 section "OVN OVS"
 for b in ovs-vsctl ovn-nbctl ovn-sbctl; do
  if have "$b"; then echo "$b installed"; else echo "$b NOT_INSTALLED"; fi
 done
 if have ovs-vsctl; then run sudo ovs-vsctl show; run sudo ovs-vsctl list-br; fi
 if have ovn-nbctl; then run sudo ovn-nbctl show; fi
 if have ovn-sbctl; then run sudo ovn-sbctl show; fi
}
collect_kubernetes(){
 section "KUBERNETES RUNTIMES"
 for b in kubeadm kubectl kubelet containerd crictl ctr helm k3s; do
  if have "$b"; then echo "$b=$(command -v "$b")"; else echo "$b NOT_INSTALLED"; fi
 done
 if have kubeadm; then run kubeadm version -o short; fi
 if have kubectl; then
  run kubectl config current-context; run kubectl get nodes -o wide
  run kubectl get namespaces; run kubectl get pods -A -o wide
  run kubectl get services -A -o wide; run kubectl get deployments -A
  run kubectl get storageclass
 elif have k3s; then run sudo k3s kubectl get nodes; run sudo k3s kubectl get pods -A
 fi
 if have crictl; then run sudo crictl info; run sudo crictl ps -a; fi
 if have ctr; then run sudo ctr version; fi
 if have helm; then run helm list -A; fi
 for u in kubelet containerd k3s; do run systemctl show "$u.service" --no-pager -p LoadState -p ActiveState -p SubState -p Result; done
}
collect_telecom(){
 section "TELECOM OPEN5GS"
 for b in open5gs-mmed open5gs-amfd open5gs-smfd open5gs-upfd mongosh; do
  if have "$b"; then echo "$b=$(command -v "$b")"; else echo "$b NOT_INSTALLED"; fi
 done
 systemctl list-units --all --type=service --no-pager 2>/dev/null |
  grep -Ei 'open5gs|mme|amf|smf|upf|sgw|hss|pcrf|mongo|srsran|ueransim' || true
 ps -eo pid,comm --sort=comm 2>/dev/null |
  grep -Ei '[o]pen5gs|[s]rsran|[u]eransim|[m]me|[a]mf|[s]mf|[u]pf|[h]ss' |
  sed -E 's#(password|passwd|token|secret)=([^ ]+)#\1=<REDACTED>#Ig' || true
 run ss -lntup
 for d in /opt/telecom /opt/telecom/open5gs-source /root/lte4g-lab; do
  if [[ -d "$d" ]]; then echo "[$d]"; git -C "$d" status --short --branch 2>/dev/null || true; git -C "$d" log -1 --oneline 2>/dev/null || true
  else echo "$d NOT_FOUND"; fi
 done
}
collect_monitoring(){
 section "MONITORING"
 for b in prometheus promtool grafana-server; do
  if have "$b"; then echo "$b installed"; else echo "$b NOT_INSTALLED"; fi
 done
 for u in prometheus grafana-server; do run systemctl show "$u.service" --no-pager -p LoadState -p ActiveState -p SubState -p Result; done
 if have kubectl; then kubectl get pods -A 2>&1 | grep -Ei 'prometheus|grafana|alertmanager|exporter' || true; fi
}
collect_project(){
 section "PROJECT GIT STATE"
 git -C "$REPO_DIR" branch --show-current
 git -C "$REPO_DIR" log -1 --format='commit=%H%nsubject=%s%nauthor_date=%aI'
 git -C "$REPO_DIR" status --short --branch
 git -C "$REPO_DIR" remote -v | sed -E 's#(https?://)[^/@]+:[^/@]+@#\1<REDACTED>@#g'
 section "BACKUP FILE INVENTORY - METADATA ONLY"
 for d in /opt/stack/data/backups /var/backups /root/lte4g-reset-backups; do
  [[ -d "$d" ]] || continue
  find "$d" -maxdepth 3 -type f \( -iname '*nova*' -o -iname '*keystone*' -o -iname '*mysql*' -o -iname '*mariadb*' -o -iname '*lte*' -o -iname '*open5gs*' \) -printf '%TY-%Tm-%TdT%TH:%TM %s %p\n' 2>/dev/null | sed -n '1,120p'
 done
}

MODULES=(system virtualization openstack nova infrastructure kubernetes telecom monitoring project)
FUNCS=(collect_system collect_virtualization collect_openstack collect_nova collect_infra collect_kubernetes collect_telecom collect_monitoring collect_project)
for i in "${!MODULES[@]}"; do
 m="${MODULES[$i]}"; "${FUNCS[$i]}" > "$RUN_DIR/$m.txt" 2>&1 || echo "MODULE_COLLECTION_ERROR=$m" >> "$RUN_DIR/$m.txt"
 chmod 600 "$RUN_DIR/$m.txt"
done
REPORT="$RUN_DIR/report.md"
{
 echo "# Telecom Cloud Project Diagnostic"
 echo "Report ID: $STAMP"
 echo "Collected UTC: $(date -u +%FT%TZ)"
 echo "Host: $(hostname -f 2>/dev/null || hostname)"
 echo "Branch: $(git -C "$REPO_DIR" branch --show-current)"
 echo "Commit: $(git -C "$REPO_DIR" rev-parse HEAD)"
 echo
 echo "## Modules"
 for m in "${MODULES[@]}"; do echo "- $m: collected; see detailed module report"; done
 echo
 for m in "${MODULES[@]}"; do
  echo "## $m"
  echo
  cat "$RUN_DIR/$m.txt"
  echo
 done
 echo "Safety: read-only collection. No database writes, service restarts, cloud resource changes, or guest disk modifications."
 echo "Privacy: report includes host metadata, resource IDs, IP/MAC addresses and file paths. Review before uploading."
} > "$REPORT"
chmod 600 "$REPORT"
cp "$REPORT" "$LOCAL_ROOT/latest.md"; chmod 600 "$LOCAL_ROOT/latest.md"
echo "LOCAL_REPORT=$REPORT"
echo "LOCAL_LATEST=$LOCAL_ROOT/latest.md"

if ((UPLOAD)); then
 echo "Upload target: $REMOTE / $BRANCH"
 read -r -p "Upload report to the private GitHub repository? Type YES: " answer
 [[ "$answer" == YES ]] || { echo "UPLOAD_SKIPPED=1"; exit 0; }
 git -C "$REPO_DIR" config user.name >/dev/null || { echo "Configure git user.name first"; exit 3; }
 git -C "$REPO_DIR" config user.email >/dev/null || { echo "Configure git user.email first"; exit 3; }
 git -C "$REPO_DIR" remote get-url "$REMOTE" >/dev/null || { echo "Remote $REMOTE missing"; exit 3; }
 WORK="$(mktemp -d "${TMPDIR:-/tmp}/project-diagnostic.XXXXXX")"; rmdir "$WORK"
 git -C "$REPO_DIR" fetch "$REMOTE" "refs/heads/$BRANCH"
 git -C "$REPO_DIR" worktree add --detach "$WORK" FETCH_HEAD
 trap 'git -C "$REPO_DIR" worktree remove --force "$WORK" >/dev/null 2>&1 || true; rm -rf "$WORK"' EXIT
 mkdir -p "$WORK/diagnostic/reports/history/$STAMP" "$WORK/diagnostic/reports/services"
 cp "$REPORT" "$WORK/diagnostic/reports/latest.md"
 cp "$REPORT" "$WORK/diagnostic/reports/history/$STAMP/report.md"
 for m in "${MODULES[@]}"; do
  mkdir -p "$WORK/diagnostic/reports/services/$m"
  cp "$RUN_DIR/$m.txt" "$WORK/diagnostic/reports/services/$m/latest.txt"
  cp "$RUN_DIR/$m.txt" "$WORK/diagnostic/reports/history/$STAMP/$m.txt"
 done
 git -C "$WORK" add -- diagnostic/reports/latest.md diagnostic/reports/history/"$STAMP" diagnostic/reports/services
 git -C "$WORK" commit -m "Update whole-project diagnostic $STAMP"
 git -C "$WORK" push "$REMOTE" "HEAD:refs/heads/$BRANCH"
 echo "UPLOAD_SUCCESS=1"
 echo "REPORT_URL=https://github.com/ameryhusam/devstack/blob/$BRANCH/diagnostic/reports/latest.md"
 echo "HISTORY_PATH=diagnostic/reports/history/$STAMP/"
else echo "UPLOAD_NOT_REQUESTED=1"; fi
