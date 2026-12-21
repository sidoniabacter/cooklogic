# CookLogic app icon

The selected **Fresh Fridge** icon represents collecting ingredients before
finding recipes. Its green background and produce use CookLogic's kitchen
palette.

- `source/icon.svg` is the complete icon artwork.
- `source/foreground.svg` is the transparent Android adaptive-icon layer.
- `export/b-fresh-fridge.png` is the selected launcher image.
- `export/foreground.png` is the generated Android foreground layer.
- `tools/` contains the repeatable SVG-to-PNG export script.

## Regenerating icons

1. Edit `source/icon.svg` and `source/foreground.svg` together. Keep the
   foreground artwork centered within the adaptive-icon safe area.
2. Run `pwsh docs/assets/icon/tools/export_icon.ps1` from the repository root.
   The script uses Google Chrome in headless mode.
3. Run `flutter pub get` after changing package configuration, then
   `dart run flutter_launcher_icons` to regenerate the Android and web icons.

The launcher configuration lives in the root `pubspec.yaml`. Update its
adaptive background and web colors if the green icon background changes.
