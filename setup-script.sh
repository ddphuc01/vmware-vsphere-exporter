#!/bin/bash

# Setup script for vCenter Monitoring Stack

echo "=== vCenter Monitoring Setup ==="

# Create directory structure
echo "[1/5] Creating directory structure..."
mkdir -p prometheus
mkdir -p alertmanager
mkdir -p grafana/provisioning/datasources
mkdir -p grafana/provisioning/dashboards

# Check if config files exist
echo "[2/5] Checking configuration files..."

if [ ! -f ".env" ]; then
    echo "ERROR: .env file not found!"
    echo "Please copy .env.example to .env and provide your vCenter credentials"
    exit 1
fi

if [ ! -f "prometheus/prometheus.yml" ]; then
    echo "ERROR: prometheus/prometheus.yml not found!"
    exit 1
fi

if [ ! -f "prometheus/alerts.yml" ]; then
    echo "ERROR: prometheus/alerts.yml not found!"
    exit 1
fi

if [ ! -f "alertmanager/alertmanager.yml" ]; then
    echo "ERROR: alertmanager/alertmanager.yml not found!"
    exit 1
fi

if [ ! -f "grafana/provisioning/datasources/datasource.yml" ]; then
    echo "ERROR: grafana/provisioning/datasources/datasource.yml not found!"
    exit 1
fi

if [ ! -f "grafana/provisioning/alerting/contact-points.yml" ]; then
    echo "ERROR: grafana/provisioning/alerting/contact-points.yml not found!"
    echo "Copy grafana/provisioning/alerting/contact-points.example.yml and fill in your alerting secrets"
    exit 1
fi

# Set permissions
echo "[3/5] Setting permissions..."
chmod 644 prometheus/*.yml
chmod 644 alertmanager/*.yml
chmod -R 755 grafana/

# Pull Docker images
echo "[4/5] Pulling Docker images..."
docker-compose pull

# Start services
echo "[5/5] Starting services..."
docker-compose up -d

# Wait for services to start
echo ""
echo "Waiting for services to start..."
sleep 10

# Check status
echo ""
echo "=== Service Status ==="
docker-compose ps

echo ""
echo "=== Access URLs ==="
echo "Grafana:      http://localhost:3000 (admin / check .env file)"
echo "Prometheus:   http://localhost:9090"
echo "Alertmanager: http://localhost:9093"
echo "VMware Exporter: http://localhost:9272/metrics"

echo ""
echo "=== Next Steps ==="
echo "1. Open Grafana at http://localhost:3000"
echo "2. Login with credentials from .env file"
echo "3. Import VMware dashboard (ID: 11243 or 8159)"
echo "4. Select Prometheus as data source"
echo ""
echo "Setup completed!"
