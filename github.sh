#!/bin/bash
# Simple script to upload project to GitHub

set -e

# Check if repository name is provided
if [ -z "$1" ]; then
  echo "❌ Repository name is required. Usage: ./github.sh <repository-name>"
  exit 1
fi

REPO_NAME=$1

# Prompt for GitHub username and token
read -p "Enter your GitHub Username: " USER_NAME
read -sp "Enter your GitHub Personal Access Token (PAT): " GITHUB_TOKEN
echo

# Initialize Git repository (if not already initialized)
if [ ! -d ".git" ]; then
    echo "🔧 Initializing Git repository..."
    git init
else
    echo "🔧 Git repository already initialized."
fi

# Add files to the repository
echo "📦 Adding files to the repository..."
git add .

# Commit the changes
echo "📝 Committing changes..."
git commit -m "Initial commit with cloud-mini-cli project"

# Check if the repository already exists on GitHub
REPO_EXISTS=$(curl -s -o /dev/null -w "%{http_code}" -u "$USER_NAME:$GITHUB_TOKEN" "https://api.github.com/repos/$USER_NAME/$REPO_NAME")

if [ "$REPO_EXISTS" -eq 404 ]; then
    # Create repository on GitHub if it doesn't exist
    echo "📡 Repository does not exist. Creating repository on GitHub..."
    curl -u "$USER_NAME:$GITHUB_TOKEN" \
        https://api.github.com/user/repos \
        -d "{\"name\":\"$REPO_NAME\"}"
    echo "✅ Repository created successfully."
else
    echo "🔄 Repository already exists on GitHub."
fi

# Check if remote origin exists
REMOTE_EXISTS=$(git remote get-url origin 2>/dev/null)

if [ -z "$REMOTE_EXISTS" ]; then
    # Add GitHub remote if not already set
    echo "🔗 Adding GitHub remote..."
    git remote add origin "https://github.com/$USER_NAME/$REPO_NAME.git"
else
    echo "🔗 Remote origin already exists."
fi

# Push the code to GitHub
echo "🚀 Pushing to GitHub..."
git push -u origin master
