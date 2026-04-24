#!/usr/bin/env bash
set -euo pipefail

# OCI-specific functions
create_instance() {
  INSTANCE_NAME="$1"
  echo "🔧 Creating OCI instance: $INSTANCE_NAME"
  oci compute instance launch --compartment-id $OCI_COMPARTMENT_ID --availability-domain $OCI_AD --shape "VM.Standard.E2.1.Micro" --display-name "$INSTANCE_NAME"
  echo "✅ OCI instance $INSTANCE_NAME created"
}

destroy_instance() {
  INSTANCE_ID="$1"
  echo "🔧 Terminating OCI instance: $INSTANCE_ID"
  oci compute instance terminate --instance-id "$INSTANCE_ID" --force
  echo "✅ OCI instance $INSTANCE_ID terminated"
}

list_instances() {
  echo "🔧 Listing OCI instances..."
  oci compute instance list --compartment-id $OCI_COMPARTMENT_ID --output table
}

case "$1" in
  create)
    create_instance "$2"
    ;;
  destroy)
    destroy_instance "$2"
    ;;
  list)
    list_instances
    ;;
  *)
    echo "❌ Invalid command! Use create, destroy, or list."
    exit 1
    ;;
esac
