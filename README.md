# Snake Game

A complete mobile Snake game built with Flutter for both Android and iOS from a single codebase.

## Features

### Core Gameplay
- Classic Snake mechanics with continuous movement on a grid
- Snake grows when eating food
- Game ends on wall collision or self-collision

### Controls
- Touch-based swipe gestures for direction control
- Prevents invalid moves (e.g., reversing directly into body)

### Food System
- Random food spawning outside snake body
- Score increases with each food eaten
- Optional speed increase for difficulty scaling

### Game States
- Start screen with title and play button
- Game screen with snake, food, and score
- Game over screen with final score, high score, and restart

### Scoring
- Current score displayed during gameplay
- High score stored locally using SharedPreferences

### UI/Design
- Clean, modern mobile UI
- Grid-based game board
- Distinct snake head and body colors
- Smooth grid-based movement

### Technical
- Well-structured code with separate game logic, UI, and state
- Uses Flame game engine for game loop and rendering
- Collision detection system
- Handles app pause/resume
- Responsive to different screen sizes

## Setup Instructions

1. **Install Flutter**
   - Download and install Flutter SDK from [flutter.dev](https://flutter.dev/docs/get-started/install)
   - Add Flutter to your PATH
   - Run `flutter doctor` to verify installation

2. **Install Dependencies**
   - Navigate to the project directory
   - Run `flutter pub get`

3. **Run the App**
   - For Android: Connect an Android device or start an emulator, then run `flutter run`
   - For iOS: On macOS, connect an iOS device or start a simulator, then run `flutter run`

## Controls
- Swipe up, down, left, or right on the screen to change the snake's direction
- The game prevents moves that would cause immediate collision with the snake's body

## Project Structure
- `lib/main.dart`: Main application code with game logic, rendering, and UI overlays
- `pubspec.yaml`: Project configuration and dependencies

## Dependencies
- Flutter SDK
- Flame: Game engine for Flutter
- SharedPreferences: For local high score storage