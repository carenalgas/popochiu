---
weight: 5067
---

# Testing

Popochiu currently lacks automated test coverage, so no conventions have been established yet. This section will be updated as soon as testing practices are introduced.

## Runtime/editor boundary check

Run the boundary check from the project root:

```bash
python3 tools/check_engine_boundary.py
```

It scans `addons/popochiu/engine/` (and `addons/popochiu/shared/` when present) for editor paths, editor class identifiers and `PopochiuEditorHelper`. The allowlist is empty: any new violation must fail the check.
