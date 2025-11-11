FROM quay.io/keycloak/keycloak:24.0.5

USER root

# Copy your realm export into the correct location
COPY realm-export.json /opt/keycloak/data/import/realm-export.json

# Switch to non-root keycloak user
USER 1000

# Use the new "start-dev" command and import the realm on startup
ENTRYPOINT ["/opt/keycloak/bin/kc.sh", "start-dev", "--import-realm"]

EXPOSE 8080
