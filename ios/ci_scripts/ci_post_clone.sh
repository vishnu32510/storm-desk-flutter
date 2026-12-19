#!/bin/sh

# Fail this script if any subcommand fails.
set -e

cd "$CI_PRIMARY_REPOSITORY_PATH"

# Install Flutter using git with pinned version from flutter-version.txt.
if [ -f "flutter-version.txt" ]; then
  FLUTTER_VERSION=$(tr -d '[:space:]' < flutter-version.txt)
  git clone https://github.com/flutter/flutter.git --depth 1 -b "$FLUTTER_VERSION" "$HOME/flutter"
else
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable "$HOME/flutter"
fi

export PATH="$PATH:$HOME/flutter/bin"

# Install Flutter artifacts for iOS.
flutter precache --ios

# Create .env file from Xcode Cloud environment variable (or fall back to .env.example).
if [ -n "$ENV_FILE" ]; then
  printf "%s" "$ENV_FILE" > .env
elif [ -f ".env.example" ]; then
  cp .env.example .env
else
  echo "ENV_FILE and .env.example are both missing" >&2
  exit 1
fi

# Install Flutter & SwiftPM dependencies.
flutter pub get

# Run CocoaPods only if an ios/Podfile is present.
if [ -f "ios/Podfile" ]; then
  HOMEBREW_NO_AUTO_UPDATE=1 brew install cocoapods
  cd ios && pod install
  cd "$CI_PRIMARY_REPOSITORY_PATH"
fi

# Debug check for CI artifacts.
echo "ENV_FILE bytes: $(wc -c < .env)"
test -s .env || { echo ".env empty" >&2; exit 1; }

exit 0
