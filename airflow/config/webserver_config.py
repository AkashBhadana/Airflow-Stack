from flask_appbuilder.security.manager import AUTH_OAUTH

AUTH_TYPE = AUTH_OAUTH

OAUTH_PROVIDERS = [{
    'name': 'keycloak',
    'icon': 'fa-circle-o',
    'token_key': 'access_token',
    'remote_app': {
        'client_id': 'airflow-client',
        'client_secret': '<paste_client_secret_here>',
        'api_base_url': 'http://keycloak:8080/realms/airflow/',
        'access_token_url': 'http://keycloak:8080/realms/airflow/protocol/openid-connect/token',
        'authorize_url': 'http://localhost:8081/realms/airflow/protocol/openid-connect/auth',
        'request_token_url': None,
        'client_kwargs': {
            'scope': 'openid email profile roles'
        }
    }
}]

AUTH_USER_REGISTRATION = True
AUTH_USER_REGISTRATION_ROLE = "Viewer"

# Simplified role mapping
AUTH_ROLES_MAPPING = {
    "Admin": ["Admin"],
    "Op": ["Op"],
    "Viewer": ["Viewer"]
}

# Complete user mapping
OAUTH_USER_INFO_MAPPING = {
    "email": "email",
    "first_name": "given_name",
    "last_name": "family_name",
    "username": "preferred_username",
    "role_keys": "roles"
}