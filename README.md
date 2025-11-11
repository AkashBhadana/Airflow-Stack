# Airflow Stack

This project sets up an Airflow stack with Keycloak for authentication and PostgreSQL as the backend database. The stack is containerized using Docker and orchestrated with Docker Compose.

## Project Structure

```
Airflow-Stack
├── docker-compose.yml       # Defines the services for the Airflow stack
├── .env                     # Environment variables for the stack
├── README.md                # Project documentation
├── airflow                  # Airflow related files
│   ├── Dockerfile           # Dockerfile for building the Airflow image
│   ├── dags                 # Directory for Airflow DAGs
│   │   └── example_dag.py   # Example DAG file
│   ├── logs                 # Directory for Airflow logs
│   └── plugins              # Directory for Airflow plugins
│       └── __init__.py      # Initializes the plugins directory
├── keycloak                 # Keycloak related files
│   ├── Dockerfile           # Dockerfile for building the Keycloak image
│   └── realm-export.json    # Keycloak realm configuration
├── postgres                 # PostgreSQL related files
│   └── init.sql            # SQL commands to initialize the database
├── configs                  # Configuration files
│   ├── airflow.cfg         # Airflow configuration file
│   └── webserver_config.py  # Configuration for the Airflow web server
└── scripts                  # Scripts for initialization and setup
    ├── init_airflow.sh      # Script to initialize Airflow
    └── create_keycloak_client.sh # Script to create Keycloak client
```

## Setup Instructions

1. **Clone the Repository**: Clone this repository to your local machine.
   
2. **Environment Variables**: Update the `.env` file with your database connection strings and any necessary secrets.

3. **Build and Run the Stack**:
   ```bash
   docker-compose up --build
   ```

4. **Access Airflow**: Once the stack is running, you can access the Airflow UI at `http://localhost:8080`.

5. **Keycloak Configuration**: Keycloak will be available at `http://localhost:8081`. You can configure clients and users as needed.

## Usage

- **Airflow**: Use the Airflow UI to create and manage your workflows.
- **Keycloak**: Manage authentication and user roles through the Keycloak interface.

## Notes

- The first user will be auto-created in Airflow upon the first OAuth login.
- Ensure that you have Docker and Docker Compose installed on your machine before running the stack.