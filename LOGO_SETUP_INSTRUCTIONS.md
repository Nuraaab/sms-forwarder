# ATS BINGO Logo Setup Instructions

## Overview
To use the ATS BINGO logo as your app icon, you need to replace the existing launcher icons in the Android app.

## Logo Requirements
Based on the ATS BINGO design (white text "ATS BINGO" with lime green line on dark blue background), you'll need to create icon images in the following sizes:

### Required Icon Sizes:
- **mipmap-mdpi**: 48x48 pixels
- **mipmap-hdpi**: 72x72 pixels  
- **mipmap-xhdpi**: 96x96 pixels
- **mipmap-xxhdpi**: 144x144 pixels
- **mipmap-xxxhdpi**: 192x192 pixels

## Steps to Add Logo:

### Option 1: Using Online Icon Generator (Recommended)
1. Go to https://www.appicon.co/ or https://icon.kitchen/
2. Upload your ATS BINGO logo image (PNG format, at least 1024x1024 pixels)
3. Generate Android icons
4. Download the generated icons
5. Replace the files in these folders:
   - `android/app/src/main/res/mipmap-mdpi/ic_launcher.png`
   - `android/app/src/main/res/mipmap-hdpi/ic_launcher.png`
   - `android/app/src/main/res/mipmap-xhdpi/ic_launcher.png`
   - `android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png`
   - `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png`

### Option 2: Manual Creation
1. Create your ATS BINGO logo in a graphics editor (Photoshop, GIMP, Canva, etc.)
2. Design should match: Dark blue background, white "ATS BINGO" text, lime green line
3. Export as PNG files in the required sizes
4. Replace the ic_launcher.png files in each mipmap folder

### Option 3: Using Flutter Launcher Icons Package
1. Add to `pubspec.yaml`:
   ```yaml
   dev_dependencies:
     flutter_launcher_icons: ^0.13.1
   ```

2. Add configuration:
   ```yaml
   flutter_launcher_icons:
     android: true
     image_path: "assets/icon/ats_bingo_logo.png"  # Your logo file
   ```

3. Run:
   ```bash
   flutter pub get
   flutter pub run flutter_launcher_icons
   ```

## Quick Setup (If you have the logo file ready):
1. Place your logo file (e.g., `ats_bingo_logo.png`) in the project root
2. I'll help you set up the Flutter Launcher Icons package to automatically generate all sizes

## Current Status:
- ✅ App name updated to "ATS BINGO" in AndroidManifest.xml
- ⏳ Waiting for logo image file to generate icons

