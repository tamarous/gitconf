import Foundation

enum ConfigType {
    case string
    case boolean
    case options([String])
}

struct GitConfigItem: Identifiable {
    let id: String // This is the git config key, e.g., "user.name"
    let label: String
    let type: ConfigType
    let description: String?
    let defaultValue: String?
    
    var key: String { id }
    
    init(id: String, label: String, type: ConfigType, description: String? = nil, defaultValue: String? = nil) {
        self.id = id
        self.label = label
        self.type = type
        self.description = description
        self.defaultValue = defaultValue
    }
}

struct GitConfigCategory: Identifiable {
    let id: String
    let name: String
    let icon: String
    let items: [GitConfigItem]
}

let allGitConfigCategories: [GitConfigCategory] = [
    GitConfigCategory(id: "identity", name: "Identity", icon: "person.circle", items: [
        GitConfigItem(id: "user.name", label: "Name", type: .string, description: "Your name for commits"),
        GitConfigItem(id: "user.email", label: "Email", type: .string, description: "Your email for commits"),
        GitConfigItem(id: "user.signingkey", label: "Signing Key", type: .string, description: "GPG key ID for signing"),
        GitConfigItem(id: "commit.gpgsign", label: "Auto Sign", type: .boolean, description: "Sign commits automatically"),
        GitConfigItem(id: "user.useConfigOnly", label: "Use Config Only", type: .boolean, description: "Force using configured name/email"),
        GitConfigItem(id: "credential.helper", label: "Credential Helper", type: .options(["osxkeychain", "store", "cache", ""]), description: "Helper to store credentials", defaultValue: "osxkeychain")
    ]),
    
    GitConfigCategory(id: "core", name: "Core", icon: "gear", items: [
        GitConfigItem(id: "init.defaultBranch", label: "Default Branch", type: .string, description: "Default branch name (e.g., main)", defaultValue: "master"),
        GitConfigItem(id: "init.templateDir", label: "Template Dir", type: .string, description: "Path to default templates"),
        
        GitConfigItem(id: "pull.rebase", label: "Pull Rebase", type: .boolean, description: "Rebase local commits on pull", defaultValue: "false"),
        GitConfigItem(id: "pull.ff", label: "Pull Fast-Forward", type: .options(["only", "false", "true"]), description: "Fast-forward behavior on pull"),
        
        GitConfigItem(id: "push.default", label: "Push Default", type: .options(["simple", "matching", "upstream", "current", "nothing"]), description: "Default push behavior", defaultValue: "simple"),
        GitConfigItem(id: "push.autoSetupRemote", label: "Auto Setup Remote", type: .boolean, description: "Auto set upstream on push"),
        GitConfigItem(id: "push.followTags", label: "Push Follow Tags", type: .boolean, description: "Push relevant tags automatically", defaultValue: "false"),
        
        GitConfigItem(id: "fetch.prune", label: "Fetch Prune", type: .boolean, description: "Remove deleted remote branches", defaultValue: "false"),
        GitConfigItem(id: "fetch.recurseSubmodules", label: "Fetch Submodules", type: .options(["true", "false", "on-demand"]), description: "Recursively fetch submodules", defaultValue: "on-demand"),
        GitConfigItem(id: "fetch.all", label: "Fetch All", type: .boolean, description: "Fetch from all remotes by default", defaultValue: "false"),
        
        GitConfigItem(id: "core.editor", label: "Editor", type: .string, description: "Default editor (e.g., vim, code --wait)"),
        GitConfigItem(id: "core.excludesfile", label: "Global Ignore", type: .string, description: "Path to global .gitignore"),
        GitConfigItem(id: "core.filemode", label: "File Mode", type: .boolean, description: "Trust executable bit", defaultValue: "true"),
        GitConfigItem(id: "core.quotepath", label: "Quote Path", type: .boolean, description: "Quote non-ASCII paths", defaultValue: "true"),
        GitConfigItem(id: "core.precomposeunicode", label: "Precompose Unicode", type: .boolean, description: "For macOS file paths", defaultValue: "true"),
        GitConfigItem(id: "core.askPass", label: "AskPass", type: .string, description: "Program for password prompt"),
        GitConfigItem(id: "core.safecrlf", label: "Safe CRLF", type: .options(["true", "false", "warn"]), description: "Check CRLF conversion safety", defaultValue: "false"),
        GitConfigItem(id: "core.symlinks", label: "Symlinks", type: .boolean, description: "Support symbolic links", defaultValue: "true"),
        GitConfigItem(id: "advice.detachedHead", label: "Adv. Detached Head", type: .boolean, description: "Warn about detached HEAD", defaultValue: "true"),
        GitConfigItem(id: "advice.statusHints", label: "Adv. Status Hints", type: .boolean, description: "Show hints in status output", defaultValue: "true")
    ]),
    
    GitConfigCategory(id: "automation_safety", name: "Automation & Safety", icon: "lock.shield", items: [
        GitConfigItem(id: "help.autocorrect", label: "Autocorrect Delay", type: .string, description: "Deciseconds to wait (e.g. 20)", defaultValue: "0"),
        GitConfigItem(id: "clean.requireForce", label: "Clean Require Force", type: .boolean, description: "Prevent git clean without -f", defaultValue: "true"),
        GitConfigItem(id: "apply.whitespace", label: "Apply Whitespace", type: .options(["fix", "nowarn", "warn", "error"]), description: "Whitespace handling in git apply", defaultValue: "warn"),
        GitConfigItem(id: "tag.forceSignAnnotated", label: "Sign Annotated Tags", type: .boolean, description: "Force signing annotated tags", defaultValue: "false"),
        GitConfigItem(id: "commit.status", label: "Commit Status", type: .boolean, description: "Include status in commit message editor", defaultValue: "true"),
        GitConfigItem(id: "am.threeWay", label: "AM Three-Way", type: .boolean, description: "Fall back to 3-way merge in git am", defaultValue: "false")
    ]),
    
    GitConfigCategory(id: "performance", name: "Performance", icon: "speedometer", items: [
        GitConfigItem(id: "core.fsmonitor", label: "FS Monitor", type: .boolean, description: "Use OS file system monitor (huge speedup)", defaultValue: "false"),
        GitConfigItem(id: "core.preloadindex", label: "Preload Index", type: .boolean, description: "Parallel index preload", defaultValue: "true"),
        GitConfigItem(id: "core.untrackedCache", label: "Untracked Cache", type: .boolean, description: "Cache untracked files", defaultValue: "false"),
        GitConfigItem(id: "checkout.workers", label: "Checkout Workers", type: .string, description: "Parallel checkout workers (0 for auto)", defaultValue: "0"),
        GitConfigItem(id: "grep.threads", label: "Grep Threads", type: .string, description: "Parallel grep threads (0 for auto)", defaultValue: "0"),
        GitConfigItem(id: "fetch.parallel", label: "Fetch Parallel", type: .string, description: "Number of parallel fetch tasks (0 for auto)", defaultValue: "0"),
        GitConfigItem(id: "feature.manyFiles", label: "Many Files", type: .boolean, description: "Optimize for repos with many files", defaultValue: "false"),
        GitConfigItem(id: "core.compression", label: "Compression", type: .string, description: "Compression level (-1 to 9)"),
        GitConfigItem(id: "core.bigFileThreshold", label: "Big File Threshold", type: .string, description: "Max size for delta compression", defaultValue: "512m"),
        GitConfigItem(id: "gc.auto", label: "GC Auto", type: .string, description: "Auto GC threshold (0 to disable)", defaultValue: "6700"),
        GitConfigItem(id: "pack.threads", label: "Pack Threads", type: .string, description: "Threads for packing (0 for auto)", defaultValue: "0"),
        GitConfigItem(id: "pack.windowMemory", label: "Pack Window Memory", type: .string, description: "Memory limit per thread for packing")
    ]),
    
    GitConfigCategory(id: "rebase_merge", name: "Rebase & Merge", icon: "arrow.triangle.merge", items: [
        GitConfigItem(id: "rebase.autoStash", label: "Rebase AutoStash", type: .boolean, description: "Stash changes before rebase", defaultValue: "false"),
        GitConfigItem(id: "rebase.autoSquash", label: "Rebase AutoSquash", type: .boolean, description: "Auto-squash fixup commits", defaultValue: "false"),
        GitConfigItem(id: "rebase.updateRefs", label: "Rebase Update Refs", type: .boolean, description: "Update stacked branches", defaultValue: "false"),
        GitConfigItem(id: "rebase.missingCommitsCheck", label: "Missing Check", type: .options(["ignore", "warn", "error"]), description: "Check for missing commits in rebase"),
        GitConfigItem(id: "merge.autoStash", label: "Merge AutoStash", type: .boolean, description: "Stash changes before merge", defaultValue: "false"),
        GitConfigItem(id: "merge.renormalize", label: "Merge Renormalize", type: .boolean, description: "Renormalize EOL during merge", defaultValue: "false"),
        
        GitConfigItem(id: "merge.tool", label: "Merge Tool", type: .string, description: "External merge tool"),
        GitConfigItem(id: "merge.conflictstyle", label: "Conflict Style", type: .options(["merge", "diff3", "zdiff3"]), description: "Style of conflict markers", defaultValue: "merge"),
        GitConfigItem(id: "merge.ff", label: "Merge Fast-Forward", type: .options(["only", "false", "true"]), description: "Fast-forward merge behavior"),
        GitConfigItem(id: "merge.log", label: "Merge Log", type: .boolean, description: "Include log in merge commit", defaultValue: "false"),
        GitConfigItem(id: "merge.stat", label: "Merge Stat", type: .boolean, description: "Show diffstat at merge", defaultValue: "true"),
        
        GitConfigItem(id: "rerere.enabled", label: "Rerere", type: .boolean, description: "Reuse recorded resolution of conflicts", defaultValue: "false")
    ]),
    
    GitConfigCategory(id: "diff", name: "Diff", icon: "doc.text.magnifyingglass", items: [
        GitConfigItem(id: "diff.algorithm", label: "Diff Algorithm", type: .options(["myers", "minimal", "patience", "histogram"]), description: "Algorithm to generate diffs", defaultValue: "myers"),
        GitConfigItem(id: "diff.tool", label: "Diff Tool", type: .string, description: "External diff tool"),
        GitConfigItem(id: "diff.colorMoved", label: "Color Moved", type: .options(["no", "default", "zebra", "dimmed-zebra"]), description: "Highlight moved lines"),
        GitConfigItem(id: "diff.renames", label: "Detect Renames", type: .options(["true", "copies", "false"]), description: "Rename detection", defaultValue: "true"),
        GitConfigItem(id: "diff.mnemonicPrefix", label: "Mnemonic Prefix", type: .boolean, description: "Use i/w/c instead of a/b prefixes"),
        GitConfigItem(id: "diff.noprefix", label: "No Prefix", type: .boolean, description: "Remove a/b prefixes completely", defaultValue: "false"),
        GitConfigItem(id: "diff.context", label: "Diff Context", type: .string, description: "Lines of context (default 3)", defaultValue: "3"),
        GitConfigItem(id: "diff.wordRegex", label: "Word Regex", type: .string, description: "Regex to define what a 'word' is"),
        GitConfigItem(id: "diff.wsErrorHighlight", label: "WS Error Highlight", type: .options(["none", "old", "new", "context", "all"]), description: "Highlight whitespace errors"),
        
        GitConfigItem(id: "core.autocrlf", label: "Auto CRLF", type: .options(["true", "false", "input"]), description: "Line ending conversion", defaultValue: "false"),
        GitConfigItem(id: "core.ignorecase", label: "Ignore Case", type: .boolean, description: "Ignore case in filenames"),
        
        GitConfigItem(id: "commit.template", label: "Commit Template", type: .string, description: "Path to commit message template"),
        GitConfigItem(id: "commit.cleanup", label: "Commit Cleanup", type: .options(["strip", "whitespace", "verbatim", "scissors"]), description: "Commit message cleanup mode", defaultValue: "strip"),
        GitConfigItem(id: "commit.verbose", label: "Commit Verbose", type: .boolean, description: "Show diff in commit message"),
        
        GitConfigItem(id: "blame.date", label: "Blame Date", type: .options(["iso", "local", "relative", "short"]), description: "Date format for git blame"),
        GitConfigItem(id: "blame.ignoreRevsFile", label: "Ignore Revs File", type: .string, description: "File containing revisions to ignore in blame")
    ]),
    
    GitConfigCategory(id: "submodules", name: "Submodules", icon: "square.stack.3d.down.right", items: [
        GitConfigItem(id: "diff.submodule", label: "Diff Submodule", type: .options(["short", "log", "diff"]), description: "Format of submodule diffs"),
        GitConfigItem(id: "status.submoduleSummary", label: "Status Summary", type: .boolean, description: "Show submodule summary in status", defaultValue: "false"),
        GitConfigItem(id: "submodule.recurse", label: "Recurse", type: .boolean, description: "Recurse into submodules for commands", defaultValue: "false")
    ]),
    
    GitConfigCategory(id: "ui", name: "UI & Format", icon: "paintbrush", items: [
        GitConfigItem(id: "color.ui", label: "Color UI", type: .options(["auto", "always", "false"]), description: "Enable colors in output", defaultValue: "auto"),
        GitConfigItem(id: "color.diff", label: "Color Diff", type: .options(["auto", "always", "false"]), description: "Enable colors in diffs"),
        GitConfigItem(id: "color.status", label: "Color Status", type: .options(["auto", "always", "false"]), description: "Enable colors in status"),
        GitConfigItem(id: "color.branch", label: "Color Branch", type: .options(["auto", "always", "false"]), description: "Enable colors in branch"),
        
        GitConfigItem(id: "core.pager", label: "Pager", type: .string, description: "Text viewer for output (e.g., less)"),
        GitConfigItem(id: "pager.branch", label: "Page Branch", type: .boolean, description: "Use pager for git branch", defaultValue: "true"),
        GitConfigItem(id: "pager.tag", label: "Page Tag", type: .boolean, description: "Use pager for git tag", defaultValue: "true"),
        GitConfigItem(id: "interactive.singleKey", label: "Single Key", type: .boolean, description: "No Enter key in interactive mode", defaultValue: "false"),
        
        GitConfigItem(id: "status.showUntrackedFiles", label: "Show Untracked", type: .options(["no", "normal", "all"]), description: "Show untracked files in status", defaultValue: "normal"),
        GitConfigItem(id: "status.short", label: "Short Status", type: .boolean, description: "Use short status format by default"),
        GitConfigItem(id: "status.branch", label: "Status Branch", type: .boolean, description: "Show branch info in status"),
        GitConfigItem(id: "status.relativePaths", label: "Relative Paths", type: .boolean, description: "Show paths relative to CWD", defaultValue: "false"),
        
        GitConfigItem(id: "branch.sort", label: "Branch Sort", type: .string, description: "Sort key for branch (e.g. -committerdate)"),
        GitConfigItem(id: "tag.sort", label: "Tag Sort", type: .string, description: "Sort key for tag (e.g. version:refname)"),
        
        GitConfigItem(id: "grep.lineNumber", label: "Grep Line Num", type: .boolean, description: "Show line numbers in grep", defaultValue: "false"),
        
        GitConfigItem(id: "log.date", label: "Log Date", type: .options(["default", "iso", "local", "relative", "short"]), description: "Default date format"),
        GitConfigItem(id: "log.abbrevCommit", label: "Abbrev Commit", type: .boolean, description: "Show abbreviated commit hashes"),
        GitConfigItem(id: "log.showSignature", label: "Show Signature", type: .boolean, description: "Validate signatures in log"),
        
        GitConfigItem(id: "column.ui", label: "Column UI", type: .options(["auto", "always", "never"]), description: "Column layout for lists")
    ]),
    
    GitConfigCategory(id: "network", name: "Network", icon: "network", items: [
        GitConfigItem(id: "http.proxy", label: "HTTP Proxy", type: .string, description: "Proxy for HTTP requests"),
        GitConfigItem(id: "https.proxy", label: "HTTPS Proxy", type: .string, description: "Proxy for HTTPS requests"),
        GitConfigItem(id: "http.sslVerify", label: "SSL Verify", type: .boolean, description: "Verify SSL certificates", defaultValue: "true"),
        GitConfigItem(id: "http.postBuffer", label: "Post Buffer", type: .string, description: "Max HTTP POST buffer size", defaultValue: "1m"),
        GitConfigItem(id: "http.lowSpeedLimit", label: "Low Speed Limit", type: .string, description: "Min bytes/sec before timeout"),
        GitConfigItem(id: "http.lowSpeedTime", label: "Low Speed Time", type: .string, description: "Seconds for low speed limit"),
        GitConfigItem(id: "ssh.variant", label: "SSH Variant", type: .options(["ssh", "plink", "putty", "tortoiseplink"]), description: "SSH client variant")
    ]),
    
    GitConfigCategory(id: "aliases", name: "Aliases", icon: "command", items: [
        GitConfigItem(id: "alias.co", label: "co (checkout)", type: .string, description: "Alias for checkout"),
        GitConfigItem(id: "alias.br", label: "br (branch)", type: .string, description: "Alias for branch"),
        GitConfigItem(id: "alias.ci", label: "ci (commit)", type: .string, description: "Alias for commit"),
        GitConfigItem(id: "alias.st", label: "st (status)", type: .string, description: "Alias for status"),
        GitConfigItem(id: "alias.s", label: "s (status -s)", type: .string, description: "Alias for short status"),
        GitConfigItem(id: "alias.l", label: "l (log --oneline)", type: .string, description: "Alias for one-line log"),
        GitConfigItem(id: "alias.unstage", label: "unstage", type: .string, description: "Alias for reset HEAD --"),
        GitConfigItem(id: "alias.last", label: "last", type: .string, description: "Alias for log -1 HEAD"),
        GitConfigItem(id: "alias.lg", label: "lg (graph)", type: .string, description: "Pretty graph log"),
        GitConfigItem(id: "alias.cp", label: "cp (cherry-pick)", type: .string, description: "Alias for cherry-pick"),
        GitConfigItem(id: "alias.cl", label: "cl (clone)", type: .string, description: "Alias for clone"),
        GitConfigItem(id: "alias.df", label: "df (diff)", type: .string, description: "Alias for diff"),
        GitConfigItem(id: "alias.dc", label: "dc (diff --cached)", type: .string, description: "Alias for diff --cached"),
        GitConfigItem(id: "alias.ls", label: "ls (ls-files)", type: .string, description: "Alias for ls-files"),
        GitConfigItem(id: "alias.ign", label: "ign (ls-files -o)", type: .string, description: "List ignored files"),
        GitConfigItem(id: "alias.amend", label: "amend", type: .string, description: "Alias for commit --amend --no-edit"),
        GitConfigItem(id: "alias.who", label: "who", type: .string, description: "Show shortlog -s -n"),
        GitConfigItem(id: "alias.undo", label: "undo", type: .string, description: "Alias for reset --soft HEAD^"),
        GitConfigItem(id: "alias.wipe", label: "wipe", type: .string, description: "Alias for reset --hard (DANGER)"),
        GitConfigItem(id: "alias.up", label: "up", type: .string, description: "Alias for pull --rebase"),
        GitConfigItem(id: "alias.save", label: "save", type: .string, description: "Alias for commit -am 'save'"),
        GitConfigItem(id: "alias.root", label: "root", type: .string, description: "Alias for rev-parse --show-toplevel")
    ])
]
