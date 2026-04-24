#!/usr/bin/env bash
set -euo pipefail

# Function to terminate an EC2 instance
destroy_instance() {
  INSTANCE_ID="$1"
  
  echo "Terminating EC2 instance with ID: $INSTANCE_ID"

  # Retrieve instance details before termination for final confirmation
  echo "🔍 Retrieving details for EC2 instance with ID: $INSTANCE_ID"
  aws ec2 describe-instances --instance-ids "$INSTANCE_ID" --query "Reservations[].Instances[].[InstanceId,State.Name]" --output table --no-paginate

  # Run AWS CLI to terminate the instance
  aws ec2 terminate-instances --instance-ids "$INSTANCE_ID" --output table --no-paginate

  echo "✅ Instance with ID $INSTANCE_ID has been terminated."
}

# Function to clean up EBS volumes
cleanup_ebs_volumes() {
  echo "🔧 Cleaning up EBS volumes..."
  
  # Get the list of unattached volumes
  VOLUMES=$(aws ec2 describe-volumes --filters Name=status,Values=available --query "Volumes[*].VolumeId" --output text --no-paginate)
  
  # If volumes are found, delete them
  if [[ -n "$VOLUMES" ]]; then
    for VOLUME_ID in $VOLUMES; do
      echo "🔧 Deleting EBS volume: $VOLUME_ID"
      aws ec2 delete-volume --volume-id "$VOLUME_ID" --no-paginate
    done
  else
    echo "No EBS volumes found to clean up."
  fi
}

# Function to clean up Elastic IPs
cleanup_eips() {
  echo "🔧 Cleaning up Elastic IPs..."
  
  # Get the list of allocated Elastic IPs
  EIPS=$(aws ec2 describe-addresses --query "Addresses[?AssociationId==null].AllocationId" --output text --no-paginate)
  
  # If Elastic IPs are found, release them
  if [[ -n "$EIPS" ]]; then
    for ALLOCATION_ID in $EIPS; do
      echo "🔧 Releasing Elastic IP: $ALLOCATION_ID"
      aws ec2 release-address --allocation-id "$ALLOCATION_ID" --no-paginate
    done
  else
    echo "No Elastic IPs found to release."
  fi
}

# Function to clean up snapshots
cleanup_snapshots() {
  echo "🔧 Cleaning up Snapshots..."
  
  # Get the list of snapshots
  SNAPSHOTS=$(aws ec2 describe-snapshots --filters Name=owner-id,Values=$(aws sts get-caller-identity --query Account --output text) --query "Snapshots[*].SnapshotId" --output text --no-paginate)
  
  # If snapshots are found, delete them
  if [[ -n "$SNAPSHOTS" ]]; then
    for SNAPSHOT_ID in $SNAPSHOTS; do
      echo "🔧 Deleting Snapshot: $SNAPSHOT_ID"
      aws ec2 delete-snapshot --snapshot-id "$SNAPSHOT_ID" --no-paginate
    done
  else
    echo "No snapshots found to delete."
  fi
}

# Function to clean up security groups
cleanup_security_groups() {
  echo "🔧 Cleaning up Security Groups..."

  # Get the list of security groups (excluding default)
  SECURITY_GROUPS=$(aws ec2 describe-security-groups --query "SecurityGroups[?GroupName!='default'].GroupId" --output text --no-paginate)
  
  # If security groups are found, delete them
  if [[ -n "$SECURITY_GROUPS" ]]; then
    for SG_ID in $SECURITY_GROUPS; do
      echo "🔧 Deleting Security Group: $SG_ID"
      aws ec2 delete-security-group --group-id "$SG_ID" --no-paginate
    done
  else
    echo "No security groups found to delete."
  fi
}

# Ensure the user provides an instance ID
if [ -z "${1:-}" ]; then
  echo "❌ Instance ID is required. Usage: ./cli destroy <instance-id>"
  exit 1
fi

INSTANCE_ID="$1"

# Call the function to destroy the instance
destroy_instance "$INSTANCE_ID"

# Call functions to clean up associated resources
cleanup_ebs_volumes
cleanup_eips
cleanup_snapshots
cleanup_security_groups

echo "🔧 Clean-up completed. All related resources have been cleaned up."
