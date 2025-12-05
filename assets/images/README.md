# Images Assets

This folder contains all image assets for the ML Kit Vision app.

## Image Files Structure

### Icons & Logos
- logo.svg - Application main logo
- ocr_icon.svg - Text Recognition icon
- selfie_icon.svg - Selfie Segmentation icon
- history_icon.svg - History icon
- settings_icon.svg - Settings icon

### Placeholder Images
- placeholder.png - Default placeholder image
- avatar.png - Default user avatar

## Adding Images

1. Place PNG, JPG, or SVG files in this directory
2. Update the pubspec.yaml if adding new asset paths
3. Reference images in code:
   \`\`\`dart
   Image.asset('assets/images/filename.ext')
   \`\`\`

## Image Optimization
- Use SVG for icons (scalable, lightweight)
- Compress PNG/JPG files (use TinyPNG)
- Keep images under 1MB for performance
