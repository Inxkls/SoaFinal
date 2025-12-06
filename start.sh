#!/bin/bash

# Configuration
DB_USER="root"
DB_PASS="220903"
SOAP_PORT=8000
REST_PORT=9090

echo "========================================"
echo "   STARTING SOA PROJECT (macOS)"
echo "========================================"

# 1. Python Environment & Dependencies
echo ""
echo "[1/5] Setting up Python environment..."
if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
fi
source venv/bin/activate
echo "Installing dependencies..."
pip install -r inscripciones_soap/requirements.txt > /dev/null

# 2. Database Initialization
echo ""
echo "[2/5] Initializing Databases..."

# Wait for MySQL to be ready (simple check)
if ! mysqladmin ping -u"$DB_USER" -p"$DB_PASS" --silent; then
    echo "Error: MySQL is not running or credentials are wrong."
    exit 1
fi

# Init SOAP DB (inscripciones_db) using Python script
echo "Initializing SOAP DB..."
python3 inscripciones_soap/database.py

# Init REST DB (db_calificaciones) using SQL script
echo "Initializing REST DB..."
mysql -u"$DB_USER" -p"$DB_PASS" < init.sql

# 3. Build Java REST API
echo ""
echo "[3/5] Building Java REST API..."
if [ ! -f "target/calificaciones-0.0.1-SNAPSHOT.jar" ]; then
    echo "JAR not found. Building with Maven..."
    ./mvnw clean package -DskipTests > /dev/null
else
    echo "JAR found. Skipping build (run './mvnw clean package' to force rebuild)."
fi

# 4. Start Services
echo ""
echo "[4/5] Starting Services..."

# Start SOAP Service
echo "Starting SOAP Service on port $SOAP_PORT..."
python3 inscripciones_soap/server_simple.py > soap_output.log 2> soap_error.log &
SOAP_PID=$!
echo "SOAP PID: $SOAP_PID"

# Start REST Service
echo "Starting REST Service on port $REST_PORT..."
java -jar target/calificaciones-0.0.1-SNAPSHOT.jar > rest_output.log 2> rest_error.log &
REST_PID=$!
echo "REST PID: $REST_PID"

# Save PIDs for stop script
echo "$SOAP_PID" > .soap_pid
echo "$REST_PID" > .rest_pid

# Wait a bit for services to start
echo "Waiting for services to initialize..."
sleep 10

# 5. Open Frontend
echo ""
echo "[5/5] Opening Frontend..."
open index.html

echo ""
echo "========================================"
echo "   PROJECT RUNNING"
echo "========================================"
echo "SOAP API: http://localhost:$SOAP_PORT"
echo "REST API: http://localhost:$REST_PORT"
echo "Frontend: Opened in browser"
echo ""
echo "Run './stop.sh' to stop the services."
