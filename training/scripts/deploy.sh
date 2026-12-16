#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/lab.env"
TEMPLATE="${ROOT_DIR}/heat/telco-training.yaml"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "ERROR: $ENV_FILE not found."
  exit 2
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

: "${LAB_IMAGE_ID:?Set LAB_IMAGE_ID}"
: "${LAB_NETWORK_ID:?Set LAB_NETWORK_ID}"
: "${LAB_SSH_CIDR:?Set LAB_SSH_CIDR}"
: "${LAB_SSH_PUBLIC_KEY_FILE:?Set LAB_SSH_PUBLIC_KEY_FILE}"

LAB_FLAVOR="${LAB_FLAVOR:-m1.medium}"
LAB_STACK_NAME="${LAB_STACK_NAME:-telco-training}"
LAB_LOGIN_USER="${LAB_LOGIN_USER:-labadmin}"

# Always run read-only checks immediately before a create.
bash "${ROOT_DIR}/scripts/preflight.sh"

SSH_PUBLIC_KEY="$(cat -- "$LAB_SSH_PUBLIC_KEY_FILE")"

echo
echo "About to create Heat stack: $LAB_STACK_NAME"
echo "Resources: one Ubuntu VM and one stack-owned SSH security group."
echo "No existing networks, subnets, routers, images, or flavors will be created or deleted."
read -r -p "Type CREATE-$LAB_STACK_NAME to continue: " CONFIRM
if [[ "$CONFIRM" != "CREATE-$LAB_STACK_NAME" ]]; then
  echo "Cancelled; no resources were created."
  exit 0
fi

openstack stack create \
  --wait \
  --template "$TEMPLATE" \
  --parameter "image_id=$LAB_IMAGE_ID" \
  --parameter "flavor=$LAB_FLAVOR" \
  --parameter "private_network_id=$LAB_NETWORK_ID" \
  --parameter "ssh_cidr=$LAB_SSH_CIDR" \
  --parameter "login_user=$LAB_LOGIN_USER" \
  --parameter "ssh_public_key=$SSH_PUBLIC_KEY" \
  "$LAB_STACK_NAME"

echo
echo "Stack create request completed. Inspect with:"
echo "  openstack stack show $LAB_STACK_NAME"
echo "  openstack stack resource list $LAB_STACK_NAME"
