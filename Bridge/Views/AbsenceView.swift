//
//  AbsenceView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import SwiftUI

struct AbsenceView: View {
    let bridgeUser: BridgeUser
    @Environment(\.dismiss) private var dismiss
    @State private var absenceDate = Date()
    @State private var note = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(UILocalizationService.localizedString("absence_date", language: bridgeUser.language), selection: $absenceDate, displayedComponents: .date)
                } header: {
                    Text(UILocalizationService.localizedString("absence_question", language: bridgeUser.language))
                }
                
                Section {
                    TextEditor(text: $note)
                        .frame(height: 100)
                } header: {
                    Text(UILocalizationService.localizedString("additional_note", language: bridgeUser.language))
                }
            }
            .navigationTitle(UILocalizationService.localizedString("report_absence", language: bridgeUser.language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(UILocalizationService.localizedString("cancel", language: bridgeUser.language)) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(UILocalizationService.localizedString("send", language: bridgeUser.language)) {
                        Task {
                            await sendRequest()
                        }
                    }
                }
            }
            .alert(UILocalizationService.localizedString("error", language: bridgeUser.language), isPresented: $showingAlert) {
                Button(UILocalizationService.localizedString("ok", language: bridgeUser.language), role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func sendRequest() async {
        guard let parentId = bridgeUser.id else {
            alertMessage = UILocalizationService.localizedString("user_id_missing", language: bridgeUser.language)
            showingAlert = true
            return
        }
        
        var request = LogisticsRequest()
        request.parentId = parentId
        request.parentEmail = bridgeUser.email
        request.type = "absence"
        request.dateTime = absenceDate
        request.note = note
        request.createdAt = Date()
        
        if await LogisticsRequestViewModel.save(request: request) != nil {
            dismiss()
        } else {
            alertMessage = UILocalizationService.localizedString("request_failed", language: bridgeUser.language)
            showingAlert = true
        }
    }
}

#Preview {
    AbsenceView(bridgeUser: BridgeUser(id: "test", email: "parent@example.com", role: "parent", language: "en"))
}

