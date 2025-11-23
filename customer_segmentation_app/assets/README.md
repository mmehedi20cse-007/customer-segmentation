# Customer Segmentation App - Assets Guide

## Directory Structure

```
assets/
├── images/          # App images, logos, illustrations
└── icons/           # Custom icons and graphics
```

## How to Add Assets

### 1. Add Images

Place your image files in `assets/images/`:

- logo.png - Main app logo
- splash.png - Splash screen image
- background.png - Background images
- etc.

### 2. Add Icons

Place your icon files in `assets/icons/`:

- app_icon.png (512x512 recommended)
- favicon.png (for web)

### 3. Use in Code

```dart
// Image example
Image.asset('assets/images/logo.png', width: 200)

// Icon example
Image.asset('assets/icons/app_icon.png', width: 64)
```

## Recommended Sizes

### App Icon

- Android: 512x512px (PNG)
- iOS: 1024x1024px (PNG)
- Web: 192x192px, 512x512px (PNG)

### Logo

- SVG format (scalable) or
- PNG at 2x resolution (e.g., 400x400 for 200x200 display)

## Web Favicon Setup

For web app, update `web/index.html`:

```html
<link rel="icon" type="image/png" href="favicon.png" />
```

And place your favicon in `web/` folder.

## Platform-Specific Icons

For native mobile apps, use `flutter_launcher_icons` package:

1. Add to pubspec.yaml:

```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1

flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/icons/app_icon.png"
  web:
    generate: true
    image_path: "assets/icons/app_icon.png"
```

2. Run:

```bash
flutter pub get
flutter pub run flutter_launcher_icons
```
