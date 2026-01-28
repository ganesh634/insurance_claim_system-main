#!/bin/bash
# Clone Flutter into a temp directory
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

# Run the build
flutter build web --release