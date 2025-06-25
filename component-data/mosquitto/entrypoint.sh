#!/bin/sh

set -e

# Load env variables
. /mosquitto/config/passwd.env

# Create password file setting permissions correctly
touch /mosquitto/config/passwords.txt
chmod 0700 /mosquitto/config/passwords.txt
chown mosquitto /mosquitto/config/passwords.txt
chgrp mosquitto /mosquitto/config/passwords.txt
mosquitto_passwd -b /mosquitto/config/passwords.txt "$ADMIN_USERNAME" "$MQTT_ADMIN_PASSWORD"
mosquitto_passwd -b /mosquitto/config/passwords.txt "$READONLY_USERNAME" "$MQTT_USER_PASSWORD"

# Create ACL file
cat <<EOF > /mosquitto/config/acl.txt
# Admin can do everything
user $ADMIN_USERNAME
topic readwrite #

# Read-only user
user $READONLY_USERNAME
topic read #
EOF

# Set ACL file permissions
chmod 0700 /mosquitto/config/acl.txt
chown mosquitto /mosquitto/config/acl.txt
chgrp mosquitto /mosquitto/config/acl.txt

# Run Mosquitto
exec mosquitto -c /mosquitto/config/mosquitto.conf