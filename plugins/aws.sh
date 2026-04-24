#!/usr/bin/env bash
set -euo pipefail

# AWS-specific functions
create_instance() {
  INSTANCE_NAME="$1"
  echo "🔧 Creating EC2 instance: $INSTANCE_NAME"
  aws ec2 run-instances --image-id ami-0c02fb55956c7d316 --instance-type t3.micro --count 1 --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$INSTANCE_NAME}]"
  echo "✅ EC2 instance $INSTANCE_NAME created"
}

destroy_instance() {
  INSTANCE_ID="$1"
  echo "🔧 Terminating EC2 instance: $INSTANCE_ID"
  aws ec2 terminate-instances --instance-ids "$INSTANCE_ID"
  echo "✅ EC2 instance $INSTANCE_ID terminated"
}

list_instances() {
  echo "🔧 Listing EC2 instances..."
  aws ec2 describe-instances --query "Reservations[*].Instances[*].[InstanceId,Tags[?Key=='Name'].Value|[0],State.Name]" --output table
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
