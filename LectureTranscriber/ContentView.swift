import SwiftUI

struct ContentView: View {
    @StateObject private var deepgramManager = DeepgramManager()
    @State private var showingAR = false
    
    @State private var showingShareSheet = false
    @State private var shareItems: [Any] = []
    
    var body: some View {
        ZStack {
            if showingAR {
                // AR View with transcript
                ARTranscriptView(transcriptText: $deepgramManager.transcriptText)
                    .edgesIgnoringSafeArea(.all)
                
                // Overlay controls at bottom
                VStack {
                    Spacer()
                    
                    HStack {
                        Button(action: {
                            deepgramManager.stopRecording()
                            showingAR = false
                        }) {
                            Image(systemName: "stop.circle.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.red)
                        }
                        .padding()
                    }
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    .padding()
                }
            } else {
                // Start screen
                VStack(spacing: 30) {
                    Text("Lecture Transcriber")
                        .font(.largeTitle)
                        .bold()
                    
                    Text("Real-time AR Transcription")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    // Blue recording button
                    Button(action: {
                        print("🔵 Start Recording tapped!")
                        deepgramManager.startRecording()
                        showingAR = true
                    }) {
                        VStack {
                            Image(systemName: "mic.circle.fill")
                                .font(.system(size: 80))
                            Text("Start Recording")
                                .font(.title2)
                                .bold()
                        }
                        .padding(40)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(20)
                    }
                    
                    // Green test button
                    Button(action: {
                        print("🟢 Test button tapped!")
                        deepgramManager.transcriptText = "This is a test. The quick brown fox jumps over the lazy dog. Testing the AR display."
                        showingAR = true
                    }) {
                        VStack {
                            Image(systemName: "text.bubble.fill")
                                .font(.system(size: 60))
                            Text("Test AR Display")
                                .font(.title3)
                                .bold()
                        }
                        .padding(30)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(20)
                    }
                    
                    Spacer()
                    
                    if !deepgramManager.transcriptText.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Recent Transcript:")
                                    .font(.headline)
                                
                                Spacer()
                                
                                Button(action: {
                                    // Save transcript
                                    saveTranscript(deepgramManager.transcriptText)
                                    // Clear for next session
                                    deepgramManager.transcriptText = ""
                                }) {
                                    HStack {
                                        Image(systemName: "square.and.arrow.down")
                                        Text("Save & Clear")
                                    }
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                                }
                            }
                            
                            ScrollView {
                                Text(deepgramManager.transcriptText)
                                    .padding()
                            }
                            .frame(maxHeight: 200)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(10)
                        }
                        .padding()
                    }
                }
                .padding()
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(items: shareItems)
        }
    }
    
    func saveTranscript(_ text: String) {
        let timestamp = Date().formatted(date: .abbreviated, time: .shortened)
        let filename = "Transcript_\(timestamp).txt"
        
        // Create file content
        let content = """
        Lecture Transcript
        Date: \(timestamp)
        
        \(text)
        """
        
        // Create temporary file
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        
        do {
            try content.write(to: tempURL, atomically: true, encoding: .utf8)
            print("✅ Transcript ready to share: \(tempURL)")
            
            // Show share sheet
            shareItems = [tempURL]
            showingShareSheet = true
            
        } catch {
            print("❌ Error creating transcript: \(error)")
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    ContentView()
}
