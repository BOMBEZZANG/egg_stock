#!/bin/bash

echo "🚀 EGG Stock App - Phase 1 Setup Script"
echo "========================================"
echo ""

echo "Step 1: Installing dependencies..."
flutter pub get

if [ $? -ne 0 ]; then
    echo "❌ Failed to install dependencies"
    exit 1
fi

echo "✅ Dependencies installed successfully"
echo ""

echo "Step 2: Generating Freezed and JSON serialization code..."
flutter pub run build_runner build --delete-conflicting-outputs

if [ $? -ne 0 ]; then
    echo "❌ Failed to generate code"
    exit 1
fi

echo "✅ Code generation completed successfully"
echo ""

echo "Step 3: Verifying Flutter setup..."
flutter doctor

echo ""
echo "🎉 Setup Complete!"
echo ""
echo "To run the app, use:"
echo "  flutter run"
echo ""
