-- PostgreSQL initialization script for Airflow

-- Create the Airflow metadata database schema
CREATE TABLE IF NOT EXISTS ab_user (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255),
    active BOOLEAN DEFAULT TRUE,
    created_on TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_on TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create a default user for Airflow
INSERT INTO ab_user (username, first_name, last_name, email, password)
VALUES ('admin', 'Admin', 'User', 'admin@example.com', 'hashed_password_here')
ON CONFLICT (username) DO NOTHING;

-- Create additional necessary tables for Airflow
CREATE TABLE IF NOT EXISTS ab_role (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS ab_view_menu (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255)
);

-- Add default roles
INSERT INTO ab_role (name, description)
VALUES ('Viewer', 'Can view dashboards and data'),
       ('Editor', 'Can edit dashboards and data'),
       ('Admin', 'Full access to the system')
ON CONFLICT (name) DO NOTHING;

-- Create a mapping between users and roles
CREATE TABLE IF NOT EXISTS ab_user_role (
    user_id INTEGER REFERENCES ab_user(id),
    role_id INTEGER REFERENCES ab_role(id),
    PRIMARY KEY (user_id, role_id)
);

-- Assign the default role to the admin user
INSERT INTO ab_user_role (user_id, role_id)
SELECT u.id, r.id
FROM ab_user u, ab_role r
WHERE u.username = 'admin' AND r.name = 'Admin'
ON CONFLICT (user_id, role_id) DO NOTHING;