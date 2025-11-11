FROM apache/airflow:2.7.3

USER root

# Install system dependencies and create directories
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /opt/airflow/{logs,dags,plugins,config} \
    && chown -R airflow:root /opt/airflow

# Copy requirements first to leverage Docker cache
COPY --chown=airflow:root requirements.txt /opt/airflow/requirements.txt

# Switch to airflow user
USER airflow

# Install Python packages
RUN pip install --no-cache-dir -r /opt/airflow/requirements.txt

EXPOSE 8080