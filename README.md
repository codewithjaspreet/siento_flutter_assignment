# AI Voice Chat App

A Flutter-based voice assistant that converts speech to text, gets AI responses from Gemini API, and speaks them back using TTS.

## Tech Stack

**Architecture**: BLoC Pattern (flutter_bloc)  
**State Management**: flutter_bloc + Equatable  
**Voice Input**: speech_to_text  
**Voice Output**: flutter_tts  
**Audio Playback**: audioplayers  
**AI Integration**: Gemini 2.5 Flash API  
**Local Storage**: shared_preferences  
**UI**: Material 3 Design

## Key Features

- 🎤 Real-time speech recognition
- 🤖 AI-powered responses via Gemini API
- 🔊 Text-to-speech with pause/resume controls
- 💾 Persistent chat history
- 🌓 Dark/Light theme toggle
- 📱 Responsive Material 3 UI

## Project Structure
```
lib/
├── core/
│   ├── theme/           # App theming
│   ├── utils/           # Utilities & preferences
│   └── widgets/         # Reusable widgets
└── features/
    └── chat/
        ├── data/        # Repository & models
        ├── domain/      # Business logic
        └── presentation/
            ├── bloc/    # BLoC state management
            └── widgets/ # UI components
```

## Setup & Run

1. **Clone & Install**
```bash
   git clone <repo-url>
   cd <project-folder>
   flutter pub get
```

2. **Add Gemini API Key**
    - Open `lib/features/chat/data/repositories/chat_repository.dart`
    - Replace API key with your own from [Google AI Studio](https://aistudio.google.com/app/apikey)

3. **Run**
```bash
   flutter run
```

## Dependencies
```yaml
flutter_bloc: ^8.1.3
equatable: ^2.0.5
speech_to_text: ^6.3.0
flutter_tts: ^3.8.3
audioplayers: ^5.2.1
http: ^1.1.0
shared_preferences: ^2.2.2
uuid: ^4.2.1
```

## Usage

1. Tap the **microphone button** to start speaking
2. Tap again to **stop** and process your speech
3. AI responds with text and **speaks automatically**
4. Use **pause/resume/stop** buttons to control audio playback
5. View chat **history** and toggle **themes** from the top bar

---

**Note**: Requires microphone permissions on first launch.