#!/bin/bash

# Initialize Airflow database
airflow db init

# Create default user for Airflow
airflow users create \
    --username admin \
    --firstname Admin \
    --lastname User \
    --role Admin \
    --email admin@example.com \
    --password admin_password

# Optional: Uncomment the following line to create users automatically on first OAuth login
# airflow users create --username <username> --firstname <firstname> --lastname <lastname> --role Viewer --email <email> --password <password>

echo "Airflow initialization complete."