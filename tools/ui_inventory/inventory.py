"""Lists what every screen can do: its keys, buttons, routes and labels.

Run before and after a restyle and compare the two outputs; a restyle must
leave every line the same (CLAUDE.md: building UI never changes how a
function works).

    python3 -I tools/ui_inventory/inventory.py > before.txt
    ... restyle ...
    python3 -I tools/ui_inventory/inventory.py > after.txt
    diff before.txt after.txt
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
DIRS = ["lib/ui/screens", "lib/ui/shell", "lib/ui/widgets"]

KEY = re.compile(r"Key\(\s*'([^']+)'")
KEY_I = re.compile(r"Key\(\s*'([^']*\$[^']*)'")
CALLBACK = re.compile(r"\b(onPressed|onTap|onLongPress|onChanged|onSelected|onSubmitted|onDismissed|onToggle|onSave|onAction|onScan|onRetry)\s*:")
ROUTE = re.compile(r"(?:context|router|GoRouter\.of\(context\))\.(go|push|pushReplacement|replace)\(\s*'([^']*)'")
OPEN = re.compile(r"\b(open[A-Z]\w*Sheet|openPage|showModalBottomSheet|showDialog|showInputSheet|confirmSheet)\(")
TOOLTIP = re.compile(r"tooltip:\s*(?:context\.)?l10n\.(\w+)")
L10N = re.compile(r"l10n\.(\w+)")
REPO = re.compile(r"\b(\w*[Rr]epo\w*)\.(\w+)\(")


def scan(path):
    text = path.read_text(encoding="utf-8")
    out = []
    keys = sorted(set(KEY.findall(text)))
    if keys:
        out.append("  keys: " + ", ".join(keys))
    calls = {}
    for m in CALLBACK.findall(text):
        calls[m] = calls.get(m, 0) + 1
    if calls:
        out.append("  callbacks: " + ", ".join(f"{k} x{v}" for k, v in sorted(calls.items())))
    routes = sorted(set(f"{v} {p}" for v, p in ROUTE.findall(text)))
    if routes:
        out.append("  routes: " + ", ".join(routes))
    opens = {}
    for m in OPEN.findall(text):
        opens[m] = opens.get(m, 0) + 1
    if opens:
        out.append("  opens: " + ", ".join(f"{k} x{v}" for k, v in sorted(opens.items())))
    repo = sorted(set(f"{a}.{b}" for a, b in REPO.findall(text)))
    if repo:
        out.append("  data calls: " + ", ".join(repo))
    tips = sorted(set(TOOLTIP.findall(text)))
    if tips:
        out.append("  tooltips: " + ", ".join(tips))
    words = sorted(set(L10N.findall(text)))
    if words:
        out.append(f"  words shown ({len(words)}): " + ", ".join(words))
    return out


def main():
    for d in DIRS:
        for path in sorted((ROOT / d).rglob("*.dart")):
            lines = scan(path)
            if lines:
                print(path.relative_to(ROOT).as_posix())
                print("\n".join(lines))
    return 0


if __name__ == "__main__":
    sys.exit(main())
