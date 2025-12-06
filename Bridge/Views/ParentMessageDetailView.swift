//
//  ParentMessageDetailView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import SwiftUI
import AVFoundation
import Combine

final class SpeechHelper: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    @Published var isSpeaking = false
    
    override init() {
        super.init()
        synthesizer.delegate = self
    }
    
    func speak(text: String, languageCode: String) {
        // Stop anything already speaking
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = AVSpeechSynthesisVoice(language: languageCode)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        synthesizer.speak(utterance)
        isSpeaking = true
    }
    
    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }
    
    // MARK: - AVSpeechSynthesizerDelegate
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
        }
    }
}

struct ParentMessageDetailView: View {
    let message: Message
    let bridgeUser: BridgeUser
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var alertTitle = ""
    @State private var translatedText: String?
    @State private var translatedFormQuestion: String?
    @State private var simplifiedText: String?
    @State private var isTranslating = false
    @State private var isSimplifying = false
    @State private var existingFormResponse: FormResponse?
    @StateObject private var speechHelper = SpeechHelper()
    
    var categoryColor: Color {
        switch message.category {
        case "urgent":
            return .red
        case "event":
            return .blue
        case "homework":
            return .purple
        default:
            return .gray
        }
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        return formatter.string(from: message.timestamp)
    }
    
    private var speechLanguageCode: String {
        switch bridgeUser.language {
        case "es":
            return "es-ES"
        case "vi":
            return "vi-VN"
        default:
            return "en-US"
        }
    }
    
    private var hasRespondedToForm: Bool {
        existingFormResponse != nil
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Title and Category
                VStack(alignment: .leading, spacing: 8) {
                    Text(message.title)
                        .font(.title2)
                        .bold()
                    
                    HStack {
                        Text(message.category.capitalized)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(categoryColor.opacity(0.2))
                            .foregroundColor(categoryColor)
                            .cornerRadius(8)
                        
                        Text(formattedDate)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Divider()
                
                // Message Body (shows translated text if available, otherwise original)
                Text(translatedText ?? message.body)
                    .font(.body)
                
                // Read Aloud Button
                Button {
                    toggleSpeech()
                } label: {
                    Label(
                        speechHelper.isSpeaking ? UILocalizationService.localizedString("stop_reading", language: bridgeUser.language) : UILocalizationService.localizedString("read_aloud", language: bridgeUser.language),
                        systemImage: speechHelper.isSpeaking ? "speaker.slash.fill" : "speaker.wave.2.fill"
                    )
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(10)
                }
                
                // Action Buttons
                HStack(spacing: 12) {
                    Button {
                        simplifyMessage()
                    } label: {
                        Label(UILocalizationService.localizedString("simplify", language: bridgeUser.language), systemImage: "sparkles")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.purple.opacity(0.1))
                            .foregroundColor(.purple)
                            .cornerRadius(10)
                    }
                    .disabled(isSimplifying)
                }
                
                // Translation Progress
                if isTranslating {
                    HStack {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                        Text(UILocalizationService.localizedString("translating", language: bridgeUser.language))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
                
                // Simplification Progress
                if isSimplifying {
                    HStack {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                        Text(UILocalizationService.localizedString("simplifying", language: bridgeUser.language))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
                
                // Simplified Text
                if let simplifiedText = simplifiedText {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(UILocalizationService.localizedString("simplified", language: bridgeUser.language))
                            .font(.headline)
                        Text(simplifiedText)
                            .font(.body)
                            .padding()
                            .background(Color.purple.opacity(0.1))
                            .cornerRadius(10)
                    }
                }
                
                Divider()
                
                // Quick Reply Buttons
                VStack(alignment: .leading, spacing: 12) {
                    Text(UILocalizationService.localizedString("quick_reply", language: bridgeUser.language))
                        .font(.headline)
                    
                    HStack(spacing: 12) {
                        Button {
                            Task {
                                await sendQuickReply(type: "got_it")
                            }
                        } label: {
                            Text(UILocalizationService.localizedString("got_it", language: bridgeUser.language))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(10)
                        }
                        
                        Button {
                            Task {
                                await sendQuickReply(type: "question")
                            }
                        } label: {
                            Text(UILocalizationService.localizedString("have_question", language: bridgeUser.language))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange.opacity(0.1))
                                .foregroundColor(.orange)
                                .cornerRadius(10)
                        }
                        
                        Button {
                            Task {
                                await sendQuickReply(type: "call_me")
                            }
                        } label: {
                            Text(UILocalizationService.localizedString("please_call", language: bridgeUser.language))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .foregroundColor(.red)
                                .cornerRadius(10)
                        }
                    }
                }
                
                // Form Response Section
                if message.hasForm {
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text(translatedFormQuestion ?? message.formQuestion)
                            .font(.headline)
                        
                        if hasRespondedToForm {
                            if let response = existingFormResponse {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Your response")
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                    Text(response.response.uppercased())
                                        .font(.body)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(8)
                                }
                            }
                        } else {
                            HStack(spacing: 12) {
                                Button {
                                    Task {
                                        await sendFormResponse(response: "yes")
                                    }
                                } label: {
                                    Text(UILocalizationService.localizedString("yes", language: bridgeUser.language))
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.green)
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                }
                                
                                Button {
                                    Task {
                                        await sendFormResponse(response: "no")
                                    }
                                } label: {
                                    Text(UILocalizationService.localizedString("no", language: bridgeUser.language))
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.red)
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                }
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(UILocalizationService.localizedString("message", language: bridgeUser.language))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Task {
                await autoTranslateIfNeeded()
                await fetchExistingFormResponse()
            }
        }
        .alert(alertTitle, isPresented: $showingAlert) {
            Button(UILocalizationService.localizedString("ok", language: bridgeUser.language), role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func autoTranslateIfNeeded() async {
        // If parent language is English, do nothing.
        if bridgeUser.language == "en" {
            return
        }
        
        // If we already have a translation, don't redo it.
        if translatedText != nil {
            return
        }
        
        // Map BridgeUser language ("en", "es", "vi") to target code for TranslationService.
        let targetCode: String
        switch bridgeUser.language {
        case "es":
            targetCode = "es"
        case "vi":
            targetCode = "vi"
        default:
            targetCode = "en"
        }
        
        await MainActor.run {
            isTranslating = true
        }
        
        do {
            let result = try await TranslationService.translate(
                text: message.body,
                to: targetCode
            )
            await MainActor.run {
                self.translatedText = result
            }
            
            // Translate form question if it exists
            guard message.hasForm, !message.formQuestion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                await MainActor.run {
                    translatedFormQuestion = nil
                    isTranslating = false
                }
                return
            }
            
            do {
                let translatedQuestion = try await TranslationService.translate(
                    text: message.formQuestion,
                    to: targetCode
                )
                await MainActor.run {
                    translatedFormQuestion = translatedQuestion
                    isTranslating = false
                }
            } catch {
                print("😡 ERROR: Failed to translate form question: \(error.localizedDescription)")
                await MainActor.run {
                    translatedFormQuestion = nil
                    isTranslating = false
                }
            }
        } catch {
            print("😡 ERROR: autoTranslateIfNeeded failed: \(error.localizedDescription)")
            // Optionally show an alert, but do NOT crash. Just keep the original text.
            await MainActor.run {
                isTranslating = false
            }
        }
    }
    
    private func toggleSpeech() {
        if speechHelper.isSpeaking {
            speechHelper.stop()
        } else {
            let textToSpeak = translatedText ?? message.body
            speechHelper.speak(text: textToSpeak, languageCode: speechLanguageCode)
        }
    }
    
    private func simplifyMessage() {
        // If we're already simplifying, ignore double-taps
        if isSimplifying { return }
        
        isSimplifying = true
        simplifiedText = nil
        
        // Choose the source text: use translated text if available, otherwise original
        let sourceText = (translatedText?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false)
            ? translatedText!
            : message.body
        
        // Check if sourceText has 3 words or fewer
        let words = sourceText.split(whereSeparator: { $0.isWhitespace })
        if words.count <= 3 {
            simplifiedText = sourceText
            isSimplifying = false
            return
        }
        
        // For messages with > 3 words, use SimplificationService
        Task {
            do {
                let result = try await SimplificationService.simplify(text: sourceText)
                await MainActor.run {
                    simplifiedText = result
                    isSimplifying = false
                }
            } catch {
                print("😡 ERROR: simplifyMessage failed: \(error.localizedDescription)")
                await MainActor.run {
                    simplifiedText = nil
                    alertTitle = UILocalizationService.localizedString("error", language: bridgeUser.language)
                    alertMessage = "Could not simplify this message. Please try again."
                    showingAlert = true
                    isSimplifying = false
                }
            }
        }
    }
    
    private func sendQuickReply(type: String) async {
        guard let messageId = message.id, let parentId = bridgeUser.id else {
            await MainActor.run {
                alertTitle = UILocalizationService.localizedString("error", language: bridgeUser.language)
                alertMessage = UILocalizationService.localizedString("missing_info", language: bridgeUser.language)
                showingAlert = true
            }
            return
        }
        
        var reply = QuickReply()
        reply.messageId = messageId
        reply.parentId = parentId
        reply.parentEmail = bridgeUser.email
        reply.type = type
        reply.timestamp = Date()
        
        if await QuickReplyViewModel.save(reply: reply) != nil {
            await MainActor.run {
                alertTitle = UILocalizationService.localizedString("success", language: bridgeUser.language)
                alertMessage = UILocalizationService.localizedString("quick_reply_sent", language: bridgeUser.language)
                showingAlert = true
            }
        } else {
            await MainActor.run {
                alertTitle = UILocalizationService.localizedString("error", language: bridgeUser.language)
                alertMessage = UILocalizationService.localizedString("reply_failed", language: bridgeUser.language)
                showingAlert = true
            }
        }
    }
    
    private func fetchExistingFormResponse() async {
        guard message.hasForm,
              let messageId = message.id,
              let parentId = bridgeUser.id else {
            return
        }
        
        if let existing = await FormResponseViewModel.fetchResponse(messageId: messageId, parentId: parentId) {
            await MainActor.run {
                self.existingFormResponse = existing
            }
        }
    }
    
    private func sendFormResponse(response: String) async {
        // Check if already responded
        if hasRespondedToForm {
            await MainActor.run {
                alertTitle = "Already responded"
                alertMessage = "You've already submitted a response for this message."
                showingAlert = true
            }
            return
        }
        
        guard let messageId = message.id, let parentId = bridgeUser.id else {
            await MainActor.run {
                alertTitle = UILocalizationService.localizedString("error", language: bridgeUser.language)
                alertMessage = UILocalizationService.localizedString("missing_info", language: bridgeUser.language)
                showingAlert = true
            }
            return
        }
        
        var formResponse = FormResponse()
        formResponse.messageId = messageId
        formResponse.parentId = parentId
        formResponse.parentEmail = bridgeUser.email
        formResponse.response = response
        formResponse.timestamp = Date()
        
        if let savedId = await FormResponseViewModel.save(response: formResponse) {
            formResponse.id = savedId
            let responseText = response.uppercased()
            await MainActor.run {
                self.existingFormResponse = formResponse
                alertTitle = UILocalizationService.localizedString("success", language: bridgeUser.language)
                alertMessage = UILocalizationService.localizedString("response_sent", language: bridgeUser.language).replacingOccurrences(of: "%@", with: responseText)
                showingAlert = true
            }
        } else {
            await MainActor.run {
                alertTitle = UILocalizationService.localizedString("error", language: bridgeUser.language)
                alertMessage = UILocalizationService.localizedString("response_failed", language: bridgeUser.language)
                showingAlert = true
            }
        }
    }
}

#Preview {
    NavigationStack {
        ParentMessageDetailView(
            message: Message(
                id: "test",
                title: "Sample Message",
                body: "This is a sample message body with some content to read.",
                category: "urgent",
                timestamp: Date(),
                teacherId: "teacher1",
                hasForm: true,
                formQuestion: "Can your child attend the field trip?"
            ),
            bridgeUser: BridgeUser(id: "test", email: "parent@example.com", role: "parent", language: "en")
        )
    }
}

