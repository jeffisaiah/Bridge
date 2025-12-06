//
//  TranslationService.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import Foundation

struct TranslationService {
    struct ChatCompletionResponse: Decodable {
        struct Choice: Decodable {
            struct Message: Decodable {
                let content: String
            }
            let message: Message
        }
        let choices: [Choice]
    }
    
    static func translate(text: String, to targetLanguageCode: String) async throws -> String {
        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else {
            throw URLError(.badURL)
        }
        
        // Build request body
        let requestBody: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [
                [
                    "role": "system",
                    "content": "You are a translation assistant for a K-12 school communication app. Translate the teacher's message into the target language. Output ONLY the translated text."
                ],
                [
                    "role": "user",
                    "content": "Translate this message into language code \(targetLanguageCode):\n\n\(text)"
                ]
            ]
        ]
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: requestBody) else {
            throw URLError(.badServerResponse)
        }
        
        // Create URLRequest
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = jsonData
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(Secrets.openAIAPIKey)", forHTTPHeaderField: "Authorization")
        
        // Make API call
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // Check HTTP status code
        if let httpResponse = response as? HTTPURLResponse {
            if httpResponse.statusCode != 200 {
                let responseString = String(data: data, encoding: .utf8) ?? "No response body"
                print("😡 ERROR: Translation API returned status code \(httpResponse.statusCode): \(responseString)")
                throw URLError(.badServerResponse)
            }
        }
        
        // Decode response
        let decoder = JSONDecoder()
        let completionResponse = try decoder.decode(ChatCompletionResponse.self, from: data)
        
        // Extract translated text
        guard let translatedContent = completionResponse.choices.first?.message.content else {
            throw URLError(.badServerResponse)
        }
        
        return translatedContent.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

