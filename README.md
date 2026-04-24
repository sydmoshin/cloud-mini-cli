# cloud-mini-cli
# Lightweight Multi-Cloud CLI for AWS & OCI to manage EC2 instances and more

![Terraform](https://img.shields.io/badge/Terraform-IaC-blue)
![AWS](https://img.shields.io/badge/Cloud-AWS-orange)
![OCI](https://img.shields.io/badge/Cloud-OCI-red)
![Bash](https://img.shields.io/badge/Shell-Bash-green)

---

## 📌 Overview

**Cloud Mini CLI** is a lightweight command-line tool designed to automate the management of cloud resources across **AWS** and **OCI**. It leverages **Terraform** for infrastructure provisioning and provides a unified CLI for:

- Creating, listing, and destroying cloud instances
- Secure SSH access using **AWS SSM** and **OCI CLI**
- Managing AWS resources with minimal configurations

It’s built for developers, DevOps, and cloud enthusiasts who want to manage AWS and OCI infrastructure with ease!

---

## ✨ Features

- 🚀 **One-command instance creation** for AWS & OCI
- 🌐 **Secure SSH access** using AWS SSM and OCI CLI
- 📋 **List cloud instances** across AWS and OCI
- 🔗 **Modular CLI** architecture for extensibility
- 🆓 **Fully optimized for Free-tier** usage
- 🔐 **No SSH keys required** for AWS (SSM-based)
- 🧩 **Easy-to-use CLI for both AWS and OCI**

---

## 🏗️ Architecture

```text
User CLI (cloud-mini-cli)
        ↓
Bash Modules (lib/)
        ↓
Terraform (Infrastructure as Code)
        ↓
Cloud API (AWS + OCI)
⚙️ Tech Stack
Bash (CLI framework)
Terraform (Infrastructure as Code)
AWS CLI (for AWS management)
OCI CLI (for OCI management)
AWS SSM (for AWS SSH management)
AWS EC2 & OCI Compute (for cloud instance management)
📂 Project Structure
cloud-mini-cli/
│
├── bin/
│   ├── cli               # Main CLI entrypoint
├── install.sh            # Installer script
│
├── lib/
│   ├── aws.sh            # AWS-specific logic
│   ├── oci.sh            # OCI-specific logic
│   ├── terraform.sh      # Terraform automation
│   ├── ssm.sh            # SSM management for AWS
│
├── plugins/              # Directory for dynamic CLI plugins
│   ├── aws.sh            # AWS plugin for EC2 management
│   ├── oci.sh            # OCI plugin for instance management
│
└── tf/                   # Terraform runtime (ignored in git)
🚀 Installation

To get started, simply clone the repository and run the installation script:

git clone https://github.com/YOUR_USERNAME/cloud-mini-cli.git
cd cloud-mini-cli
bash install.sh
🧑‍💻 Usage

Once installed, use the CLI to manage your cloud infrastructure:

# Create an instance in AWS or OCI
./bin/cli create myapp

# List instances in AWS or OCI
./bin/cli list

# SSH into an AWS instance (SSM) or OCI instance
./bin/cli ssh myapp

# Destroy (terminate) a cloud instance
./bin/cli destroy myapp
📸 Example Output
🚀 Deploying myapp...
✅ INSTANCE CREATED

🌐 Public IP: 129.xxx.xxx.xxx

🔗 SSH:
ssh ubuntu@129.xxx.xxx.xxx -i ~/.ssh/id_rsa
🧠 Key Learnings
Cloud infrastructure automation with AWS and OCI
Terraform provisioning lifecycle
AWS SSM for SSH-less access
Building a modular CLI with dynamic plugins
Handling cloud platform-specific quirks and compatibility
Debugging and troubleshooting cloud environments
⚠️ Challenges Solved
❌ AWS instance creation without SSH key dependency (via SSM)
❌ Handling image/shape compatibility for cloud platforms
❌ Automating cloud instance lifecycle management (create, list, destroy)
❌ Working with OCI and AWS APIs in a unified interface
❌ Managing stateful infrastructure with Terraform and cloud APIs
🔮 Future Improvements
🏆 Support for more cloud platforms (Azure, GCP, etc.)
💡 Multi-instance and batch processing support
💥 Integration with cloud monitoring and logging services
🛠️ Support for cloud storage, databases, and other resources
🔄 CI/CD integration with GitHub Actions or Jenkins
👨‍💻 Author

Syd Moshin
Cloud / DevOps Enthusiast

⭐ Support

If you found this project useful, consider giving it a star ⭐ on GitHub!

Feel free to raise issues, contribute, or share feedback. Contributions are welcome!
