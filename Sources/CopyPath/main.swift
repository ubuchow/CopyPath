import AppKit
import Foundation

/// On-demand Finder Service: copies selected file/folder POSIX paths, then quits.
/// Idle memory ≈ 0 (process only runs while handling the service).

final class ServiceProvider: NSObject {
    /// NSServices — must match Info.plist `NSMessage`.
    @objc func copyFilePath(
        _ pboard: NSPasteboard,
        userData: String,
        error: AutoreleasingUnsafeMutablePointer<NSString>
    ) {
        let paths = Self.paths(from: pboard)
        guard !paths.isEmpty else {
            error.pointee = "没有可复制的文件路径" as NSString
            quitSoon()
            return
        }
        Self.copyToPasteboard(paths)
        quitSoon()
    }

    static func paths(from pboard: NSPasteboard) -> [String] {
        var result: [String] = []
        result.reserveCapacity(8)

        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: [
            .urlReadingFileURLsOnly: true
        ]) as? [URL] {
            for u in urls where u.isFileURL {
                result.append(u.path)
            }
        }

        if result.isEmpty,
           let names = pboard.propertyList(forType: NSPasteboard.PasteboardType("NSFilenamesPboardType")) as? [String] {
            result.append(contentsOf: names)
        }

        if result.isEmpty,
           let strs = pboard.readObjects(forClasses: [NSString.self], options: nil) as? [String] {
            for s in strs {
                if let u = URL(string: s), u.isFileURL {
                    result.append(u.path)
                } else if s.hasPrefix("/") {
                    result.append(s)
                }
            }
        }

        var seen = Set<String>()
        return result.filter { seen.insert($0).inserted }
    }

    static func copyToPasteboard(_ paths: [String]) {
        let text = paths.joined(separator: "\n")
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(text, forType: .string)
    }

    private func quitSoon() {
        DispatchQueue.main.async {
            NSApp.terminate(nil)
        }
    }
}

// MARK: - CLI: CopyPath /path/to/file

func handleCLI() -> Bool {
    let args = Array(CommandLine.arguments.dropFirst())
    guard !args.isEmpty else { return false }
    if args.contains("-h") || args.contains("--help") {
        fputs(
            """
            CopyPath — 复制文件路径到剪贴板

            用法:
              1) Finder 右键文件 → 服务 → 复制文件路径
              2) 命令行: CopyPath /path/to/file [more…]

            若服务菜单中没有该项：
              系统设置 → 键盘 → 键盘快捷键 → 服务
              → 文件和文件夹 → 勾选「复制文件路径」

            """,
            stderr
        )
        return true
    }
    var paths: [String] = []
    for a in args where !a.hasPrefix("-") {
        let p = (a as NSString).expandingTildeInPath
        paths.append((p as NSString).standardizingPath)
    }
    guard !paths.isEmpty else { return true }
    ServiceProvider.copyToPasteboard(paths)
    return true
}

// MARK: - Entry

let app = NSApplication.shared
app.setActivationPolicy(.accessory)

if handleCLI() {
    exit(0)
}

let provider = ServiceProvider()
app.servicesProvider = provider
NSUpdateDynamicServices()

// Stay briefly so macOS can deliver the service invocation.
// Accidental launch (double-click): quit after idle.
DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
    NSApp.terminate(nil)
}

app.run()
