# Fonts Assets

This folder contains all font files for the ML Kit Vision app.

## Font Files

### Roboto Font Family
- Roboto-Regular.ttf - Regular weight (400)
- Roboto-Bold.ttf - Bold weight (700)

## Using Fonts in Flutter

Reference in pubspec.yaml (already configured):
\`\`\`yaml
fonts:
  - family: Roboto
    fonts:
      - asset: assets/fonts/Roboto-Regular.ttf
      - asset: assets/fonts/Roboto-Bold.ttf
        weight: 700
\`\`\`

## Usage in Code

\`\`\`dart
// Regular text
Text(
  'Hello',
  style: TextStyle(
    fontFamily: 'Roboto',
    fontSize: 16,
    fontWeight: FontWeight.normal,
  ),
)

// Bold text
Text(
  'Bold Text',
  style: TextStyle(
    fontFamily: 'Roboto',
    fontSize: 16,
    fontWeight: FontWeight.bold,
  ),
)
\`\`\`

## Downloading Fonts

If you need to add more weights/variants:
1. Visit Google Fonts: https://fonts.google.com
2. Download Roboto family
3. Extract and place .ttf files here
4. Update pubspec.yaml with new weights
