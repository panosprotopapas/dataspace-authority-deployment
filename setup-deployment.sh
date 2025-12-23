#!/bin/bash

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Docker is not installed. Installing Docker..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    rm get-docker.sh
    echo "Docker installed successfully."
    echo ""
else
    echo "Docker is already installed."
    echo ""
fi

# Ask for parameter values
echo "The accessible by all data space participants URL of Keycloak will be of the form: \
https://<subdomain>.<domain>:<port>"
read -p "Enter the subdomain: " KC_SUBDOMAIN
read -p "Enter the domain: " KC_DOMAIN
read -p "Enter the port: " KC_PORT
echo "Resulting url for Keycloak based on user input: https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}"
echo ""
echo "Resulting iss claim's value in all tokens issued by Keycloak for the data space's connectors will be: https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}/realms/DAPS"
echo ""

echo "Set a friendly groupname to prefix all connector IDs in your data-space. This should be unique across any data-space federation you need to create:"
read -p "Enter the groupname: " DS_GROUPNAME
echo ""

echo "The accessible by all data space participants API endpoint of the Logging House Server to create and query logs, will be of the form: \
https://<subdomain>.${KC_DOMAIN}:${KC_PORT}"
read -p "Enter the subdomain: " LHS_SUBDOMAIN
echo "Resulting url for Logging House Server based on user input: https://${LHS_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}"
echo ""

echo "The accessible by all data space participants WebUI of the Vocabulary Hub (Semantic Treehouse) will be of the form: \
https://<subdomain>.${KC_DOMAIN}:${KC_PORT}"
read -p "Enter the subdomain: " STH_SUBDOMAIN
echo "Resulting url for Logging House Server based on user input: https://${STH_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}"
echo ""

echo "The accessible by all data space participants Broker API will be of the form: \
https://<subdomain>.${KC_DOMAIN}:${KC_PORT}"
read -p "Enter the subdomain: " BROKER_SUBDOMAIN
echo "Resulting root-url for Broker API based on user input: https://${BROKER_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}"
echo ""

# Create .env based on template and provided values
cp ./templates/.env .env
ENV_FILE=".env"
ANSIBLE_VARS_YML="./secrets/ansible_vars_including_secrets.yml"
echo "Populating .env file..."
echo ""

# Remove everything after the line containing "# CUSTOM"
sed -i '/# CUSTOM/,$d' "$ENV_FILE"
echo "# CUSTOM" >> "$ENV_FILE"

# Clear the contents of ANSIBLE_VARS_YML
> "$ANSIBLE_VARS_YML"

# Append new user-entered variables
echo "KC_SUBDOMAIN=\"$KC_SUBDOMAIN\"" >> "$ENV_FILE"
echo "KC_SUBDOMAIN: \"$KC_SUBDOMAIN\"" >> "$ANSIBLE_VARS_YML"
echo "KC_DOMAIN=\"$KC_DOMAIN\"" >> "$ENV_FILE"
echo "KC_DOMAIN: \"$KC_DOMAIN\"" >> "$ANSIBLE_VARS_YML"
echo "KC_PORT=\"$KC_PORT\"" >> "$ENV_FILE"
echo "KC_PORT: \"$KC_PORT\"" >> "$ANSIBLE_VARS_YML"
echo "KC_HOSTNAME=\"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}\"" >> "$ENV_FILE"
echo "KC_HOSTNAME: \"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}\"" >> "$ANSIBLE_VARS_YML"
echo "OAUTH2_PROXY_OIDC_ISSUER_URL=\"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}/realms/VocabularyHub\"" >> "$ENV_FILE"
echo "LHS_SUBDOMAIN=\"$LHS_SUBDOMAIN\"" >> "$ENV_FILE"
echo "LHS_SUBDOMAIN: \"$LHS_SUBDOMAIN\"" >> "$ANSIBLE_VARS_YML"
echo "LHS_HOSTNAME: \"https://${LHS_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}\"" >> "$ANSIBLE_VARS_YML"
echo "BROKER_SUBDOMAIN=\"$BROKER_SUBDOMAIN\"" >> "$ENV_FILE"
echo "BROKER_SUBDOMAIN: \"$BROKER_SUBDOMAIN\"" >> "$ANSIBLE_VARS_YML"
echo "BROKER_API_ROOT: \"https://${BROKER_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}\"" >> "$ANSIBLE_VARS_YML"
echo "OAUTH2_PROXY_REDIRECT_URL=\"https://${STH_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}\"" >> "$ENV_FILE"
echo "EDC_OAUTH_PROVIDER_AUDIENCE=\"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}/realms/DAPS\"" >> "$ENV_FILE"
echo "EDC_OAUTH_PROVIDER_JWKS_URL=\"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}/realms/DAPS/protocol/openid-connect/certs\"" >> "$ENV_FILE"
echo "STH_SUBDOMAIN=\"$STH_SUBDOMAIN\"" >> "$ENV_FILE"
echo "STH_SUBDOMAIN: \"$STH_SUBDOMAIN\"" >> "$ANSIBLE_VARS_YML"
echo "AMPERSAND_SERVER_URL=\"https://${STH_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}\"" >> "$ENV_FILE"
echo "DS_ISS: \"https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}/realms/DAPS\"" >> "$ANSIBLE_VARS_YML"
echo "DS_GROUPNAME: \"$DS_GROUPNAME\"" >> "$ANSIBLE_VARS_YML"


# Ask for internal IP
read -p "Enter the internal IP address where Keycloak and the Logging House Server are deployed, e.g., 10.10.10.10: " INTERNAL_IP
echo "INTERNAL_IP=\"$INTERNAL_IP\"" >> "$ENV_FILE"
echo ""

# Ask for the dataspace admin connector id
read -p "Enter the connector-id used by the data space admin or authority, this value will be prefixed by the DS_GROUPNAME: " DATASPACE_ADMIN_PARTICIPANT_ID_SUFFIX
echo "DATASPACE_ADMIN_PARTICIPANT_ID=\"$DS_GROUPNAME:$DATASPACE_ADMIN_PARTICIPANT_ID_SUFFIX\"" >> "$ENV_FILE"
echo "Resulting DATASPACE_ADMIN_PARTICIPANT_ID: "$DS_GROUPNAME:$DATASPACE_ADMIN_PARTICIPANT_ID_SUFFIX"
echo ""

# Add the broker user/admin usernames
BROKER_ADMIN_USERNAME="admin"
echo "BROKER_ADMIN_USERNAME=\"$BROKER_ADMIN_USERNAME\"" >> "$ENV_FILE"
echo "BROKER_ADMIN_USERNAME: \"$BROKER_ADMIN_USERNAME\"" >> "$ANSIBLE_VARS_YML"
BROKER_USERNAME="ufds"
echo "BROKER_USERNAME=\"$BROKER_USERNAME\"" >> "$ENV_FILE"
echo "BROKER_USERNAME: \"$BROKER_USERNAME\"" >> "$ANSIBLE_VARS_YML"

# Load environment variables from .env into the current shell and create the (sample) nginx.conf files
set -a
source ${ENV_FILE}
set +a
envsubst '${BROKER_SUBDOMAIN} ${STH_SUBDOMAIN} ${KC_PORT} ${KC_DOMAIN} ${LHS_SUBDOMAIN} ${KC_SUBDOMAIN} ${INTERNAL_IP}' < ./templates/nginx.conf > ./secrets/nginx.conf

# Create secrets
SECRETS_FILE="./secrets/secrets.env"
echo "Populating secrets.env file..."
echo ""
mkdir -p ./secrets
> "$SECRETS_FILE"

OAUTH2_PROXY_COOKIE_SECRET=$(dd if=/dev/urandom bs=32 count=1 2>/dev/null | base64 | tr -d -- '\n' | tr -- '+/' '-_')
echo "OAUTH2_PROXY_COOKIE_SECRET=\"$OAUTH2_PROXY_COOKIE_SECRET\"" >> "$SECRETS_FILE"

POSTGRES_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
echo "KC_DB_PASSWORD=\"$POSTGRES_PASSWORD\"" >> "$SECRETS_FILE"
echo "POSTGRES_PASSWORD=\"$POSTGRES_PASSWORD\"" >> "$SECRETS_FILE"

MARIADB_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
echo "MARIADB_ROOT_PASSWORD=\"$MARIADB_PASSWORD\"" >> "$SECRETS_FILE"
echo "MARIADB_PASSWORD=\"$MARIADB_PASSWORD\"" >> "$SECRETS_FILE"
echo "AMPERSAND_DBPASS=\"$MARIADB_PASSWORD\"" >> "$SECRETS_FILE"
echo "FLYWAY_PASSWORD=\"$MARIADB_PASSWORD\"" >> "$SECRETS_FILE"

OAUTH2_PROXY_CLIENT_SECRET=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
echo "OAUTH2_PROXY_CLIENT_SECRET=\"$OAUTH2_PROXY_CLIENT_SECRET\"" >> "$SECRETS_FILE"
echo "OAUTH2_PROXY_CLIENT_SECRET: \"$OAUTH2_PROXY_CLIENT_SECRET\"" >> "$ANSIBLE_VARS_YML"

BROKER_ADMIN_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
echo "BROKER_ADMIN_PASSWORD=\"$BROKER_ADMIN_PASSWORD\"" >> "$SECRETS_FILE"
echo "BROKER_ADMIN_PASSWORD: \"$BROKER_ADMIN_PASSWORD\"" >> "$ANSIBLE_VARS_YML"
BROKER_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
echo "BROKER_PASSWORD=\"$BROKER_PASSWORD\"" >> "$SECRETS_FILE"
echo "BROKER_PASSWORD: \"$BROKER_PASSWORD\"" >> "$ANSIBLE_VARS_YML"

read -sp "Enter a secure password for the Keycloak admin account: " KEYCLOAK_ADMIN_PASSWORD
echo ""
echo ""
echo "KEYCLOAK_ADMIN_PASSWORD=\"$KEYCLOAK_ADMIN_PASSWORD\"" >> "$SECRETS_FILE"
echo "KEYCLOAK_ADMIN_PASSWORD: \"$KEYCLOAK_ADMIN_PASSWORD\"" >> "$ANSIBLE_VARS_YML"

# Using secrets file, along with previous envs, create the oauth2-proxy config
source ${SECRETS_FILE}
envsubst < ./templates/oauth2-proxy.cfg > ./secrets/oauth2-proxy.cfg

# Message user
echo "Four files have been created. An .env file, a ./secrets/secrets.env file, a ./secrets/ansible_vars_including_secrets.yml, \
and a ./secrets/nginx.conf file. Note that the ./secrets/nginx.conf is intended as a sample of the configuration file \
you need to add to the proxy server set up on your internal network. It is created for Nginx and assuming \
certificates are produced using letsencrypt. However, due to the many moving parts, even when using the same \
stack, this config might not work as-is."
