#!/bin/bash

APP_NAME="GitConf"
APP_DIR=".build/artifacts/$APP_NAME.app"
EXECUTABLE=".build/debug/$APP_NAME"

# 生成图标
echo "Generating Icons..."
xcrun swiftc Scripts/IconGenerator.swift -o .build/icon_gen
.build/icon_gen

# 编译
echo "Building..."
xcrun swift build

if [ $? -ne 0 ]; then
    echo "Build failed"
    exit 1
fi

# 创建目录结构
echo "Creating App Bundle..."
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"
# cp help.html "$APP_DIR/Contents/Resources/"

# 复制可执行文件
cp "$EXECUTABLE" "$APP_DIR/Contents/MacOS/"

# 复制资源 Bundle (如果存在)
if [ -d ".build/debug/GitConf_GitConf.bundle" ]; then
    cp -r ".build/debug/GitConf_GitConf.bundle" "$APP_DIR/Contents/Resources/"
fi

# 复制 AppIcon
if [ -f "Sources/Resources/AppIcon.icns" ]; then
    cp "Sources/Resources/AppIcon.icns" "$APP_DIR/Contents/Resources/"
fi

# 复制 Info.plist
cp "Sources/Info.plist" "$APP_DIR/Contents/Info.plist"

echo "Done! $APP_DIR created."
