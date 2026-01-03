import re

def generate_help():
    swift_file = "Sources/GitConfigDefinitions.swift"
    html_file = "Sources/Resources/help.html"
    recommended_map = {
        # Identity / Core defaults
        "init.defaultBranch": "main",
        "user.useConfigOnly": "true",
        "commit.gpgsign": "true",
        "credential.helper": "osxkeychain",
        "core.filemode": "true",
        "core.quotepath": "false",
        "core.precomposeunicode": "true",
        "core.safecrlf": "warn",
        "core.symlinks": "true",
        "core.editor": "",
        "core.excludesfile": "",
        "advice.detachedHead": "true",
        "advice.statusHints": "true",
        # Pull/Push/Fetch behavior
        "pull.rebase": "true",
        "pull.ff": "only",
        "push.default": "simple",
        "push.autoSetupRemote": "true",
        "push.followTags": "true",
        "fetch.prune": "true",
        "fetch.recurseSubmodules": "on-demand",
        "fetch.all": "false",
        "core.fsmonitor": "true",
        "core.untrackedCache": "true",
        "merge.conflictstyle": "zdiff3",
        "rerere.enabled": "true",
        "color.ui": "auto",
        # Performance
        "core.preloadindex": "true",
        "checkout.workers": "0",
        "grep.threads": "0",
        "fetch.parallel": "0",
        "feature.manyFiles": "",
        "core.compression": "",
        "core.bigFileThreshold": "512m",
        "gc.auto": "6700",
        "pack.threads": "0",
        "pack.windowMemory": "",
        # Rebase & Merge
        "rebase.autoStash": "true",
        "rebase.autoSquash": "true",
        "rebase.updateRefs": "true",
        "rebase.missingCommitsCheck": "warn",
        "merge.autoStash": "true",
        "merge.renormalize": "false",
        "merge.tool": "",
        "merge.ff": "only",
        "merge.log": "false",
        "merge.stat": "true",
        # Diff
        "diff.algorithm": "histogram",
        "diff.colorMoved": "zebra",
        "diff.renames": "true",
        "diff.mnemonicPrefix": "",
        "diff.noprefix": "false",
        "diff.context": "3",
        "diff.wordRegex": "",
        "diff.wsErrorHighlight": "",
        # Submodules
        "diff.submodule": "log",
        "status.submoduleSummary": "true",
        "submodule.recurse": "true",
        # UI & Format
        "color.diff": "",
        "color.status": "",
        "color.branch": "",
        "core.pager": "",
        "pager.branch": "true",
        "pager.tag": "true",
        "interactive.singleKey": "false",
        "status.showUntrackedFiles": "normal",
        "status.short": "",
        "status.branch": "",
        "status.relativePaths": "true",
        "branch.sort": "-committerdate",
        "tag.sort": "version:refname",
        "grep.lineNumber": "true",
        "log.date": "iso",
        "log.abbrevCommit": "true",
        "log.showSignature": "true",
        "column.ui": "auto",
        # Network
        "http.proxy": "",
        "https.proxy": "",
        "http.sslVerify": "true",
        "http.postBuffer": "4m",
        "http.lowSpeedLimit": "1000",
        "http.lowSpeedTime": "30",
        "ssh.variant": ""
    }
    
    with open(swift_file, "r") as f:
        content = f.read()

    # Extract categories
    categories = []
    # Regex to find categories block
    category_pattern = re.compile(r'GitConfigCategory\(id: "(.*?)", name: "(.*?)", icon: ".*?", items: \[(.*?)\]\)', re.DOTALL)
    
    # Simple parsing strategy: split by "GitConfigCategory"
    parts = content.split("GitConfigCategory(id:")[1:]
    
    html_content = """<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Git Configuration Help</title>
    <style>
        :root { --primary-color: #0366d6; --bg-color: #f6f8fa; --border-color: #e1e4e8; --text-color: #24292e; }
        body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif; line-height: 1.6; color: var(--text-color); max-width: 900px; margin: 0 auto; padding: 20px; background-color: #fff; }
        h1 { border-bottom: 1px solid var(--border-color); padding-bottom: 10px; }
        h2 { margin-top: 30px; color: var(--primary-color); border-bottom: 1px solid #eaecef; padding-bottom: .3em; }
        table { width: 100%; border-collapse: collapse; margin-top: 15px; border: 1px solid var(--border-color); }
        th, td { text-align: left; padding: 12px; border-bottom: 1px solid var(--border-color); }
        th { background-color: var(--bg-color); font-weight: 600; }
        code { background-color: rgba(27,31,35,0.05); padding: 2px 4px; border-radius: 3px; font-family: "SFMono-Regular", Consolas, "Liberation Mono", Menlo, monospace; font-size: 85%; }
        .desc { color: #586069; }
        .default { color: #6a737d; font-size: 0.9em; }
    </style>
</head>
<body>
    <h1>Git Configuration Guide</h1>
    <p>Complete reference for all settings available in GitConf.</p>
"""

    for part in parts:
        # Extract name
        name_match = re.search(r'name: "(.*?)"', part)
        if not name_match: continue
        name = name_match.group(1)
        
        html_content += f"    <h2>{name}</h2>\n    <table>\n        <tr><th>Key</th><th>Label</th><th>Description</th></tr>\n"
        
        # Extract items
        # We look for GitConfigItem(...)
        item_pattern = re.compile(r'GitConfigItem\(id: "(.*?)", label: "(.*?)", type: .*?, description: "(.*?)"(?:, defaultValue: "(.*?)")?\)')
        
        for item in item_pattern.finditer(part):
            key = item.group(1)
            label = item.group(2)
            desc = item.group(3)
            default_val = item.group(4)
            rec_val = recommended_map.get(key, "")
            
            default_html = f"<br><span class='default' style='color: #28a745; font-weight: 600;'>Recommended: {default_val}</span>" if default_val else ""
            
            html_content += (
                f"        <tr>"
                f"<td><code>{key}</code></td>"
                f"<td>{label}</td>"
                f"<td data-default=\"{default_val or ''}\" data-recommended=\"{rec_val}\">"
                f"<span class='desc'>{desc}</span>{default_html}</td></tr>\n"
            )
            
        html_content += "    </table>\n"

    html_content += """
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const rows = document.querySelectorAll('tr');
            rows.forEach(row => {
                const descCell = row.cells && row.cells[2];
                if (!descCell) return;
                const defVal = descCell.dataset.default || "";
                const recVal = descCell.dataset.recommended || "";

                const defaultSpan = row.querySelector('.default');
                const descSpan = row.querySelector('.desc');

                if (descSpan) {
                    descSpan.textContent = descSpan.textContent.replace(/recommended/gi, '').trim();
                }

                if (recVal) {
                    const labelCell = row.cells[1];
                    if (labelCell) {
                        const checkMark = document.createElement('span');
                        checkMark.textContent = ' ✅';
                        checkMark.className = 'recommend-icon';
                        labelCell.appendChild(checkMark);
                    }
                }

                if (defaultSpan) {
                    if (recVal) {
                        defaultSpan.innerHTML = `
                            <div class="config-val">默认值：${defVal}</div>
                            <div class="config-val">推荐值：${recVal}</div>
                        `;
                    } else {
                        defaultSpan.innerHTML = `
                            <div class="config-val">默认值：${defVal}</div>
                        `;
                    }
                    defaultSpan.style.fontWeight = 'normal';
                    defaultSpan.style.color = 'inherit';
                }
            });
        });
    </script>
</body>
</html>"""
    
    with open(html_file, "w") as f:
        f.write(html_content)
    
    print(f"Generated {html_file}")

if __name__ == "__main__":
    generate_help()
