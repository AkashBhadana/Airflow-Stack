#!/bin/bash

# Variables
KEYCLOAK_URL="http://localhost:8081"
REALM="your_realm_name"
CLIENT_NAME="airflow-client"
CLIENT_SECRET="your_client_secret"

# Create Keycloak client
curl -X POST "${KEYCLOAK_URL}/auth/admin/realms/${REALM}/clients" \
-H "Content-Type: application/json" \
-H "Authorization: Bearer $(curl -s -X POST "${KEYCLOAK_URL}/auth/realms/master/protocol/openid-connect/token" \
    -H "Content-Type: application/x-www-form-urlencoded" \
    -d "client_id=admin-cli" \
    -d "username=admin" \
    -d "password=admin_password" \
    -d "grant_type=password" | jq -r .access_token)" \
-d '{
  "clientId": "'"${CLIENT_NAME}"'",
  "enabled": true,
  "publicClient": false,
  "secret": "'"${CLIENT_SECRET}"'",
  "redirectUris": ["http://localhost:8080/oauth2/callback"],
  "webOrigins": ["*"]
}' 

echo "Keycloak client '${CLIENT_NAME}' created successfully."