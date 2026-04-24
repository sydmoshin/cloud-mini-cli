#!/usr/bin/env bash
set -euo pipefail

# Check if repository name is provided as an argument
if [ -z "${1:-}" ]; then
  echo "❌ Repository name is required. Usage: ./github.sh <repository-name>"
  exit 1
fi

REPO_NAME="$1"
GITHUB_USER="sydmoshin"  # Replace with your GitHub username
GITHUB_EMAIL="syd.moshin@gmail.com"  # Replace with your GitHub email
GITHUB_REPO_URL="https://github.com/$GITHUB_USER/$REPO_NAME.git"

# Initialize Git repository
echo "🔧 Initializing Git repository..."
git init

# Configure Git user details
git config --global user.name "$GITHUB_USER"
git config --global user.email "$GITHUB_EMAIL"

# Add all files to Git
echo "📦 Adding files to the repository..."
git add .

# Commit changes
echo "📝 Committing changes..."
git commit -m "Initial commit with cloud-mini-cli project"

# Create GitHub repository using GitHub API
echo "📡 Creating repository on GitHub..."

# This will require a GitHub token, which you should create in GitHub settings for your account
# Make sure the token has repo permissions
GITHUB_TOKEN="YOUR_GITHUB_TOKEN"  # Replace with your GitHub token

curl -u "$GITHUB_USER:$GITHUB_TOKEN" \
  -X POST \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/user/repos \
  -d '{"name":"'"$REPO_NAME"'"}'

# Add remote GitHub repository
echo "🔗 Adding GitHub remote..."
git remote add origin "$GITHUB_REPO_URL"

# Push to GitHub
echo "🚀 Pushing to GitHub..."
git push -u origin master

echo "🎉 Repository '$REPO_NAME' has been created and pushed to GitHub!"

# Optional: Open the repository in a browser
open "https://github.com/$GITHUB_USER/$REPO_NAME"
