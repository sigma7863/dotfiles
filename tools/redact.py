#!/usr/bin/env python3
"""Copy a text file, replacing secret-looking values with a placeholder.

Used by export.sh so real keys never enter the dotfiles repo.
Covers shell assignments (export FOO_API_KEY="..."), YAML-style
`token: value` pairs, and common token shapes.
"""
import re
import sys

PLACEHOLDER = "REDACTED_SET_LOCALLY"

PATTERNS = [
    # export KEY="value" / KEY=value  (value = quoted or bare)
    (
        re.compile(
            r"(?i)\b([A-Za-z0-9_]*(?:TOKEN|SECRET|PASSWORD|PASSWD|API[_-]?KEY|PRIVATE[_-]?KEY|CREDENTIAL)[A-Za-z0-9_]*\s*=\s*)"
            r"(\"[^\"]*\"|'[^']*'|[^\s;#]+)"
        ),
        r'\1"' + PLACEHOLDER + '"',
    ),
    # YAML: token: value
    (
        re.compile(
            r"(?im)^(\s*[A-Za-z0-9_-]*(?:token|secret|password|api[_-]?key)[A-Za-z0-9_-]*\s*:\s*).+$"
        ),
        r"\1" + PLACEHOLDER,
    ),
    # JSON: "api_key": "value" / "X-API-Key": "value"
    (
        re.compile(
            r"(?i)(\"[^\"]*(?:token|secret|password|passwd|api[_-]?key|credential)[^\"]*\"\s*:\s*)\"[^\"]*\""
        ),
        r'\1"' + PLACEHOLDER + '"',
    ),
    # Email addresses (e.g. gitconfig user.email) -> placeholder for public repos
    (
        re.compile(r"[\w.+\-]+@[\w\-]+\.[\w.]{2,}"),
        "you@example.com",
    ),
    # Known token shapes anywhere
    (re.compile(r"ghp_[A-Za-z0-9]{20,}"), PLACEHOLDER),
    (re.compile(r"github_pat_[A-Za-z0-9_]{20,}"), PLACEHOLDER),
    (re.compile(r"sk-[A-Za-z0-9_\-]{16,}"), PLACEHOLDER),
    (re.compile(r"AKIA[0-9A-Z]{16}"), PLACEHOLDER),
]


def redact(text: str) -> str:
    for pat, repl in PATTERNS:
        text = pat.sub(repl, text)
    return text


def main() -> None:
    if len(sys.argv) != 3:
        print(f"usage: {sys.argv[0]} INPUT OUTPUT", file=sys.stderr)
        sys.exit(2)
    src, dst = sys.argv[1], sys.argv[2]
    with open(src, encoding="utf-8", errors="ignore") as f:
        out = redact(f.read())
    with open(dst, "w", encoding="utf-8") as f:
        f.write(out)


if __name__ == "__main__":
    main()
