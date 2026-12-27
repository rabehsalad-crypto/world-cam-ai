# World Cam AI

Android-first directory and map for publicly available webcams.

## Privacy by design
- No account, email address, phone number, password, or personal profile is requested.
- The app does not request location permission.
- Favorites are stored locally on the device.
- Only public webcam pages intentionally published by their providers are listed.
- The app opens each provider's public page; playback and availability are controlled by that provider.

## Current prototype
- Arabic interface.
- OpenStreetMap world map with sample public webcam locations.
- Search by camera name or country.
- Category filters and on-device favorites.
- Opens the provider's public webcam page in the browser.

## Build an Android APK
GitHub Actions builds a release APK on every push to `main`, or manually from the Actions tab.

The workflow generates the Android platform folder in a temporary Flutter project and copies only that folder into this repository, preserving the app's Dart source.

After a successful run, download the `world-cam-ai-apk` artifact from the workflow run.

## Map attribution
Map tiles are provided by OpenStreetMap contributors. Follow the tile usage policy:
https://operations.osmfoundation.org/policies/tiles/

## Important
This app does not scan networks, guess camera addresses, bypass passwords, or access private cameras. Listings must be public and authorized.
