# Tennis 2D - Side View Multiplayer

A competitive 2D side-view tennis game built with Flutter (Flame) and Node.js.

PROJECT NYA MASIH BANYAK ERROR / BUG (PROJECT SEADANYA)

## Features

- **Side-View Gameplay**: Realistic gravitational physics and trajectories.
- **Manual Serving**: Interactive toss and strike mechanic.
- **1-Bounce Rules**: Standard tennis scoring logic.
- **AI Dummy Bot**: Play against a bot when alone.
- **Responsive UI**: Adaptive canvas 16:9 ratio.

## Project Structure

- `/tennis_game_server`: Node.js WebSocket server.
- `/tennis_game_client`: Flutter/Flame client application.

---

## Getting Started

### 1. Prerequisites

- [Node.js](https://nodejs.org/) (v16+)
- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Git](https://git-scm.com/)

### 2. Setting Up the Server

1. Navigate to the server directory:
   ```bash
   cd tennis_game_server
   ```
2. Install dependencies:
   ```bash
   npm install
   ```
3. Start the development server (with Nodemon):
   ```bash
   npm run dev
   ```
   _The server will run on `http://localhost:3000`._

### 3. Setting Up the Client

1. Navigate to the client directory:
   ```bash
   cd tennis_game_client
   ```
2. Get Flutter packages:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   # For Linux
   flutter run -d linux
   # For Windows
   flutter run -d windows
   # For Web
   flutter run -d chrome
   ```

---

## Controls

- **A / Left Arrow**: Move Left
- **D / Right Arrow**: Move Right
- **J**: Hit / Serve Toss
- **K**: Smash
- **L**: Dash

## Deployment

- **Server**: Deploy the Node.js app to platforms like Railway, Render, or Heroku.
- **Client**: Build for your target platform using `flutter build`.
