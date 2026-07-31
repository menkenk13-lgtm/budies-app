---
name: Flutter web pub-cache repair
description: How to fix Matrix4/Vector3 "isn't a type" compile errors in Flutter web on Replit
---

**Rule:** If Flutter web compilation fails with `Error: 'Matrix4' isn't a type` or `'Vector3' isn't defined` in Flutter SDK files (nix store paths), the pub cache is corrupted — NOT a code issue.

**Why:** The nix-managed Flutter on Replit can have stale/corrupted transitive packages (especially `vector_math`, `async`) in `~/.pub-cache`. The SDK files import vector_math via Flutter, so corrupted cache makes the entire SDK fail to compile.

**How to apply:** Run `flutter pub get` in the workspace root. It re-downloads all packages into the pub cache. The error disappears on the next run without any code changes needed.
