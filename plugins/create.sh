#!/usr/bin/env bash
set -euo pipefail

create_instance() {
    INSTANCE_NAME="$1"
    echo "🔧 Creating EC2 instance with name: $INSTANCE_NAME"
    
    # Ensure AWS credentials are set
    if [[ -z "$AWS_ACCESS_KEY_ID" || -z "$AWS_SECRET_ACCESS_KEY" ]]; then
        echo "❌ AWS credentials not set!"
        exit 1
    fi
    
    # Use the AWS CLI to create an EC2 instance
    INSTANCE_ID=$(aws ec2 run-instances \
        --image-id ami-0c02fb55956c7d316 \
        --instance-type t3.micro \
        --count 1 \
        --query 'Instances[0].InstanceId' \
        --output text)
    
    if [[ "$INSTANCE_ID" == "None" ]]; then
        echo "❌ Failed to create EC2 instance!"
        exit 1
    fi
    
    echo "✅ Instance created with ID: $INSTANCE_ID"
}

case "$1" in
    create)
        shift
        create_instance "$@"
        ;;
    *)
        echo "Usage: ./create.sh create <instance_name>"
        exit 1
        ;;
esac
