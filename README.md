# GitConf

GitConf is a simple macOS app to view and edit your global Git settings with a clean, categorized UI.

[中文文档 / Chinese README](./README_zh.md)

## Build & Run

### Prerequisites
- macOS 13.0+
- Swift 5.9+

### Quick Build (Command Line)
Run the package script to build the app bundle:
```bash
./package.sh
```
The app will be created at `.build/artifacts/GitConf.app`.

### Development (Xcode)
Simply open the project folder in Xcode:
```bash
xed .
```
Xcode will automatically recognize the SwiftPM package structure. You can build and run directly within Xcode.

## Usage
- Choose a category on the left and edit items on the right
- Switches toggle boolean options; pickers show default labels; text fields save on Enter or blur
- Click “Help” to open the local documentation: [help.html](./help.html)

## License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
