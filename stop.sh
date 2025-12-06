#!/bin/bash

echo "Stopping SOA Services..."

if [ -f .soap_pid ]; then
    SOAP_PID=$(cat .soap_pid)
    echo "Stopping SOAP Service (PID: $SOAP_PID)..."
    kill $SOAP_PID 2>/dev/null
    rm .soap_pid
fi

if [ -f .rest_pid ]; then
    REST_PID=$(cat .rest_pid)
    echo "Stopping REST Service (PID: $REST_PID)..."
    kill $REST_PID 2>/dev/null
    rm .rest_pid
fi

echo "Done."
