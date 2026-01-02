import Foundation

struct GitService {
    private static var cachedExecutableURL: URL?
    private static var useEnvShim: Bool = false
    
    private static func resolveGitExecutable() -> (URL, [String]) {
        if let cached = cachedExecutableURL {
            return (cached, [])
        }
        let fm = FileManager.default
        if let override = ProcessInfo.processInfo.environment["GITCONF_GIT_PATH"],
           fm.isExecutableFile(atPath: override) {
            let url = URL(fileURLWithPath: override)
            cachedExecutableURL = url
            useEnvShim = false
            return (url, [])
        }
        if let overridePref = UserDefaults.standard.string(forKey: "GitConfGitPath"),
           fm.isExecutableFile(atPath: overridePref) {
            let url = URL(fileURLWithPath: overridePref)
            cachedExecutableURL = url
            useEnvShim = false
            return (url, [])
        }
        let candidates = [
            "/opt/homebrew/bin/git",
            "/usr/local/bin/git",
            "/opt/local/bin/git",
            "/usr/bin/git"
        ]
        for path in candidates {
            if fm.isExecutableFile(atPath: path) {
                let url = URL(fileURLWithPath: path)
                cachedExecutableURL = url
                useEnvShim = false
                return (url, [])
            }
        }
        let envURL = URL(fileURLWithPath: "/usr/bin/env")
        cachedExecutableURL = envURL
        useEnvShim = true
        return (envURL, ["git"])
    }
    
    static func run(_ args: [String]) async throws -> String {
        return try await Task.detached(priority: .userInitiated) {
            let task = Process()
            let pipe = Pipe()
            
            task.standardOutput = pipe
            task.standardError = pipe
            let (exe, prefix) = resolveGitExecutable()
            task.arguments = prefix + args
            task.executableURL = exe
            
            try task.run()
            task.waitUntilExit()
            
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            
            // Allow exit code 1 for queries that return empty (like 'git config key')
            if task.terminationStatus != 0 && task.terminationStatus != 1 {
                throw NSError(domain: "GitError", code: Int(task.terminationStatus), userInfo: [NSLocalizedDescriptionKey: output])
            }
            
            return output
        }.value
    }
    
    static func getGlobalConfig(key: String) async -> String {
        do {
            return try await run(["config", "--global", key])
        } catch {
            print("GitService error getting \(key): \(error)")
            return ""
        }
    }
    
    static func getAllGlobalConfigs() async -> [String: String] {
        do {
            // git config --global --list returns lines like "key=value"
            let output = try await run(["config", "--global", "--list"])
            var configs: [String: String] = [:]
            
            let lines = output.components(separatedBy: .newlines)
            for line in lines {
                let parts = line.split(separator: "=", maxSplits: 1).map(String.init)
                if parts.count == 2 {
                    configs[parts[0]] = parts[1]
                }
            }
            return configs
        } catch {
            print("GitService error getting all configs: \(error)")
            return [:]
        }
    }
    
    static func setGlobalConfig(key: String, value: String) async throws {
        if value.isEmpty {
            // Unset if empty
            _ = try await run(["config", "--global", "--unset", key])
        } else {
            _ = try await run(["config", "--global", key, value])
        }
    }
}
