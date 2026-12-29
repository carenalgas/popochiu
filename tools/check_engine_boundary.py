#!/usr/bin/env python3
"""Fail when runtime scripts reference editor-only code or paths."""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCAN_FOLDERS = (
    Path("addons/popochiu/engine"),
    Path("addons/popochiu/shared"),
)
FORBIDDEN_IDENTIFIERS = (
    "PopochiuEditorHelper",
    "EditorInterface",
    "EditorSettings",
    "EditorUndoRedoManager",
)
FORBIDDEN_PATHS = ("res://addons/popochiu/editor/",)
# Known violations; remove entries as the corresponding phases fix them.
ALLOWLIST = {
    "addons/popochiu/engine/objects/character/popochiu_character.gd": {
        "PopochiuEditorHelper",
    },
    "addons/popochiu/engine/objects/clickable/popochiu_clickable.gd": {
        "PopochiuEditorHelper",
    },
    "addons/popochiu/engine/objects/region/popochiu_region.gd": {
        "PopochiuEditorHelper",
    },
    "addons/popochiu/engine/objects/transition_layer/popochiu_transition_layer.gd": {
        "PopochiuEditorHelper",
    },
    "addons/popochiu/engine/objects/walkable_area/popochiu_walkable_area.gd": {
        "PopochiuEditorHelper",
    },
}


def strip_comment(line: str) -> str:
    """Return the code part of a GDScript line, ignoring # inside strings."""
    quote = ""
    escaped = False
    for index, character in enumerate(line):
        if escaped:
            escaped = False
            continue
        if quote:
            if character == "\\":
                escaped = True
            elif character == quote:
                quote = ""
            continue
        if character in ('"', "'"):
            quote = character
        elif character == "#":
            return line[:index]
    return line


def scan_file(path: Path, violations: list[str], seen_allowlist: set[tuple[str, str]]) -> None:
    relative_path = path.relative_to(ROOT).as_posix()
    allowed_tokens = ALLOWLIST.get(relative_path, set())
    lines = path.read_text(encoding="utf-8").splitlines()

    for line_number, line in enumerate(lines, start=1):
        code = strip_comment(line)
        if not code.strip():
            continue

        for token in FORBIDDEN_IDENTIFIERS:
            if token not in code:
                continue
            if token in allowed_tokens:
                seen_allowlist.add((relative_path, token))
            else:
                violations.append(
                    f"{relative_path}:{line_number}: forbidden editor identifier '{token}'"
                )

        for forbidden_path in FORBIDDEN_PATHS:
            if forbidden_path in code:
                violations.append(
                    f"{relative_path}:{line_number}: forbidden editor path '{forbidden_path}'"
                )


def main() -> int:
    violations: list[str] = []
    seen_allowlist: set[tuple[str, str]] = set()

    for folder in SCAN_FOLDERS:
        folder_path = ROOT / folder
        if not folder_path.is_dir():
            continue
        for script_path in sorted(folder_path.rglob("*.gd")):
            scan_file(script_path, violations, seen_allowlist)

    for allowlisted_path, allowed_tokens in ALLOWLIST.items():
        for token in sorted(allowed_tokens):
            if (allowlisted_path, token) not in seen_allowlist:
                violations.append(
                    f"Allowlist entry no longer needed: {allowlisted_path} ({token})"
                )

    if not violations:
        print("Engine boundary OK: no runtime script references editor code.")
        return 0

    for violation in violations:
        print(violation, file=sys.stderr)
    print(f"Engine boundary failed with {len(violations)} violation(s).", file=sys.stderr)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
