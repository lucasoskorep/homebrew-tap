"""Update the tap formula for a newer stable upstream tag and emit its Actions output."""

import hashlib
import re
import sys
from pathlib import Path
from urllib.request import urlopen


SOURCE = "https://github.com/lucasoskorep/open-360-link/archive/refs/tags/"
VERSION = r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}"
RELEASE = re.compile(
    rf'^  url "{re.escape(SOURCE)}v({VERSION})\.tar\.gz"\n'
    r'^  sha256 "[0-9a-f]{64}"$',
    re.MULTILINE,
)


def update(tag):
    if not re.fullmatch(rf"v{VERSION}", tag):
        sys.exit(f"Unexpected stable release tag: {tag!r}")

    formula = Path("Formula/open-360-link.rb")
    text = formula.read_text()
    matches = list(RELEASE.finditer(text))
    if len(matches) != 1:
        sys.exit("Expected exactly one Open 360 Link source URL and checksum")
    current = matches[0]
    if tuple(map(int, tag[1:].split("."))) <= tuple(map(int, current[1].split("."))):
        print(f"Formula v{current[1]} already covers {tag}", file=sys.stderr)
        return

    url = f"{SOURCE}{tag}.tar.gz"
    with urlopen(url, timeout=60) as source:
        checksum = hashlib.file_digest(source, "sha256").hexdigest()
    replacement = f'  url "{url}"\n  sha256 "{checksum}"'
    formula.write_text(text[:current.start()] + replacement + text[current.end():])
    print(f"tag={tag}")


if __name__ == "__main__":
    update(sys.argv[1])
