#!/bin/bash

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Print functions
print_header() {
    echo -e "\n${BOLD}${CYAN}========================================${NC}"
    echo -e "${BOLD}${CYAN}$1${NC}"
    echo -e "${BOLD}${CYAN}========================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_result() {
    echo -e "${MAGENTA}→${NC} ${BOLD}$1${NC}"
}

# Check if Docker is installed
print_header "Docker Installation Check"
if ! command -v docker &> /dev/null; then
    print_warning "Docker is not installed. Installing Docker..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    rm get-docker.sh
    print_success "Docker installed successfully."
    echo ""
else
    print_success "Docker is already installed."
    echo ""
fi

# Ask for parameter values
print_header "Keycloak Configuration"
print_info "The accessible by all data space participants URL of Keycloak will be of the form:"
echo -e "  ${BOLD}https://<subdomain>.<domain>:<port>${NC}"
read -p "$(echo -e ${CYAN}Enter the subdomain:${NC} )" KC_SUBDOMAIN
read -p "$(echo -e ${CYAN}Enter the domain:${NC} )" KC_DOMAIN
read -p "$(echo -e ${CYAN}Enter the port:${NC} )" KC_PORT
print_result "Resulting url for Keycloak: https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}"
echo ""
print_result "Resulting iss claim's value: https://${KC_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}/realms/DAPS"
echo ""

# DS_GROUPNAME validation
print_header "Data Space Groupname"
print_info "Set a friendly groupname to prefix all connector IDs in your data-space."
print_warning "This should be unique across any data-space federation you need to create."
while true; do
    read -p "$(echo -e ${CYAN}Enter the groupname:${NC} )" DS_GROUPNAME
    if [[ "$DS_GROUPNAME" =~ ^[A-Za-z][A-Za-z0-9]*$ ]]; then
        print_success "Valid groupname: ${BOLD}$DS_GROUPNAME${NC}"
        break
    else
        print_error "Invalid groupname. It must start with a letter and contain only alphanumeric characters (A-Z, a-z, 0-9). Please try again."
    fi
done
echo ""

# Logging House Server configuration
print_header "Logging House Server Configuration"
print_info "The accessible by all data space participants API endpoint will be of the form:"
echo -e "  ${BOLD}https://<subdomain>.${KC_DOMAIN}:${KC_PORT}${NC}"
read -p "$(echo -e ${CYAN}Enter the subdomain:${NC} )" LHS_SUBDOMAIN
print_result "Resulting url for Logging House Server: https://${LHS_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}"
echo ""

# Vocabulary Hub configuration
print_header "Vocabulary Hub Configuration"
print_info "The accessible by all data space participants WebUI of the Vocabulary Hub (Semantic Treehouse) will be of the form:"
echo -e "  ${BOLD}https://<subdomain>.${KC_DOMAIN}:${KC_PORT}${NC}"
read -p "$(echo -e ${CYAN}Enter the subdomain:${NC} )" STH_SUBDOMAIN
print_result "Resulting url for Vocabulary Hub: https://${STH_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}"
echo ""

# Broker API configuration
print_header "Broker API Configuration"
print_info "The accessible by all data space participants Broker API will be of the form:"
echo -e "  ${BOLD}https://<subdomain>.${KC_DOMAIN}:${KC_PORT}${NC}"
read -p "$(echo -e ${CYAN}Enter the subdomain:${NC} )" BROKER_SUBDOMAIN
print_result "Resulting root-url for Broker API: https://${BROKER_SUBDOMAIN}.${KC_DOMAIN}:${KC_PORT}"
echo ""

# Create .env based on template and provided values
print_header "Creating Configuration Files"
cp ./templates/.env .env
ENV_FILE=".env"
ANSIBLE_VARS_YML="./secrets/ansible_vars_including_secrets.yml"
print_info "Populating .env file..."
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
print_header "Network Configuration"
read -p "$(echo -e ${CYAN}Enter the internal IP address where Keycloak and the Logging House Server are deployed, e.g., 10.10.10.10:${NC} )" INTERNAL_IP
echo "INTERNAL_IP=\"$INTERNAL_IP\"" >> "$ENV_FILE"
print_success "Internal IP set to: ${BOLD}$INTERNAL_IP${NC}"
echo ""

# Ask for the dataspace admin connector id
print_header "Data Space Admin Connector ID"
print_info "Enter the connector-id used by the data space admin or authority."
print_warning "This value will be prefixed by: ${BOLD}${DS_GROUPNAME}__${NC}"
while true; do
    read -p "$(echo -e ${CYAN}Enter the connector-id suffix:${NC} )" DATASPACE_ADMIN_PARTICIPANT_ID_SUFFIX
    if [[ "$DATASPACE_ADMIN_PARTICIPANT_ID_SUFFIX" =~ ^[A-Za-z][A-Za-z0-9]*$ ]]; then
        print_success "Valid connector-id suffix: ${BOLD}$DATASPACE_ADMIN_PARTICIPANT_ID_SUFFIX${NC}"
        break
    else
        print_error "Invalid connector-id. It must start with a letter and contain only alphanumeric characters (A-Z, a-z, 0-9). Please try again."
    fi
done
echo "DATASPACE_ADMIN_PARTICIPANT_ID=\"${DS_GROUPNAME}__${DATASPACE_ADMIN_PARTICIPANT_ID_SUFFIX}\"" >> "$ENV_FILE"
print_result "Resulting DATASPACE_ADMIN_PARTICIPANT_ID: ${BOLD}${DS_GROUPNAME}__${DATASPACE_ADMIN_PARTICIPANT_ID_SUFFIX}${NC}"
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
print_header "Generating Secrets"
SECRETS_FILE="./secrets/secrets.env"
print_info "Populating secrets.env file..."
echo ""
mkdir -p ./secrets
> "$SECRETS_FILE"

print_info "Generating OAuth2 Proxy cookie secret..."
OAUTH2_PROXY_COOKIE_SECRET=$(dd if=/dev/urandom bs=32 count=1 2>/dev/null | base64 | tr -d -- '\n' | tr -- '+/' '-_')
echo "OAUTH2_PROXY_COOKIE_SECRET=\"$OAUTH2_PROXY_COOKIE_SECRET\"" >> "$SECRETS_FILE"

print_info "Generating PostgreSQL password..."
POSTGRES_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
echo "KC_DB_PASSWORD=\"$POSTGRES_PASSWORD\"" >> "$SECRETS_FILE"
echo "POSTGRES_PASSWORD=\"$POSTGRES_PASSWORD\"" >> "$SECRETS_FILE"

print_info "Generating MariaDB password..."
MARIADB_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
echo "MARIADB_ROOT_PASSWORD=\"$MARIADB_PASSWORD\"" >> "$SECRETS_FILE"
echo "MARIADB_PASSWORD=\"$MARIADB_PASSWORD\"" >> "$SECRETS_FILE"
echo "AMPERSAND_DBPASS=\"$MARIADB_PASSWORD\"" >> "$SECRETS_FILE"
echo "FLYWAY_PASSWORD=\"$MARIADB_PASSWORD\"" >> "$SECRETS_FILE"

print_info "Generating OAuth2 Proxy client secret..."
OAUTH2_PROXY_CLIENT_SECRET=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
echo "OAUTH2_PROXY_CLIENT_SECRET=\"$OAUTH2_PROXY_CLIENT_SECRET\"" >> "$SECRETS_FILE"
echo "OAUTH2_PROXY_CLIENT_SECRET: \"$OAUTH2_PROXY_CLIENT_SECRET\"" >> "$ANSIBLE_VARS_YML"

print_info "Generating Broker passwords..."
BROKER_ADMIN_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
echo "BROKER_ADMIN_PASSWORD=\"$BROKER_ADMIN_PASSWORD\"" >> "$SECRETS_FILE"
echo "BROKER_ADMIN_PASSWORD: \"$BROKER_ADMIN_PASSWORD\"" >> "$ANSIBLE_VARS_YML"
BROKER_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
echo "BROKER_PASSWORD=\"$BROKER_PASSWORD\"" >> "$SECRETS_FILE"
echo "BROKER_PASSWORD: \"$BROKER_PASSWORD\"" >> "$ANSIBLE_VARS_YML"

echo ""
read -sp "$(echo -e ${YELLOW}${BOLD}Enter a secure password for the Keycloak admin account:${NC} )" KEYCLOAK_ADMIN_PASSWORD
echo ""
echo ""
echo "KEYCLOAK_ADMIN_PASSWORD=\"$KEYCLOAK_ADMIN_PASSWORD\"" >> "$SECRETS_FILE"
echo "KEYCLOAK_ADMIN_PASSWORD: \"$KEYCLOAK_ADMIN_PASSWORD\"" >> "$ANSIBLE_VARS_YML"

# Using secrets file, along with previous envs, create the oauth2-proxy config
source ${SECRETS_FILE}
envsubst < ./templates/oauth2-proxy.cfg > ./secrets/oauth2-proxy.cfg

# Message user
print_header "Setup Complete!"
print_success "Four files have been created:"
echo -e "  ${GREEN}1.${NC} ${BOLD}.env${NC}"
echo -e "  ${GREEN}2.${NC} ${BOLD}./secrets/secrets.env${NC}"
echo -e "  ${GREEN}3.${NC} ${BOLD}./secrets/ansible_vars_including_secrets.yml${NC}"
echo -e "  ${GREEN}4.${NC} ${BOLD}./secrets/nginx.conf${NC}"
echo ""
print_warning "Note: The ./secrets/nginx.conf is intended as a sample configuration file."
print_info "You need to add this to the proxy server set up on your internal network."
print_info "It is created for Nginx and assumes certificates are produced using letsencrypt."
print_warning "Due to the many moving parts, even when using the same stack, this config might not work as-is."
echo ""
print_success "Setup deployment completed successfully!"