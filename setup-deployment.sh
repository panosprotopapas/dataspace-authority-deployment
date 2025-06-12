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

# Remove everything after the line containing "# CUSTOM"
sed -i '/# CUSTOM/,$d' "$ENV_FILE"
echo "# CUSTOM" >> "$ENV_FILE"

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
echo "Resulting url for Keycloak based on user input: https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}"
echo "KC_HOSTNAME=\"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}\"" >> "$ENV_FILE"
echo "KC_HOSTNAME: \"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}\"" >> "$ANSIBLE_VARS_YML"

# Append new user-entered variables
echo "The accessible by all data space participants API endpoint of the Logging House Server to create and query logs, will be of the form: \
https://<subdomain>.${KC_DOMAIN}:${KC_PORT}"
read -p "Enter the subdomain: " LHS_SUBDOMAIN
echo "LHS_SUBDOMAIN=\"$LHS_SUBDOMAIN\"" >> "$ENV_FILE"
echo "Resulting url for Logging House Server based on user input: https://${LHS_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}"
echo "LHS_HOSTNAME: \"https://${LHS_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}\"" >> "$ANSIBLE_VARS_YML"
echo "EDC_OAUTH_PROVIDER_AUDIENCE=\"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}/realms/DAPS\"" >> "$ENV_FILE"
echo "EDC_OAUTH_PROVIDER_JWKS_URL=\"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}/realms/DAPS/protocol/openid-connect/certs\"" >> "$ENV_FILE"

# Ask for internal IP
read -p "Enter the internal IP address where Keycloak and the Logging House Server are deployed, e.g., 10.10.10.10: " INTERNAL_IP
echo "INTERNAL_IP=\"$INTERNAL_IP\"" >> "$ENV_FILE"

# Ask for the dataspace admin connector id
read -p "Enter the participant-id (connector-id) used by the data space admin or authority: " DATASPACE_ADMIN_PARTICIPANT_ID
echo "DATASPACE_ADMIN_PARTICIPANT_ID=\"$DATASPACE_ADMIN_PARTICIPANT_ID\"" >> "$ENV_FILE"

# Load environment variables from .env into the current shell and create the (sample) nginx.conf files
set -a
source ${ENV_FILE}
set +a
envsubst '${KC_PORT} ${KC_DOMAIN} ${LHS_SUBDOMAIN} ${KC_SUBDOMAIN} ${INTERNAL_IP} ${INDEX}' < ./templates/nginx.conf > ./secrets/nginx.conf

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
echo "Four files have been created. A .env file, a ./secrets/secrets.env file, a ./secrets/ansible_vars_including_secrets.yml, \
and a ./secrets/nginx.conf file. Note that the ./secrets/nginx.conf is intended as a sample of the configuration file \
you need to add to the proxy server set up on your internal network. It is created for Nginx and assuming \
certificates are produced using letsencrypt. However, due to the many moving parts, even when using the same \
stack, this config might not work as-is."
echo "You can now run the 'docker compose up -d' command. Following this run the setup-daps-and-new-connectors once for each connector \
of the data space, including the admin one: ${DATASPACE_ADMIN_PARTICIPANT_ID}"
echo "To access the admin UI of Keycloak use credentials: user-id=admin and the password you previously chose."
