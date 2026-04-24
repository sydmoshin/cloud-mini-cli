#!/usr/bin/env bash
set -euo pipefail

# AWS CLI command to list EC2 instances
list_instances() {
  echo "Listing instances in AWS..."

  aws ec2 describe-instances \
    --query "Reservations[*].Instances[*].{ID:InstanceId,Name:Tags[0].Value,State:State.Name}" \
    --output table
}

# Main execution
list_instances
