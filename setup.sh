#!/bin/bash

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Docker is not installed. Installing Docker..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    rm get-docker.sh
    echo "Docker installed successfully."
else
    echo "Docker is already installed."
fi

# Copy .env template
cp ./templates/.env .env

# Prompt user for env-vars
ENV_FILE=".env"
echo "Populating .env file..."

# Remove everything after the line containing "# CUSTOM"
sed -i '/# CUSTOM/,$d' "$ENV_FILE"

# Append new user-entered variables
echo "# CUSTOM" >> "$ENV_FILE"

read -p "Enter KC_HOSTNAME: " KC_HOSTNAME
echo "KC_HOSTNAME=\"$KC_HOSTNAME\"" >> "$ENV_FILE"

# Prompt user for secrets
SECRETS_FILE="./secrets/secrets.env"
echo "Populating secrets.env file..."
mkdir -p ./secrets
> "$SECRETS_FILE"

read -sp "Enter POSTGRES_PASSWORD: " POSTGRES_PASSWORD
echo
echo "KC_DB_PASSWORD=\"$POSTGRES_PASSWORD\"" >> "$SECRETS_FILE"
echo "POSTGRES_PASSWORD=\"$POSTGRES_PASSWORD\"" >> "$SECRETS_FILE"

read -sp "Enter KEYCLOAK_ADMIN_PASSWORD: " KEYCLOAK_ADMIN_PASSWORD
echo
echo "KEYCLOAK_ADMIN_PASSWORD=\"$KEYCLOAK_ADMIN_PASSWORD\"" >> "$SECRETS_FILE"
