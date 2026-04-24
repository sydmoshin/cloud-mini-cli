#!/usr/bin/env bash
set -euo pipefail

ssh_access() {
    INSTANCE_NAME="$1"
    echo "🔧 Trying to connect to EC2 instance $INSTANCE_NAME using SSH."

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

    # Get public IP for SSH
    PUBLIC_IP=$(aws ec2 describe-instances \
        --instance-ids "$INSTANCE_ID" \
        --query "Reservations[0].Instances[0].PublicIpAddress" \
        --output text)

    if [[ "$PUBLIC_IP" == "None" ]]; then
        echo "❌ Instance does not have a public IP address!"
        exit 1
    fi

    # SSH into the instance
    ssh -i ~/.ssh/id_rsa "ec2-user@$PUBLIC_IP"
}

case "$1" in
    ssh)
        shift
        ssh_access "$@"
        ;;
    *)
        echo "Usage: ./ssh.sh ssh <instance_name>"
        exit 1
        ;;
esac
