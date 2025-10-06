import SwiftUI
import UIKit
import SwiftSoup

struct ChatMessage: Identifiable {
    let id = UUID()
    let content: String
    let isUser: Bool
}

struct ChatView: View {
    @State private var messageText: String = ""
    @State private var chatMessages: [ChatMessage] = []
    @State private var availableModels: [String] = []
    @State private var selectedModel: String = "Loading models..."
    @State private var showShareSheet = false

    var username: String?

    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)

            VStack(spacing: 0) { // Use 0 spacing and manage with padding
                if let username = username {
                    Text("Welcome, \(username)!")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.top, 60) // Initial top padding
                }

                Image("companylogoicon")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 317)
                    .padding(.top, -35) // Padding below welcome message

                VStack {
                    // Model picker
                    CustomWheelPicker(models: availableModels, selectedModel: $selectedModel)
                        .frame(height: 90, alignment: .center) // Set height to show ~3 rows
                        .frame(maxWidth: .infinity) // Make it as wide as the input box
                        .background(Color.black) // Set background to black
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.white, lineWidth: 1)
                        )
                        .padding(.top, 0) // Move wheelpicker up by 10 pixels (from 10 to 0)

                    // Input section
                    VStack(spacing: 10) { // Spacing between input elements
                        HStack {
                            TextField("Type your message or /help for help", text: $messageText)
                                .textFieldStyle(PlainTextFieldStyle())
                                .padding(10)
                                .background(Color.black)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.white, lineWidth: 1)
                                )

                            Button("Send") {
                                sendMessage()
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal)
                            .padding(.vertical, 10)
                            .background(Color.black)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.white, lineWidth: 1)
                            )
                        }
                        .padding(.top, 5) // Padding below wheelpicker, moved up by 10 pixels

                        Button("Save Chat") {
                            showShareSheet = true
                        }
                        .buttonStyle(WhiteBorderButtonStyle())
                        .frame(width: 150) // Half the width
                        .padding(.top, 5) // Padding below input/send
                    }
                    .padding(.horizontal) // Horizontal padding for the input section
                    .padding(.bottom, 0) // Reduce padding to give more space to output box
                }
                .offset(y: -65)

                Spacer() // Pushes content above to the top, and output box to bottom

                // Output box
                ScrollView {
                    if chatMessages.isEmpty {
                        Text("Output")
                            .foregroundColor(.white)
                            .padding()
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(chatMessages) { message in
                                Text(message.isUser ? "You: \(message.content)" : "AI: \(message.content)")
                                    .foregroundColor(.white)
                                    .padding(8)
                                    .background(message.isUser ? Color.blue.opacity(0.8) : Color.gray.opacity(0.8))
                                    .cornerRadius(10)
                                    .frame(maxWidth: .infinity, alignment: message.isUser ? .trailing : .leading)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity) // Fill remaining space
                .background(Color.black)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.white, lineWidth: 1)
                )
                .padding(.horizontal)
                .padding(.top, -70) // Move scroll view up
                .padding(.bottom, -30) // Padding from the bottom of the screen
            }
            .offset(y: -10) // Move all UI elements up by 10 pixels
        }
        .navigationBarHidden(true)
        .onAppear {
            Task {
                await WebSocketManager.shared.connect()
            }
            fetchModels()
        }
        .onReceive(NotificationCenter.default.publisher(for: .didUpdateChatMessages)) { notification in
            if let messages = notification.object as? [ChatMessage] {
                self.chatMessages = messages
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(activityItems: [getChatHistoryAsString()])
        }
    }

    private func fetchModels() {
        print("fetchModels() called")
        let modelsURLString = "https://cod-credible-evidently.ngrok-free.app/api/tags"
        guard let url = URL(string: modelsURLString) else {
            print("Invalid URL for fetching models: \(modelsURLString)")
            return
        }

        print("Attempting to fetch models from: \(url)")
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Error fetching models: \(error.localizedDescription)")
                return
            }

            guard let data = data else {
                print("No data received from models API")
                return
            }

            print("Received data from models API. Data size: \(data.count) bytes")
            if let jsonString = String(data: data, encoding: .utf8) {
                print("Raw JSON response: \(jsonString)")
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let modelsArray = json["models"] as? [[String: Any]] {
                    let modelNames = modelsArray.compactMap { $0["name"] as? String }
                    
                    DispatchQueue.main.async {
                        self.availableModels = modelNames
                        if let firstModel = self.availableModels.first {
                            self.selectedModel = firstModel
                        } else {
                            self.selectedModel = "No models available"
                        }
                        print("Available models updated: \(self.availableModels)")
                        print("Selected model updated to: \(self.selectedModel)")
                    }
                } else {
                    print("JSON structure unexpected or 'models' key not found.")
                }
            } catch {
                print("Error parsing models JSON: \(error.localizedDescription)")
            }
        }.resume()
    }

    private func sendMessage() {
        guard !messageText.isEmpty else { return }
        Task {
            await WebSocketManager.shared.sendMessage(message: messageText, model: selectedModel)
            messageText = ""
        }
    }

    private func getChatHistoryAsString() -> String {
        var history = "Chat History:\n\n"
        for message in chatMessages {
            let prefix = message.isUser ? "You: " : "AI: "
            history += "\(prefix)\(message.content)\n\n"
        }
        return history
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    typealias UIViewControllerType = UIActivityViewController

    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No update needed for UIActivityViewController
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView(username: "Guest")
    }
}