# CopyPath

在 macOS Finder **右键 → 服务** 中加入 **「复制文件路径」**。

## 设计

| 目标 | 做法 |
|------|------|
| 空闲内存 ≈ 0 | 系统「服务」按需启动，用完即退 |
| 体积极小 | 单文件 App，约 100–180KB |
| 不破坏系统 | 标准 `NSServices`，无注入、无常驻扩展 |

## 安装

```bash
git clone https://github.com/ubuchow/CopyPath.git
cd CopyPath
./scripts/install.sh
```

若右键「服务」里没有该项：

1. **系统设置 → 键盘 → 键盘快捷键 → 服务**
2. **文件和文件夹** → 勾选 **「复制文件路径」**

## 使用

1. 选中文件/文件夹  
2. **右键 → 服务 → 复制文件路径**  
3. `⌘V` 粘贴绝对路径（多选时每行一个）

命令行：

```bash
~/Applications/CopyPath.app/Contents/MacOS/CopyPath ~/Desktop/a.txt
```

## 卸载

```bash
./scripts/uninstall.sh
```

## 许可

[MIT](LICENSE) © ubuchow
