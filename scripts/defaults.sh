#!/bin/sh
# dump all macOS defaults into the repo:
#   defaults/all.txt      raw `defaults read` (incl. -currentHost)
#   defaults/changed.txt  stored keys minus noise, as pasteable `defaults write` lines
# shortcut: "changed" = every stored key (macOS mostly only stores changed settings), no factory baseline
set -e
OUT="$HOME/dotfiles/defaults"
mkdir -p "$OUT"

{ defaults read; echo "# ---- currentHost ----"; defaults -currentHost read; } > "$OUT/all.txt" 2>/dev/null

python3 - "$OUT/changed.txt" <<'EOF'
import plistlib, re, shlex, subprocess, sys

# tune the noise filter here
NOISE_DOMAINS = re.compile(r"^(com\.apple\.(spaces|knowledge-agent|CloudKit.*|LSSharedFileList.*|.*\.LSSharedFileList|ncprefs|appstored|cseventlistener|xpc\..*|iTunes.*|commerce.*|Music|ServicesMenu\.Services|cloud\.quota|settings\.storage|assistant\.support|amp\..*|spotlightknowledged.*|EmojiCache|mmcs|windowserver\.displays|identityservices.*|systemsettingsagent|inputAnalytics.*|SetupAssistant|mediaanalysisd|universalaccessAuthWarning|DuetExpertCenter.*|AMPLibraryAgent|AppleMediaServices|bird.*|classroom|messages\.nicknames|TelephonyUtilities|sharingd|remindd|.*analytics.*|.*[Aa]gent)|.*\.(LSSharedFileList|savedState))$")
NOISE_KEYS = re.compile(
    r"NSWindow ?Frame|NSSplitView|NSTableView|NSToolbar|NSNavPanel|NSNavLastRoot|WindowBounds|WindowState|"
    r"Date|LastRun|Timestamp|LastUpdate|LastCheck|Recent|MRU|^SU|Sparkle|UUID|Identifier|"
    r"NSStatusItem Preferred Position|NSOSPLastRootDirectory|LaunchCount|RunCount|"
    r"Version|(?-i:^(Has|Did|Is|Last|Initial|Seen|Shown)[A-Z ])|Count$|Cache|Migrat|Bookmark|analytics|LaunchInfo|Crop",
    re.I,
)

def fmt(dom, key, val, host):
    cmd = f"defaults {'-currentHost ' if host else ''}write {shlex.quote(dom)} {shlex.quote(key)}"
    if isinstance(val, bool):
        return f"{cmd} -bool {str(val).lower()}"
    if isinstance(val, int):
        return f"{cmd} -int {val}"
    if isinstance(val, float):
        return f"{cmd} -float {val}"
    if isinstance(val, str):
        return f"{cmd} -string {shlex.quote(val)}"
    if isinstance(val, (list, dict)):
        return f"# {cmd} -{'array' if isinstance(val, list) else 'dict'} ...  (see all.txt)"
    return None  # data blobs and dates are noise

assert fmt("d", "k", True, False) == "defaults write d k -bool true"
assert fmt("d", "k", 2, True) == "defaults -currentHost write d k -int 2"
assert fmt("d", "a b", "it's", False) == "defaults write d 'a b' -string 'it'\"'\"'s'"
assert fmt("d", "k", b"x", False) is None

def domains(host):
    flag = ["-currentHost"] if host else []
    out = subprocess.run(["defaults", *flag, "domains"], capture_output=True, text=True).stdout
    return ["NSGlobalDomain"] + sorted(d.strip() for d in out.split(",") if d.strip())

lines = []
for host in (False, True):
    for dom in domains(host):
        if NOISE_DOMAINS.match(dom):
            continue
        flag = ["-currentHost"] if host else []
        raw = subprocess.run(["defaults", *flag, "export", dom, "-"], capture_output=True).stdout
        try:
            prefs = plistlib.loads(raw)
        except Exception:
            continue  # unreadable/sandboxed domain
        block = [l for k in sorted(prefs) if not NOISE_KEYS.search(k) and (l := fmt(dom, k, prefs[k], host))]
        if block:
            lines += [f"\n# == {dom}{' (currentHost)' if host else ''}"] + block

open(sys.argv[1], "w").write("\n".join(lines).lstrip() + "\n")
EOF

echo "Wrote $OUT/all.txt and $OUT/changed.txt. Review with: git -C $HOME/dotfiles diff"
