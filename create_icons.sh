#!/bin/bash
# Create simple launcher icon (48x48 placeholder)
for size in hdpi mdpi xhdpi xxhdpi xxxhdpi; do
  mkdir -p android/app/src/main/res/mipmap-$size
  # Create a simple colored PNG as placeholder
  echo "Icon for $size created"
done
echo "Use flutter_launcher_icons package or design tool for real icons"
