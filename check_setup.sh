#!/bin/bash

echo "🔍 CameraMonitor Setup Validator"
echo "================================"
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

errors=0
warnings=0

# Check Flutter
echo "📱 Checking Flutter..."
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}✗ Flutter not found${NC}"
    ((errors++))
else
    flutter_version=$(flutter --version | head -1)
    echo -e "${GREEN}✓ Flutter installed${NC}: $flutter_version"
fi

# Check Dart
echo "🎯 Checking Dart..."
if ! command -v dart &> /dev/null; then
    echo -e "${RED}✗ Dart not found${NC}"
    ((errors++))
else
    dart_version=$(dart --version 2>&1)
    echo -e "${GREEN}✓ Dart installed${NC}: $dart_version"
fi

# Check Git
echo "📦 Checking Git..."
if ! command -v git &> /dev/null; then
    echo -e "${RED}✗ Git not found${NC}"
    ((errors++))
else
    git_version=$(git --version)
    echo -e "${GREEN}✓ Git installed${NC}: $git_version"
fi

# Check pubspec.yaml exists
echo "📄 Checking pubspec.yaml..."
if [ -f "pubspec.yaml" ]; then
    echo -e "${GREEN}✓ pubspec.yaml found${NC}"
else
    echo -e "${RED}✗ pubspec.yaml not found${NC}"
    ((errors++))
fi

# Check lib directory
echo "📂 Checking lib directory..."
if [ -d "lib" ]; then
    echo -e "${GREEN}✓ lib directory found${NC}"
    
    # Check for main directories
    if [ -f "lib/main.dart" ]; then
        echo -e "${GREEN}  ✓ main.dart exists${NC}"
    else
        echo -e "${YELLOW}  ⚠ main.dart not found${NC}"
        ((warnings++))
    fi
    
    if [ -d "lib/config" ]; then
        echo -e "${GREEN}  ✓ config directory exists${NC}"
    else
        echo -e "${YELLOW}  ⚠ config directory not found${NC}"
        ((warnings++))
    fi
    
    if [ -d "lib/features" ]; then
        echo -e "${GREEN}  ✓ features directory exists${NC}"
    else
        echo -e "${YELLOW}  ⚠ features directory not found${NC}"
        ((warnings++))
    fi
else
    echo -e "${RED}✗ lib directory not found${NC}"
    ((errors++))
fi

# Check for generated files
echo "🔧 Checking generated files..."
if [ -f "lib/core/models/camera.freezed.dart" ]; then
    echo -e "${GREEN}✓ Code generation completed${NC}"
else
    echo -e "${YELLOW}⚠ Code generation not yet run${NC}"
    echo "   Run: flutter pub run build_runner build --delete-conflicting-outputs"
    ((warnings++))
fi

# Check .flutter_plugins
echo "📋 Checking .flutter_plugins..."
if [ -f ".flutter_plugins" ]; then
    echo -e "${GREEN}✓ Dependencies installed${NC}"
else
    echo -e "${YELLOW}⚠ Dependencies not installed${NC}"
    echo "   Run: flutter pub get"
    ((warnings++))
fi

# Check iOS setup
echo "🍎 Checking iOS setup..."
if [ -d "ios" ]; then
    if [ -f "ios/Podfile" ]; then
        echo -e "${GREEN}✓ iOS Podfile exists${NC}"
        
        if [ -d "ios/Pods" ]; then
            echo -e "${GREEN}✓ CocoaPods dependencies installed${NC}"
        else
            echo -e "${YELLOW}⚠ CocoaPods dependencies not installed${NC}"
            echo "   Run: cd ios && pod install && cd .."
            ((warnings++))
        fi
    else
        echo -e "${YELLOW}⚠ Podfile not found${NC}"
        ((warnings++))
    fi
else
    echo -e "${YELLOW}⚠ iOS directory not found${NC}"
    ((warnings++))
fi

# Check Android setup
echo "🤖 Checking Android setup..."
if [ -d "android" ]; then
    if [ -f "android/build.gradle" ]; then
        echo -e "${GREEN}✓ Android gradle files exist${NC}"
    else
        echo -e "${YELLOW}⚠ Android gradle files not found${NC}"
        ((warnings++))
    fi
else
    echo -e "${YELLOW}⚠ Android directory not found${NC}"
    ((warnings++))
fi

# Check documentation
echo "📚 Checking documentation..."
docs_found=0

if [ -f "README.md" ]; then
    echo -e "${GREEN}✓ README.md${NC}"
    ((docs_found++))
fi

if [ -f "ARCHITECTURE.md" ]; then
    echo -e "${GREEN}✓ ARCHITECTURE.md${NC}"
    ((docs_found++))
fi

if [ -f "QUICK_START.md" ]; then
    echo -e "${GREEN}✓ QUICK_START.md${NC}"
    ((docs_found++))
fi

if [ -f "BUILD_SETUP.md" ]; then
    echo -e "${GREEN}✓ BUILD_SETUP.md${NC}"
    ((docs_found++))
fi

if [ -f "ADVANCED_FEATURES.md" ]; then
    echo -e "${GREEN}✓ ADVANCED_FEATURES.md${NC}"
    ((docs_found++))
fi

if [ -f "PRODUCTION_CHECKLIST.md" ]; then
    echo -e "${GREEN}✓ PRODUCTION_CHECKLIST.md${NC}"
    ((docs_found++))
fi

if [ $docs_found -eq 0 ]; then
    echo -e "${YELLOW}⚠ Documentation files not found${NC}"
    ((warnings++))
else
    echo -e "${GREEN}✓ Documentation complete ($docs_found files)${NC}"
fi

echo ""
echo "================================"

if [ $errors -eq 0 ] && [ $warnings -eq 0 ]; then
    echo -e "${GREEN}✅ Setup Complete!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. flutter pub run build_runner build --delete-conflicting-outputs"
    echo "2. flutter run"
    exit 0
elif [ $errors -eq 0 ]; then
    echo -e "${YELLOW}⚠️  Setup mostly ready ($warnings warnings)${NC}"
    echo ""
    echo "Review warnings above and run:"
    echo "flutter pub run build_runner build --delete-conflicting-outputs"
    exit 0
else
    echo -e "${RED}❌ Setup incomplete ($errors errors, $warnings warnings)${NC}"
    exit 1
fi
