#!/bin/bash

echo "===================================="
echo "  Social Media App - Flutter"
echo "===================================="
echo ""

echo "Checking Flutter installation..."
if ! command -v flutter &> /dev/null; then
    echo "ERROR: Flutter is not installed or not in PATH"
    exit 1
fi

flutter --version

echo ""
echo "Installing dependencies..."
flutter pub get
if [ $? -ne 0 ]; then
    echo "ERROR: Failed to install dependencies"
    exit 1
fi

echo ""
echo "Starting the app..."
echo ""
flutter run
