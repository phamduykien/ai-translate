#!/bin/bash
set -e

BASE_DIR="/app/ai-translate/android-env"
mkdir -p "$BASE_DIR"
cd "$BASE_DIR"

# 1. Download and Extract OpenJDK 17
if [ ! -d "jdk-17.0.2" ]; then
    echo "Downloading OpenJDK 17..."
    wget -q https://download.java.net/java/GA/jdk17.0.2/dfd4a8d0985749f896bed50d7138ee7f/8/GPL/openjdk-17.0.2_linux-x64_bin.tar.gz
    tar -xzf openjdk-17.0.2_linux-x64_bin.tar.gz
    rm openjdk-17.0.2_linux-x64_bin.tar.gz
fi

export JAVA_HOME="$BASE_DIR/jdk-17.0.2"
export PATH="$JAVA_HOME/bin:$PATH"

# 2. Download and Extract Android Command Line Tools
if [ ! -d "android-sdk" ]; then
    echo "Downloading Android Command Line Tools..."
    wget -q https://dl.google.com/android/repository/commandlinetools-linux-9477386_latest.zip -O cmdline-tools.zip
    
    mkdir -p android-sdk/cmdline-tools
    unzip -q cmdline-tools.zip -d android-sdk/cmdline-tools/
    rm cmdline-tools.zip
    
    # cmdline tools need to be placed in a specific structure: cmdline-tools/latest/...
    mv android-sdk/cmdline-tools/cmdline-tools android-sdk/cmdline-tools/latest
fi

export ANDROID_HOME="$BASE_DIR/android-sdk"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"

# 3. Accept Licenses
echo "Accepting Android SDK licenses..."
yes | sdkmanager --licenses >/dev/null 2>&1

echo "========================================"
echo "Environment configured!"
echo "JAVA_HOME=$JAVA_HOME"
echo "ANDROID_HOME=$ANDROID_HOME"
echo "========================================"

echo "Building whisper.android APK..."
cd /app/ai-translate/whisper.cpp/examples/whisper.android

# Cấp quyền thực thi cho gradlew
chmod +x gradlew

# Chạy build, gradle sẽ tự tải các dependencies/NDK cần thiết
./gradlew assembleDebug

echo "========================================"
echo "Build finished! Check /app/ai-translate/whisper.cpp/examples/whisper.android/app/build/outputs/apk/debug/app-debug.apk"
