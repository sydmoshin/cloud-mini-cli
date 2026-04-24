#!/usr/bin/env bash
set -euo pipefail

ssm_access() {
    INSTANCE_NAME="$1"
    echo "🔧 Trying to connect to EC2 instance $INSTANCE_NAME using AWS SSM."

    # Ensure AWS credentials are set
    if [[ -z "$AWS_ACCESS_KEY_ID" || -z "$AWS_SECRET_ACCESS_KEY" ]]; then
        echo "❌ AWS credentials not set!"
        exit 1
    fi

    # Get instance ID using instance name
    INSTANCE_ID=$(aws ec2 describe-instances \
        --filters "Name=tag:Name,Values=$INSTANCE_NAME" \
        --query "Reservations[0].Instances[0].InstanceId" \
        --output text)

    if [[ "$INSTANCE_ID" == "None" ]]; then
        echo "❌ Instance with name $INSTANCE_NAME not found!"
        exit 1
    fi

    # Use AWS SSM to start a session
    aws ssm start-session --target "$INSTANCE_ID"
}

case "$1" in
    ssm)
        shift
        ssm_access "$@"
        ;;
    *)
        echo "Usage: ./ssm.sh ssm <instance_name>"
        exit 1
        ;;
esac
