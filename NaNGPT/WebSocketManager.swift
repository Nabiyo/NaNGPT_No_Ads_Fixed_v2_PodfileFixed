import Foundation
import SwiftUI

// Define custom notifications
extension Notification.Name {
    static let didUpdateChatMessages = Notification.Name("didUpdateChatMessages")
    static let didUpdateModels = Notification.Name("didUpdateModels") // This notification is not currently used by ChatView
}

actor WebSocketManager { // Renamed from WebSocketManager: WebSocketDelegate
    static let shared = WebSocketManager()

    var chatMessages: [ChatMessage] = []
    var availableModels: [String] = [] // This is now managed by ChatView's fetchModels
    var selectedModel: String = "Loading models..." // This is now managed by ChatView

    // Removed all Stars-cream related properties
    // private var socket: WebSocket?
    // private var sid: String?
    // private var pingTimer: Timer?
    // private var isConnected = false

    private init() {
        // No WebSocket initialization needed
    }

    // connect() is no longer needed for HTTP POST, but keeping a placeholder
    // to avoid breaking existing calls in ChatView for now.
    // It will be a no-op.
    func connect() async {
        print("WebSocketManager: connect() called (HTTP POST mode). No-op.")
        // No actual connection to establish for HTTP POST
    }

    // disconnect() is no longer needed
    func disconnect() {
        print("WebSocketManager: disconnect() called (HTTP POST mode). No-op.")
    }

    func sendMessage(message: String, model: String) async {
        print("WebSocketManager: sendMessage() called with message: \(message), model: \(model)")

        // Add user message to chat history immediately
        let userMessage = ChatMessage(content: message, isUser: true)
        chatMessages.append(userMessage)
        let currentChatMessages = self.chatMessages
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .didUpdateChatMessages, object: currentChatMessages)
        }

        guard let url = URL(string: "https://cod-credible-evidently.ngrok-free.app/api/generate") else {
            print("WebSocketManager: Invalid URL for API generate")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json; utf-8", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 60 // Increased timeout to 60 seconds
        request.setValue("http://localhost", forHTTPHeaderField: "Origin") // Add dummy Origin header

        let prompt = chatMessages.map { ($0.isUser ? "You: " : "AI: ") + $0.content }.joined(separator: "\n")

        do {
            let json: [String: Any] = [
                "model": model,
                "prompt": prompt,
                "stream": false // Matching Android app's behavior
            ]
            let jsonData = try JSONSerialization.data(withJSONObject: json, options: [])
            request.httpBody = jsonData

            print("WebSocketManager: Sending HTTP POST request to: \(url.absoluteString)")
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print("WebSocketManager: Request body: \(jsonString)")
            }

            let (data, response) = try await URLSession.shared.data(for: request)

            if let httpResponse = response as? HTTPURLResponse {
                print("WebSocketManager: HTTP Response Status Code: \(httpResponse.statusCode)")
                if let responseBody = String(data: data, encoding: .utf8) {
                    print("WebSocketManager: HTTP Response Body: \(responseBody)")
                }

                if httpResponse.statusCode == 200 {
                    if let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                       let responseText = jsonResponse["response"] as? String {
                        let aiMessage = ChatMessage(content: responseText, isUser: false)
                        chatMessages.append(aiMessage)
                        let currentChatMessages = self.chatMessages
                        DispatchQueue.main.async {
                            NotificationCenter.default.post(name: .didUpdateChatMessages, object: currentChatMessages)
                        }
                    } else {
                        print("WebSocketManager: Error parsing AI response JSON or 'response' key not found.")
                    }
                } else {
                    print("WebSocketManager: Server returned an error status: \(httpResponse.statusCode)")
                }
            }
        } catch {
            print("WebSocketManager: Error sending message via HTTP POST: \(error.localizedDescription)")
        }
    }

    // Removed all Starscream delegate methods
    // nonisolated func didReceive(event: WebSocketEvent, client: WebSocketClient) { ... }
    // private func handleEvent(_ event: WebSocketEvent) { ... }
    // private func sendPing() { ... }
}
