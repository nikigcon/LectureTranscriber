import Foundation

struct Config {
    static let deepgramAPIKey = "YOUR_DEEPGRAM_API_KEY_HERE"
    static let deepgramURL = "wss://api.deepgram.com/v1/listen?encoding=linear16&sample_rate=16000&channels=1&model=nova-2&punctuate=true&interim_results=true"
}
