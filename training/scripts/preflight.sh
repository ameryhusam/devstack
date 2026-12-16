#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/lab.env"
TEMPLATE="${ROOT_DIR}/heat/telco-training.yaml"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "ERROR: $ENV_FILE not found."
  echo "Copy training/config/lab.env.example to training/config/lab.env and fill required values."
  exit 2
fi

# The file is a local operator-owned config file, not a secret store.
# shellcheck disable=SC1090
source "$ENV_FILE"

: "${LAB_IMAGE_ID:?Set LAB_IMAGE_ID in training/config/lab.env}"
: "${LAB_NETWORK_ID:?Set LAB_NETWORK_ID in training/config/lab.env}"
: "${LAB_SSH_CIDR:?Set LAB_SSH_CIDR in training/config/lab.env}"
: "${LAB_SSH_PUBLIC_KEY_FILE:?Set LAB_SSH_PUBLIC_KEY_FILE in training/config/lab.env}"

LAB_FLAVOR="${LAB_FLAVOR:-m1.small}"
LAB_STACK_NAME="${LAB_STACK_NAME:-telco-training}"
LAB_LOGIN_USER="${LAB_LOGIN_USER:-labadmin}"

for cmd in openstack python3; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "ERROR: missing command: $cmd"; exit 2; }
done

if [[ ! -f "$TEMPLATE" ]]; then
  echo "ERROR: Heat template not found: $TEMPLATE"
  exit 2
fi

if [[ -z "${OS_AUTH_URL:-}" || -z "${OS_PROJECT_NAME:-}" ]]; then
  echo "ERROR: OpenStack credentials are not loaded. Run: source openrc admin admin"
  exit 2
fi

if [[ ! -r "$LAB_SSH_PUBLIC_KEY_FILE" ]]; then
  echo "ERROR: SSH public key is not readable: $LAB_SSH_PUBLIC_KEY_FILE"
  exit 2
fi

if ! grep -Eq '^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp[0-9]+) ' "$LAB_SSH_PUBLIC_KEY_FILE"; then
  echo "ERROR: file does not look like an OpenSSH public key."
  exit 2
fi

python3 - "$LAB_SSH_CIDR" <<'PY'
import ipaddress
import sys
try:
    net = ipaddress.ip_network(sys.argv[1], strict=False)
except ValueError as exc:
    raise SystemExit(f"ERROR: invalid LAB_SSH_CIDR: {exc}")
if net.prefixlen == 0:
    raise SystemExit("ERROR: unrestricted SSH ingress is blocked; use a trusted /32 or narrower CIDR.")
PY

echo "===== READ-ONLY TRAINING PREFLIGHT ====="
echo "Project: ${OS_PROJECT_NAME}"
echo "Stack: $LAB_STACK_NAME"
echo "Flavor: $LAB_FLAVOR"

echo
echo "===== NOVA COMPUTE SERVICE ====="
COMPUTE_ROWS="$(openstack compute service list --service nova-compute -f value -c Host 2>&1)" || {
  echo "$COMPUTE_ROWS"; echo "ERROR: Nova compute API query failed."; exit 1;
}
if [[ -z "$COMPUTE_ROWS" ]]; then
  echo "ERROR: no nova-compute service is registered. Stop; repair Nova first."
  exit 1
fi
printf '%s\n' "$COMPUTE_ROWS"

echo
echo "===== HYPERVISOR ====="
HYPERVISORS="$(openstack hypervisor list -f value -c ID 2>&1)" || {
  echo "$HYPERVISORS"; echo "ERROR: hypervisor query failed."; exit 1;
}
if [[ -z "$HYPERVISORS" ]]; then
  echo "ERROR: no hypervisor is visible. Stop; repair Nova first."
  exit 1
fi

echo
echo "===== GLANCE IMAGE ====="
openstack image show "$LAB_IMAGE_ID" -f yaml

echo
echo "===== NOVA FLAVOR ====="
FLAVOR_JSON="$(openstack flavor show "$LAB_FLAVOR" -f json 2>&1)" || {
  echo "$FLAVOR_JSON"; echo "ERROR: flavor is not visible to the current project."; exit 1;
}
printf '%s\n' "$FLAVOR_JSON" | python3 -c '
import json,sys
f=json.load(sys.stdin)
actual=(int(f.get("vcpus", -1)), int(f.get("ram", -1)), int(f.get("disk", -1)))
expected=(1, 2048, 20)
print("vCPUs=%s RAM_MB=%s root_disk_GB=%s" % actual)
if actual != expected:
    raise SystemExit("ERROR: expected m1.small-equivalent (1 vCPU, 2048 MB RAM, 20 GB root disk); got %r" % (actual,))
'

echo
echo "===== NEUTRON NETWORK ====="
openstack network show "$LAB_NETWORK_ID" -f yaml

echo
echo "===== HEAT API ====="
HEAT_STATUS="$(openstack orchestration service list -f value 2>&1)" || {
  echo "$HEAT_STATUS"
  echo "ERROR: Heat API is unavailable. Do not deploy until the HTTP 503 is fixed."
  exit 1
}
if [[ -z "$HEAT_STATUS" ]]; then
  echo "ERROR: Heat returned no service rows. Verify Heat API/engine health."
  exit 1
fi
printf '%s\n' "$HEAT_STATUS"

echo
echo "===== STACK DUPLICATE CHECK ====="
if openstack stack show "$LAB_STACK_NAME" >/dev/null 2>&1; then
  echo "ERROR: stack '$LAB_STACK_NAME' already exists."
  echo "Inspect it and use a reviewed stack update; do not create a duplicate."
  exit 1
fi

echo
echo "PASS: API prerequisites and input files are visible."
echo "This does not verify available physical RAM/CPU or guarantee VM boot."
