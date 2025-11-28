#!/bin/bash

# Script to run Flutter web without --no-sandbox flag
# This script builds the web app and serves it using a local server

cd "$(dirname "$0")"

echo "Building Flutter web app..."
flutter build web --release

if [ $? -ne 0 ]; then
    echo "Build failed!"
    exit 1
fi

echo "Starting web server on port 3001..."
cd build/web

# Use Python's built-in HTTP server if available, otherwise use a simple Node.js server
if command -v python3 &> /dev/null; then
    echo "Serving on http://localhost:3001"
    python3 -m http.server 3001
elif command -v python &> /dev/null; then
    echo "Serving on http://localhost:3001"
    python -m SimpleHTTPServer 3001
else
    echo "Python not found. Please install Python or use 'flutter run -d chrome --web-port=3001'"
    exit 1
fi





