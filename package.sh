#!/bin/bash

APP_NAME="GitConf"
APP_DIR=".build/artifacts/$APP_NAME.app"
EXECUTABLE=".build/debug/$APP_NAME"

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
cp help.html "$APP_DIR/Contents/Resources/"

# 复制可执行文件
cp "$EXECUTABLE" "$APP_DIR/Contents/MacOS/"

# 创建 Info.plist
cat > "$APP_DIR/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>com.trae.$APP_NAME</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

echo "Done! $APP_DIR created."
