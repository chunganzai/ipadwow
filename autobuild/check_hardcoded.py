#!/usr/bin/env python3
"""List user-visible English written straight into the WolkaraForever code that the
zh-Hant phrase table (wolkaraforever/Shell/zh-Hant.lproj/Phrases.strings) does not
translate.

    check_hardcoded.py <wolkaraforever checkout>

Exit 0 when everything found is translated (or listed in IGNORE below), 1 otherwise.
The scan looks at the places our TKZhHant hooks cover: error descriptions, alert titles
and actions, status labels, the diagnostics page, its reports and startup progress.
Log lines (WKLog, NSLog, fprintf) are skipped: logs stay English on purpose.
"""
import pathlib
import re
import sys

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
table_path = root / "wolkaraforever/Shell/zh-Hant.lproj/Phrases.strings"

# Developer-only command-line probes in main.m (never shown in normal use), and text
# that is a name or a code rather than a sentence.
IGNORE_FILES_LINES = {
    "wolkaraforever/Shell/main.m": range(1690, 2000),
}
# Command-line probes only (never shown in the app). Skipped by function name, so lines
# upstream adds above them do not shift the skip (v1.3 broke the old line ranges).
IGNORE_FUNCTIONS = {
    "platform/launcher/App/Diagnostics.m": ("TKSparseMemoryProbeReport", "TKReserveUntilRefused",
                                            "TKReserveFixed", "TKVMProbeReport"),
}


def function_lines(lines, names):
    """Line numbers (1-based) from each named top-level function's header to its closing brace."""
    skip = set()
    for i, line in enumerate(lines):
        if any(re.match(r"^[A-Za-z].*\b" + n + r"\(", line) for n in names):
            j = i
            while j < len(lines) and lines[j] != "}":
                j += 1
            skip.update(range(i + 1, j + 2))
    return skip
IGNORE = {
    "Preparing %@\\nConnecting to the developer service…",
    # Translated at run time as the whole sentence "... passed" / "... failed".
    "CPU interpreter probe %@\\n\\n%@",
    # CapturedShaderProbe's counter keys, never shown.
    "functions failed", "other functions", "compute pipelines", "compute pipelines failed",
    # Simulator-only line.
    "Simulator: its Metal builds no GPU code from desktop AIR (\\\"Target OS is incompatible\\\"); pipeline results count only on a device.\\n",
}


def unescape(s):
    return s.encode("utf-8").decode("unicode_escape").encode("latin-1").decode("utf-8")


def load_table():
    text = table_path.read_text(encoding="utf-8")
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    pairs = re.findall(r'"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', text)
    exact, phrases = {}, []
    for k, v in pairs:
        k, v = unescape(k), unescape(v)
        if k.startswith("="):
            exact[k[1:]] = v
        else:
            exact[k] = v
            phrases.append((k, v))
    phrases.sort(key=lambda p: -len(p[0]))
    return exact, phrases


def translate(text, exact, phrases):
    if text in exact:
        return exact[text]
    for k, v in phrases:
        text = text.replace(k, v)
    return text


ENGLISH = re.compile(r"[A-Za-z]{2,} [A-Za-z]{2,}")
# Lowercase words that are technical tokens, not prose.
TECHNICAL = {"errno", "kernel", "vertex", "fragment", "arm64", "mmap", "metallib", "toc"}
LITERAL = r'@"((?:[^"\\]|\\.)*)"'
CONTEXTS = [
    re.compile(r"NSLocalizedDescriptionKey\s*:\s*" + LITERAL),
    re.compile(r"\bFail\(\s*[A-Za-z_]+\s*,\s*" + LITERAL),
    re.compile(r"status\.text\s*=\s*[^;]*?" + LITERAL),
    re.compile(r"alertControllerWithTitle:\s*" + LITERAL),
    re.compile(r"\bmessage:\s*" + LITERAL),
    re.compile(r"actionWithTitle:\s*" + LITERAL),
    re.compile(r"\btitle\s*=\s*" + LITERAL),
    re.compile(r"content\.text\s*=\s*" + LITERAL),
    re.compile(r"\breport\.text\s*=\s*" + LITERAL),
]
# Whole files whose every literal is report or progress text shown on screen.
REPORT_FILES = [
    "platform/launcher/App/Diagnostics.m",
    "platform/launcher/App/CapturedShaderProbe.m",
    "platform/launcher/App/LocalShaderProbe.m",
    "platform/launcher/App/StartupActivityText.m",
    "platform/launcher/App/DiagnosticsViewController.m",
]
SKIP_LINE = re.compile(r"WKLog|NSLog|fprintf|TKLog|LogLine|forKey|pathComponent|ofType|systemImageNamed|hasPrefix|hasSuffix|"
                       r"newFunctionWithName|accessibilityIdentifier|@\"#include")
SOURCES = ["wolkaraforever/Shell", "wolkaraforever/WoW", "wolkaraforever/Voice", "wolkaraforever/Touch",
           "wolkaraforever/Input", "wolkaraforever/Controller"]


def main():
    exact, phrases = load_table()
    missing = []

    def consider(rel, number, literal):
        text = unescape(literal)
        if literal in IGNORE or not ENGLISH.search(text):
            return
        # Format conversions are not words.
        rest = translate(text, exact, phrases)
        rest = re.sub(r"%(\d+\$)?[-#0 +']*\d*(\.\d+)?(ll|l|h|z)?[@dDiuUxXoOfFeEgGcsSp]", " ", rest)
        rest = re.sub(r"\b[\w.-]+\.(log|txt|bin|metallib|json|zip|toc)\b", " ", rest)
        # Capitalised words and acronyms are names (CurseForge, Core API, Metal); what is
        # left untranslated is ordinary lowercase English.
        words = [w for w in re.findall(r"\b[a-z]{3,}\b", rest) if w not in TECHNICAL]
        if len(words) >= 2:
            missing.append(f"{rel}:{number}: {literal}")

    files = []
    for d in SOURCES:
        files += [p for p in (root / d).rglob("*.m") if "tests" not in p.parts and p.name != "SelfTest.m"]
    for path in files:
        rel = str(path.relative_to(root))
        skip = IGNORE_FILES_LINES.get(rel, ())
        for number, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            if number in skip or SKIP_LINE.search(line):
                continue
            for context in CONTEXTS:
                for m in context.finditer(line):
                    consider(rel, number, m.group(1))
    for rel in REPORT_FILES:
        path = root / rel
        if not path.exists():
            continue
        lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        skip = set(IGNORE_FILES_LINES.get(rel, ())) | function_lines(lines, IGNORE_FUNCTIONS.get(rel, ()))
        for number, line in enumerate(lines, 1):
            if number in skip or SKIP_LINE.search(line):
                continue
            for m in re.finditer(LITERAL, line):
                consider(rel, number, m.group(1))
    # NativeGuest.m startup steps.
    guest = root / "platform/runtime/NativeGuest.m"
    if guest.exists():
        for number, line in enumerate(guest.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            for m in re.finditer(r'startup_begin\("([^"]+)"', line):
                if translate(m.group(1), exact, phrases) == m.group(1):
                    missing.append(f"platform/runtime/NativeGuest.m:{number}: {m.group(1)}")
    seen = set()
    for line in missing:
        if line not in seen:
            seen.add(line)
            print(line)
    print(f"check_hardcoded: {len(seen)} untranslated", file=sys.stderr)
    return 1 if seen else 0


if __name__ == "__main__":
    sys.exit(main())
