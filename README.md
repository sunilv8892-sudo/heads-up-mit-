# Heads Up Camera Game

A Flutter app that records your reactions during a Heads Up-style game using the front camera.

## Features

- 🎥 Front camera video recording during gameplay
- ⏱️ 30-second timer synchronized with recording
- 💾 Automatic video saving to device storage
- 🎬 Built-in video player to review your reactions
- 🔒 Proper permission handling for camera and microphone
- 📱 Portrait-locked orientation for optimal gameplay

## How It Works

1. **Permissions**: The app requests camera and microphone permissions on startup
2. **Game Start**: Tap "Start Game" to begin recording from the front camera
3. **Gameplay**: Act out the displayed word while being recorded
4. **Auto-Stop**: Recording stops automatically when the 30-second timer ends
5. **Save & Review**: Video is saved locally, and you can watch it immediately

## Setup

1. Ensure you have Flutter installed
2. Run `flutter pub get` to install dependencies
3. Run `flutter run` on a physical device (camera required)

## Dependencies

- `camera`: For camera access and video recording
- `path_provider`: For file storage location
- `permission_handler`: For runtime permissions
- `video_player`: For video playback

## Privacy Note

This app records video locally on your device only. No data is uploaded or shared automatically. Always respect privacy when recording others.
