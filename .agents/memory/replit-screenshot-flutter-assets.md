---
name: Replit screenshot vs Flutter assets
description: Why Flutter asset images appear missing in Replit screenshots but work in the live preview
---

**Rule:** Do not treat a dark/blank asset area in a Replit app screenshot as evidence the image files or paths are broken.

**Why:** The screenshot tool captures the very first rendered frame. Flutter web loads assets asynchronously after the widget tree paints. `Image.asset` with an `errorBuilder` silently falls back on the first frame. The live preview pane (which persists across frames) shows all images correctly.

**How to apply:** Trust `flutter analyze` (no errors) and the running workflow log (`lib/main.dart is being served at ...`) as the green-light signal. Only investigate asset paths if `flutter analyze` reports errors or the user sees blank images in the live preview pane.
