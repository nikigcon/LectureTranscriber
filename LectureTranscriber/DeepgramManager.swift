import Foundation
import AVFoundation
import Combine

class DeepgramManager: NSObject, ObservableObject {
    @Published var transcriptText: String = ""
    @Published var isRecording = false
    @Published var isConnected = false
    
    private var webSocketTask: URLSessionWebSocketTask?
    private var audioEngine: AVAudioEngine?
    private var inputNode: AVAudioInputNode?
    
    override init() {
        super.init()
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: [])
            try audioSession.setActive(true)
        } catch {
            print("Audio session setup failed: \(error)")
        }
    }
    
    func startRecording() {
        connectWebSocket()
        startAudioCapture()
        isRecording = true
    }
    
    func stopRecording() {
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        isRecording = false
        isConnected = false
    }
    
    private func connectWebSocket() {
        print("🔵 Attempting to connect to Deepgram...")
        
        var request = URLRequest(url: URL(string: Config.deepgramURL)!)
        request.setValue("Token \(Config.deepgramAPIKey)", forHTTPHeaderField: "Authorization")
        
        let session = URLSession(configuration: .default)
        webSocketTask = session.webSocketTask(with: request)
        webSocketTask?.resume()
        
        print("🟢 WebSocket task started")
        isConnected = true
        
        receiveMessage()
    }
    
    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .success(let message):
                print("✅ Received WebSocket message")
                switch message {
                case .string(let text):
                    print("📥 Text message: \(text)")
                    self?.handleTranscript(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        print("📥 Data message: \(text)")
                        self?.handleTranscript(text)
                    }
                @unknown default:
                    print("⚠️ Unknown message type")
                    break
                }
                self?.receiveMessage() // Continue receiving
            case .failure(let error):
                print("❌ WebSocket receive error: \(error)")
                print("❌ Error description: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self?.isConnected = false
                }
            }
        }
    }
    
    private func handleTranscript(_ jsonString: String) {
        print("📥 Received message: \(jsonString)")
        guard let data = jsonString.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let channel = json["channel"] as? [String: Any],
              let alternatives = channel["alternatives"] as? [[String: Any]],
              let transcript = alternatives.first?["transcript"] as? String,
              !transcript.isEmpty else {
            return
        }
        
        let isFinal = json["is_final"] as? Bool ?? false
        
        DispatchQueue.main.async { [weak self] in
            if isFinal {
                self?.transcriptText += transcript + " "
            }
        }
    }
    
    private func startAudioCapture() {
        audioEngine = AVAudioEngine()
        inputNode = audioEngine?.inputNode
        
        let recordingFormat = inputNode?.outputFormat(forBus: 0)
        
        let targetFormat = AVAudioFormat(commonFormat: .pcmFormatInt16,
                                         sampleRate: 16000,
                                         channels: 1,
                                         interleaved: true)
        
        guard let converter = AVAudioConverter(from: recordingFormat!, to: targetFormat!) else {
            print("Failed to create audio converter")
            return
        }
        
        inputNode?.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, time in
            let capacity = AVAudioFrameCount((Double(buffer.frameLength) * targetFormat!.sampleRate) / buffer.format.sampleRate)
            guard let convertedBuffer = AVAudioPCMBuffer(pcmFormat: targetFormat!, frameCapacity: capacity) else {
                return
            }
            
            var error: NSError?
            let inputBlock: AVAudioConverterInputBlock = { inNumPackets, outStatus in
                outStatus.pointee = .haveData
                return buffer
            }
            
            converter.convert(to: convertedBuffer, error: &error, withInputFrom: inputBlock)
            
            if let error = error {
                print("Conversion error: \(error)")
                return
            }
            
            self?.sendAudioData(convertedBuffer)
        }
        
        do {
            try audioEngine?.start()
        } catch {
            print("Audio engine start failed: \(error)")
        }
    }
    
    private func sendAudioData(_ buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.int16ChannelData else {
            print("❌ No channel data")
            return
        }
        
        let channelDataPointer = channelData.pointee
        let audioData = Data(bytes: channelDataPointer, count: Int(buffer.frameLength * 2))
        
        print("🎤 Sending audio: \(audioData.count) bytes") 
        
        let message = URLSessionWebSocketTask.Message.data(audioData)
        webSocketTask?.send(message) { error in
            if let error = error {
                print("WebSocket send error: \(error)")
            }
        }
    }
}
