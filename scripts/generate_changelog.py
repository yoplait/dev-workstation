#!/usr/bin/env python3
"""Build the changelog from main's commits and reachable release tags."""

import re
import subprocess
from collections import defaultdict
from pathlib import Path

TYPES = {
    "feat": "Features",
    "fix": "Fixes",
    "perf": "Performance",
    "refactor": "Refactors",
    "docs": "Documentation",
    "test": "Tests",
    "ci": "CI",
    "build": "Build",
    "chore": "Chores",
    "revert": "Reverts",
}
SUBJECT = re.compile(r"([a-z]+)(?:\(([^)]+)\))?(!)?: (.+)")
TAG = re.compile(r"v(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)")
ROOT = Path(__file__).resolve().parents[1]
REPO = "https://github.com/yoplait/dev-workstation"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def build():
    releases_by_day = defaultdict(list)
    commits_by_day = defaultdict(lambda: defaultdict(list))
    lines = [
        "# Changelog",
        "",
        "_Generated from Git history by `make changelog`. See [RELEASING.md](RELEASING.md)._",
        "",
        "## Releases (git tags)",
        "",
    ]
    tags = git("tag", "--merged", "HEAD", "--sort=-version:refname").splitlines()
    for tag in filter(TAG.fullmatch, tags):
        day = git("show", "-s", "--format=%cs", f"{tag}^{{commit}}")
        release = f"[`{tag}`]({REPO}/releases/tag/{tag})"
        releases_by_day[day].append(release)
        lines.append(f"- **{release}** — {day}")
    if not releases_by_day:
        lines.append("_No releases yet._")

    for entry in git("log", "--first-parent", "--reverse", "--format=%H%x09%cs%x09%s").splitlines():
        sha, day, subject = entry.split("\t", 2)
        if subject.startswith("chore(changelog):"):
            continue
        match = SUBJECT.fullmatch(subject)
        category = "Other changes"
        if match and match[1] in TYPES:
            kind, scope, breaking, description = match.groups()
            category = TYPES[kind]
            subject = f"{scope}: {description}" if scope else description
            if breaking:
                subject += " **(breaking)**"
        commits_by_day[day][category].append(f"- {subject} ([`{sha[:7]}`]({REPO}/commit/{sha}))")

    for day in sorted(commits_by_day.keys() | releases_by_day.keys(), reverse=True):
        lines.extend(["", f"## {day}"])
        if day in releases_by_day:
            lines.extend(["", "_Releases tagged on this date: " + ", ".join(releases_by_day[day]) + "_"])
        for category in (*TYPES.values(), "Other changes"):
            entries = commits_by_day[day].get(category)
            if entries:
                lines.extend(["", f"### {category}", *entries])
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    (ROOT / "CHANGELOG.md").write_text(build(), encoding="utf-8")
