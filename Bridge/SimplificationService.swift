//
//  SimplificationService.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/5/25.
//

import Foundation

struct SimplificationService {
    struct ChatMessage: Codable {
        let role: String
        let content: String
    }
    
    struct ChatRequestBody: Codable {
        let model: String
        let messages: [ChatMessage]
    }
    
    struct ChatChoice: Codable {
        let message: ChatMessage
    }
    
    struct ChatResponse: Codable {
        let choices: [ChatChoice]
    }
    
    private static let simplifySystemPrompt = """
    You simplify school messages for busy parents.
    
    You will receive a short message in one of these languages:
    - English
    - Spanish
    - Vietnamese
    
    Your job:
    - Rewrite the message in the SAME LANGUAGE as the original text.
    - Use simple, everyday words that a tired parent can read quickly.
    - Keep it VERY SHORT: 1–2 sentences, maximum 30 words.
    - Do NOT add explanations, advice, or new details.
    - Do NOT translate into a different language.
    - Do NOT include any labels or quotes, only the simplified sentence(s).
    - If the original text is already very short (3 words or fewer), return it unchanged.
    """
    
    static func simplify(text: String) async throws -> String {
        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(Secrets.openAIAPIKey)", forHTTPHeaderField: "Authorization")
        
        let body = ChatRequestBody(
            model: "gpt-4o-mini",
            messages: [
                ChatMessage(role: "system", content: simplifySystemPrompt),
                ChatMessage(role: "user", content: text)
            ]
        )
        
        let encoder = JSONEncoder()
        request.httpBody = try encoder.encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
            let errorString = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("😡 ERROR: Simplification API returned status code \(httpResponse.statusCode): \(errorString)")
            throw URLError(.badServerResponse)
        }
        
        let decoder = JSONDecoder()
        let result = try decoder.decode(ChatResponse.self, from: data)
        
        guard let content = result.choices.first?.message.content.trimmingCharacters(in: .whitespacesAndNewlines),
              !content.isEmpty else {
            print("😡 ERROR: Empty response from simplification model")
            throw URLError(.badServerResponse)
        }
        
        return content
    }
}

