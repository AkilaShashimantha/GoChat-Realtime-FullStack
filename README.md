### GoChat - Real-time Full-Stack Chat Application

<p align="center">
  <img src="go_chat_app/assets/logo.png" width="200" alt="App Logo">
</p>

GoChat is a professional-grade, real-time messaging application. It leverages the speed of Golang for the backend and the flexibility of Flutter for the mobile frontend.

# 🚀 Features
Real-time Messaging: Instant message delivery using WebSockets.

WhatsApp Style UI: Clean and intuitive user interface with message bubbles.

Message Alignment: Differentiates between sent (Right) and received (Left) messages.

Smart Deletion:

Delete for Me: Removes the message only from the local view.

Delete for Everyone: Synchronized deletion across all connected devices via the server.

Timestamps: Each message displays the exact time it was sent.

Concurrency: Backend handles multiple users simultaneously using Go Goroutines.

# 🛠️ Tech Stack
Frontend: Flutter (Dart)

Backend: Golang (Gorilla WebSocket)

State Management: StreamBuilder

Unique IDs: UUID (for message tracking and deletion)

# 📁 Project Structure
Plaintext

.
├── go_chat_backend/           # Golang Backend Source
│   ├── main.go                # WebSocket Hub & Connection Logic
│   └── go.mod                 # Go Dependencies
└── go_chat_app/               # Flutter Mobile App Source
    ├── lib/
    │   ├── models/            # ChatMessage Data Model
    │   ├── screens/           # UI Screens (Login, Chat)
    │   └── main.dart          # App Entry Point
    └── pubspec.yaml           # Flutter Dependencies & Assets
# ⚙️ Setup Instructions

1. Backend Setup (Golang)
Navigate to the backend folder:

```bash

cd go_chat_backend
```
Install dependencies:

```bash
go get github.com/gorilla/websocket
```

Run the server:

```bash
go run main.go
```
The server will start on localhost:8080.

2. Frontend Setup (Flutter)
Navigate to the flutter app folder:

```bash
cd go_chat_app
```
Update the IP Address: Open lib/screens/chat_screen.dart and replace the IP address in the WebSocketChannel.connect line with your machine's local IP:

```Dart

final _channel = WebSocketChannel.connect(
  Uri.parse('ws://YOUR_LOCAL_IP:8080/ws'),
);
```
Get packages:

```Bash
flutter pub get
```

Run the app:

```Bash
flutter run
```
