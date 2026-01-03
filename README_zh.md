# GitConf

一个简洁的 macOS 应用，用于查看和编辑你的全局 Git 配置，按类别展示，界面清晰易用。

## 构建与运行
[English README](./README.md)

### 环境要求
- macOS 13.0+
- Swift 5.9+

### 快速构建（命令行）
运行打包脚本生成应用：
```bash
./package.sh
```
应用将生成在 `.build/artifacts/GitConf.app`。

### 开发（Xcode）
直接用 Xcode 打开项目文件夹：
```bash
xed .
```
Xcode 会自动识别 SwiftPM 包结构，你可以直接在 Xcode 中编译和运行。

## 使用方法
- 左侧选择分类，右侧编辑配置项
- 开关用于布尔选项；下拉菜单显示默认值；输入框在回车或失焦时保存
- 点击 “Help” 打开本地文档：[help.html](./help.html)

## 许可
本项目采用 MIT 许可证 - 详情请参阅 [LICENSE](LICENSE) 文件。
