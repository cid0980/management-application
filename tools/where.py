#!/usr/bin/env python3
"""Where is it? Finds code without reading whole files.

  python3 tools/where.py hand over tick     names and files with all the words
  python3 tools/where.py -o lib/.../x.dart  outline: every class and method,
                                            with its lines
  python3 tools/where.py -m [folder]        one line for each file: size, what
                                            it is

Read straight from the code, so it is never out of date.
"""
import re
import subprocess
import sys

TYPE = re.compile(r'^(?:abstract |final |sealed |base |interface |mixin )*(?:class|enum|mixin|extension|typedef) +(\w+)')
KEYWORDS = {'if', 'for', 'while', 'switch', 'return', 'catch', 'assert', 'super', 'await', 'else', 'throw', 'case', 'Function'}
MEMBER = re.compile(r'\bget (\w+)|(\w+)(?:<[^()]*>)?\(')
SCRIPT = re.compile(r'^\s{0,2}(?:export |async |var |const )*(?:function\*? +(\w+)|(\w+) = (?:async )?(?:function|\())')


def files():
    out = subprocess.run(['git', 'ls-files', '-co', '--exclude-standard', 'lib', 'functions', 'hosting', 'tools'],
                         capture_output=True, text=True, check=True).stdout.split('\n')
    return [f for f in out if re.search(r'\.(dart|js|py|html)$', f)
            and 'l10n/app_localizations' not in f and 'firebase_options' not in f]


def lines(path):
    with open(path, encoding='utf-8', errors='replace') as f:
        return f.read().split('\n')


def symbols(path, text):
    """[(line, indent, name)] of the types, functions and methods."""
    found = []
    for n, line in enumerate(text, 1):
        if not path.endswith('.dart'):
            m = SCRIPT.match(line) or re.match(r'^(?:def|class) (\w+)', line)
            if m:
                found.append((n, 0, next(g for g in m.groups() if g)))
            continue
        m = TYPE.match(line)
        if m:
            found.append((n, 0, m.group(1)))
            continue
        if line.startswith('   ') or line.rstrip().endswith((';', ',')) and '=>' not in line and 'abstract' not in line:
            if not re.match(r'^  [\w<>?, ]+ \w+\(.*\);$', line):
                continue
        name = next((a or b for a, b in MEMBER.findall(line) if (a or b) not in KEYWORDS), None)
        if name and re.match(r'^(  )?[A-Za-z_(]', line) and '= ' not in line.split(name)[0]:
            found.append((n, 2 if line.startswith(' ') else 0, name))
    return found


def about(text):
    """The first words said about a file."""
    for line in text[:80]:
        m = re.match(r'^\s*(?:///|//|""")\s*(\S.*)', line)
        if m and not m.group(1).startswith(('ignore', '!')):
            return m.group(1).rstrip('"')[:100]
    names = [TYPE.match(l) for l in text]
    return ', '.join(m.group(1) for m in names if m)[:100]


def main(args):
    if not args or args[0] in ('-h', '--help'):
        print(__doc__)
        return
    if args[0] == '-o':
        for path in args[1:]:
            text = lines(path)
            found = symbols(path, text)
            print(f'{path} ({len(text)} lines)  {about(text)}')
            for i, (n, indent, name) in enumerate(found):
                end = next((s[0] - 1 for s in found[i + 1:] if s[1] <= indent), len(text))
                print(f'{" " * indent}{n}-{end} {name}')
        return
    if args[0] == '-m':
        under = args[1].rstrip('/') if len(args) > 1 else ''
        for path in files():
            if path.startswith(under):
                text = lines(path)
                print(f'{path} ({len(text)})  {about(text)}')
        return
    words = [w.lower() for w in args]
    hits = []
    for path in files():
        text = lines(path)
        flat = path.lower().replace('_', '')
        if all(w in flat for w in words):
            hits.append((0, f'{path} ({len(text)} lines)  {about(text)}'))
        for n, _, name in symbols(path, text):
            where = flat + ' ' + name.lower()
            if all(w in where for w in words) and any(w in name.lower() for w in words):
                hits.append((1, f'{path}:{n} {name}'))
    hits.sort(key=lambda h: h[0])
    for _, said in hits[:60]:
        print(said)
    if not hits:
        print('Nothing by that name. Try one word, or grep for words on the page in lib/l10n/app_en.arb.')
    elif len(hits) > 60:
        print(f'... {len(hits) - 60} more: add a word')


if __name__ == '__main__':
    try:
        main(sys.argv[1:])
    except BrokenPipeError:
        pass
