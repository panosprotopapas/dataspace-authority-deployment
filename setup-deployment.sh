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
ANSIBLE_VARS_YML="./secrets/ansible_vars_including_secrets.yml"
echo "Populating .env file..."

# Remove everything after the line containing "# CUSTOM" in ENV_FILE
sed -i '/# CUSTOM/,$d' "$ENV_FILE"

# Clear the contents of ANSIBLE_VARS_YML
> "$ANSIBLE_VARS_YML"

# Append new user-entered variables
echo "The accessible by all data space participants URL of Keycloak will be of the form: \
https://<subdomain>.<domain>:<port>"
read -p "Enter the subdomain: " KC_SUBDOMAIN
echo "KC_SUBDOMAIN=\"$KC_SUBDOMAIN\"" >> "$ENV_FILE"
echo "KC_SUBDOMAIN: \"$KC_SUBDOMAIN\"" >> "$ANSIBLE_VARS_YML"
read -p "Enter the domain: " KC_DOMAIN
echo "KC_DOMAIN=\"$KC_DOMAIN\"" >> "$ENV_FILE"
echo "KC_DOMAIN: \"$KC_DOMAIN\"" >> "$ANSIBLE_VARS_YML"
read -p "Enter the port: " KC_PORT
echo "KC_PORT=\"$KC_PORT\"" >> "$ENV_FILE"
echo "KC_PORT: \"$KC_PORT\"" >> "$ANSIBLE_VARS_YML"

# Append resulting Keycloak domain
echo "Resulting url for Keycloak based on user input: https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}"
echo "KC_HOSTNAME=\"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}\"" >> "$ENV_FILE"
echo "KC_HOSTNAME: \"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}\"" >> "$ANSIBLE_VARS_YML"

# Ask for internal KC IP
read -p "Enter the internal IP address of Keycloak, e.g., 10.10.10.10: " KC_INTERNAL_IP
echo "KC_INTERNAL_IP=\"$KC_INTERNAL_IP\"" >> "$ENV_FILE"

# Load environment variables from .env into the current shell and create the (sample) nginx.conf files
set -a
source ${ENV_FILE}
set +a
envsubst '${KC_PORT} ${KC_DOMAIN} ${KC_SUBDOMAIN} ${KC_INTERNAL_IP} ${INDEX}' < ./templates/nginx.conf > ./secrets/nginx.conf

# Prompt user for secrets
SECRETS_FILE="./secrets/secrets.env"
echo "Populating secrets.env file..."
mkdir -p ./secrets
> "$SECRETS_FILE"

POSTGRES_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
echo "KC_DB_PASSWORD=\"$POSTGRES_PASSWORD\"" >> "$SECRETS_FILE"
echo "POSTGRES_PASSWORD=\"$POSTGRES_PASSWORD\"" >> "$SECRETS_FILE"

read -sp "Enter a secure password for the Keycloak admin account: " KEYCLOAK_ADMIN_PASSWORD
echo
echo "KEYCLOAK_ADMIN_PASSWORD=\"$KEYCLOAK_ADMIN_PASSWORD\"" >> "$SECRETS_FILE"
echo "KEYCLOAK_ADMIN_PASSWORD: \"$KEYCLOAK_ADMIN_PASSWORD\"" >> "$ANSIBLE_VARS_YML"

# Message user
echo "Three files have been created. A .env file, a ./secrets/secrets.env file, and a ./secrets/nginx.conf \
file have been created. Note that the ./secrets/nginx.conf is intended as a sample of the configuration file \
you need to add to the proxy server set up on your internal network. It is created for Nginx and assuming \
certificates are produced using letsencrypt. However, due to the many moving parts, even when using the same \
stack, this config might not work as-is."
echo "
You can now run the 'docker compose up -d' command. \
Following this run the setup-identity-management ansible-playbook. \
Finally and depending on your needs run the setup-ui-oauth ansible-playbook."