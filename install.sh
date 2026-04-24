#!/usr/bin/env bash
set -euo pipefail

# Constants
PROJECT_DIR=$(pwd)
PLUGIN_DIR="$PROJECT_DIR/plugins"
BIN_DIR="$PROJECT_DIR/bin"
CLI_NAME="cli"
AWS_PLUGIN="$PLUGIN_DIR/aws.sh"
OCI_PLUGIN="$PLUGIN_DIR/oci.sh"
PLUGIN_INSTALL_DIR="$PLUGIN_DIR"

# Step 1: Installing prerequisites
echo "📦 Installing dependencies..."

# Install AWS CLI if it's not installed
if ! command -v aws &>/dev/null; then
  echo "🔧 Installing AWS CLI..."
  curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
  unzip awscliv2.zip
  sudo ./aws/install
  rm -rf awscliv2.zip
  echo "✅ AWS CLI installed successfully!"
else
  echo "✅ AWS CLI already installed"
fi

# Install Terraform if it's not installed
if ! command -v terraform &>/dev/null; then
  echo "🔧 Installing Terraform..."
  sudo yum install -y unzip
  curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo tee /etc/apt/trusted.gpg.d/hashicorp.asc
  sudo apt update && sudo apt install terraform
  echo "✅ Terraform installed successfully!"
else
  echo "✅ Terraform already installed"
fi

# Install jq if it's not installed
if ! command -v jq &>/dev/null; then
  echo "🔧 Installing jq..."
  sudo yum install jq -y
  echo "✅ jq installed successfully!"
else
  echo "✅ jq already installed"
fi

# Step 2: Set up the CLI structure
echo "📂 Setting up Cloud CLI structure in $PROJECT_DIR..."
mkdir -p "$PLUGIN_DIR"
mkdir -p "$BIN_DIR"

# Step 3: Create AWS Plugin (aws.sh)
echo "🔧 Creating AWS Plugin (aws.sh)..."
cat > "$AWS_PLUGIN" <<'EOF'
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
EOF
chmod +x "$AWS_PLUGIN"

# Step 4: Create OCI Plugin (oci.sh)
echo "🔧 Creating OCI Plugin (oci.sh)..."
cat > "$OCI_PLUGIN" <<'EOF'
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
EOF
chmod +x "$OCI_PLUGIN"

# Step 5: Create main CLI handler (cli)
echo "🔧 Creating main CLI script..."
cat > "$BIN_DIR/$CLI_NAME" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

# Ensure plugin is provided
PLUGIN_NAME="$1"
PLUGIN_SCRIPT="plugins/$PLUGIN_NAME.sh"

# Check if plugin exists and source it
if [[ -f "$PLUGIN_SCRIPT" ]]; then
    source "$PLUGIN_SCRIPT" "${@:2}"
else
    echo "❌ Plugin '$PLUGIN_NAME' not found in plugins directory"
    exit 1
fi
EOF

chmod +x "$BIN_DIR/$CLI_NAME"

# Step 6: Final Messages
echo ""
echo "🎉 INSTALL COMPLETE! (AWS + OCI Plugin CLI)"
echo ""
echo "👉 USAGE:"
echo "   ./bin/cli create myapp       # Create instance"
echo "   ./bin/cli destroy i-xxxxxx   # Destroy instance"
echo "   ./bin/cli list              # List instances"
echo ""
echo "Enjoy your cloud plugin CLI!"

exit 0
