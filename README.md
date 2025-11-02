# Flutter AI Chat with Voice

A professional Flutter application implementing AI chat with voice input/output capabilities, built using the BLoC (Business Logic Component) pattern with clean architecture.

## Features

- AI-powered chat interface (supports OpenAI, Anthropic Claude, etc.)
- Voice input using Speech-to-Text
- Text-to-Speech for AI responses
- Local chat history persistence
- Clean, modern UI with Material Design 3
- Clean Architecture with BLoC pattern
- Responsive design

## Architecture

This project follows Clean Architecture principles with BLoC state management:

```
lib/
├── domain/          # Business logic & entities
├── data/            # Data sources & repositories
├── presentation/    # UI & BLoCs
├── core/            # Utilities, constants, services
└── injection_container.dart
```

### Layer Responsibilities

- **Domain Layer**: Pure business logic, entities, repository interfaces, use cases
- **Data Layer**: Repository implementations, data sources (local/remote), models
- **Presentation Layer**: UI components, BLoC state management
- **Core Layer**: Shared utilities, constants, services, error handling

## Setup Instructions

### 1. Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- API Key from your preferred AI provider (OpenAI, Anthropic, etc.)

### 2. Installation

```bash
# Clone the repository
git clone <your-repo-url>
cd flutter_ai_chat_voice

# Install dependencies
flutter pub get
```

### 3. Configure API

Edit `lib/core/constants/api_constants.dart`:

```dart
// For OpenAI
static const String baseUrl = 'https://api.openai.com/v1';
static const String apiKey = 'YOUR_OPENAI_API_KEY';

// For Anthropic Claude
// static const String baseUrl = 'https://api.anthropic.com/v1';
// static const String apiKey = 'YOUR_ANTHROPIC_API_KEY';
```

### 4. Platform-Specific Setup

#### Android

Add permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.BLUETOOTH"/>
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN"/>
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
```

Update `android/app/build.gradle`:

```gradle
android {
    compileSdkVersion 33
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 33
    }
}
```

#### iOS

Add permissions to `ios/Runner/Info.plist`:

```xml
<key>NSSpeechRecognitionUsageDescription</key>
<string>This app needs speech recognition for voice input</string>
<key>NSMicrophoneUsageDescription</key>
<string>This app needs microphone access for voice input</string>
```

Update `ios/Podfile`:

```ruby
platform :ios, '12.0'
```

### 5. Run the App

```bash
flutter run
```

## Usage

### Sending Messages

1. **Text Input**: Type your message in the text field and press send
2. **Voice Input**: Long press the microphone button and speak

### Hearing AI Responses

Click the speaker icon 🔊 next to any AI message to hear it spoken aloud

### Chat History

- Messages are automatically saved locally
- Clear history using the delete button in the app bar

## API Integration

### Switching AI Providers

#### OpenAI

In `lib/data/datasources/remote/ai_remote_datasource.dart`:

```dart
final requestBody = {
  'model': 'gpt-3.5-turbo', // or 'gpt-4'
  'messages': messages,
  'temperature': 0.7,
  'max_tokens': 1000,
};

return AiResponseModel.fromJson(response.data);
```

#### Anthropic Claude

```dart
final requestBody = {
  'model': 'claude-3-sonnet-20240229',
  'max_tokens': 1024,
  'messages': messages,
};

return AiResponseModel.fromAnthropicJson(response.data);
```

Update headers in `api_constants.dart`:

```dart
// For Anthropic
static Map<String, String> get headers => {
  'Content-Type': 'application/json',
  'x-api-key': apiKey,
  'anthropic-version': '2023-06-01',
};
```

## Key Components

### BLoCs

- **ChatBloc**: Manages chat state, message sending, history
- **VoiceBloc**: Manages voice recording and text-to-speech

### Use Cases

- **SendMessageUseCase**: Sends messages to AI
- **GetChatHistoryUseCase**: Retrieves saved messages
- **RecordVoiceUseCase**: Handles voice input
- **SpeakTextUseCase**: Handles text-to-speech

### Services

- **SpeechToTextService**: Converts speech to text
- **TextToSpeechService**: Converts text to speech
- **DioClient**: HTTP client wrapper

## Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

## Project Structure Details

```
lib/
├── main.dart                           # App entry point
├── injection_container.dart            # Dependency injection setup
│
├── app/
│   └── app.dart                        # Main app widget
│
├── core/
│   ├── constants/
│   │   ├── api_constants.dart         # API configuration
│   │   └── app_constants.dart         # App-wide constants
│   ├── error/
│   │   ├── exceptions.dart            # Custom exceptions
│   │   └── failures.dart              # Failure classes
│   ├── network/
│   │   └── dio_client.dart            # HTTP client
│   └── services/
│       ├── speech_to_text_service.dart
│       └── text_to_speech_service.dart
│
├── domain/
│   ├── entities/
│   │   └── chat_message.dart         # Business entities
│   ├── repositories/
│   │   └── chat_repository.dart      # Repository interfaces
│   └── usecases/
│       ├── send_message_usecase.dart
│       ├── get_chat_history_usecase.dart
│       ├── record_voice_usecase.dart
│       └── speak_text_usecase.dart
│
├── data/
│   ├── models/
│   │   ├── chat_message_model.dart   # Data models
│   │   └── ai_response_model.dart
│   ├── datasources/
│   │   ├── local/
│   │   │   └── chat_local_datasource.dart
│   │   └── remote/
│   │       └── ai_remote_datasource.dart
│   └── repositories/
│       └── chat_repository_impl.dart  # Repository implementations
│
└── presentation/
    ├── blocs/
    │   ├── chat/
    │   │   ├── chat_bloc.dart
    │   │   ├── chat_event.dart
    │   │   └── chat_state.dart
    │   └── voice/
    │       ├── voice_bloc.dart
    │       ├── voice_event.dart
    │       └── voice_state.dart
    ├── pages/
    │   └── chat/
    │       └── chat_page.dart         # Main chat screen
    └── widgets/
        ├── chat/
        │   ├── chat_message_item.dart
        │   └── chat_input_field.dart
        └── common/
            └── loading_indicator.dart
```

## Dependencies

### Core Dependencies
- `flutter_bloc` - State management
- `equatable` - Value equality
- `dio` - HTTP client
- `dartz` - Functional programming
- `get_it` - Dependency injection

### Feature Dependencies
- `speech_to_text` - Voice input
- `flutter_tts` - Text-to-speech
- `shared_preferences` - Local storage
- `uuid` - Unique identifiers
- `intl` - Internationalization

## Troubleshooting

### Speech Recognition Issues

- Ensure microphone permissions are granted
- Check device language settings match app language
- Test on physical device (emulators may have limited support)

### API Connection Issues

- Verify API key is correct
- Check network connectivity
- Review API endpoint URLs
- Check API rate limits

### Build Issues

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

## Contributing

1. Fork the repository
2. Create your feature branch
3. Follow the existing architecture patterns
4. Write tests for new features
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For issues and questions, please open an issue on GitHub.