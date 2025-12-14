# AR Lecture Transcriber

Real-time lecture transcription with AR display using Deepgram's streaming API and Apple's ARKit.

## Features

- ✅ Real-time speech-to-text transcription with ~500ms latency
- ✅ Spatial AR text display positioned as subtitles
- ✅ Dark background for improved readability
- ✅ Save and export transcripts via iOS share sheet
- ✅ Session management with Save & Clear function

## Technologies

- **Swift & SwiftUI** - iOS app development
- **ARKit & RealityKit** - Augmented reality rendering
- **Deepgram API** - Streaming speech recognition via WebSocket
- **AVFoundation** - Audio capture and processing

## Setup

1. Clone the repository
```bash
git clone https://github.com/nikigcon/LectureTranscriber.git
cd LectureTranscriber
```

2. Create `Config.swift` in `LectureTranscriber/` folder (see `Config.example.swift`):
```swift
import Foundation

struct Config {
    static let deepgramAPIKey = "YOUR_DEEPGRAM_API_KEY"
    static let deepgramURL = "wss://api.deepgram.com/v1/listen?encoding=linear16&sample_rate=16000&channels=1&model=nova-2&punctuate=true&interim_results=true"
}
```

3. Get Deepgram API key from https://console.deepgram.com/
4. Open `LectureTranscriber.xcodeproj` in Xcode
5. Build and run on iPhone (simulator not supported - requires real device)

## Requirements

- iOS 17.0+
- Xcode 15.0+
- iPhone with ARKit support (iPhone with A12+ chip)
- Deepgram API account (free tier: $200 credit)

## Usage

1. Tap "Start Recording" to begin transcription
2. Speak clearly - text appears in AR view in real-time
3. Tap red stop button when finished
4. View transcript in "Recent Transcript" section
5. Tap "Save & Clear" to export transcript and start new session

## Architecture

- `ContentView.swift` - Main UI, navigation, and session management
- `DeepgramManager.swift` - WebSocket audio streaming and real-time transcription
- `ARTranscriptView.swift` - RealityKit 3D text rendering with background
- `Config.swift` - API configuration (not tracked in git)

## Technical Details

- Audio captured at 16kHz mono via AVAudioEngine
- Converted to linear16 PCM format for Deepgram
- WebSocket streaming for <600ms end-to-end latency
- AR text positioned 1.5m ahead, 0.6m below eye level
- Text with dark semi-transparent background for readability
- Export via native iOS share sheet to Files, iCloud, Messages, etc.

## Author

Nicole Contreras - Northeastern University

## License

MIT
