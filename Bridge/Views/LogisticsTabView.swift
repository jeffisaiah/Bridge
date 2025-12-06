//
//  LogisticsTabView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import SwiftUI
import FirebaseFirestore

struct LogisticsTabView: View {
    @State private var requests: [LogisticsRequest] = []
    @State private var listener: ListenerRegistration?
    private let db = Firestore.firestore()
    
    var body: some View {
        List {
            if requests.isEmpty {
                Text("No logistics requests yet.")
                    .foregroundColor(.secondary)
                    .listRowBackground(Color.clear)
            } else {
                ForEach(requests) { request in
                    LogisticsRequestRowView(request: request)
                }
            }
        }
        .onAppear {
            loadRequests()
        }
        .onDisappear {
            listener?.remove()
            listener = nil
        }
    }
    
    private func loadRequests() {
        listener?.remove()
        
        listener = db.collection("logisticsRequests")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { querySnapshot, error in
                if let error = error {
                    print("😡 ERROR: Loading logistics requests failed: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else {
                    self.requests = []
                    return
                }
                
                self.requests = documents.compactMap { document in
                    do {
                        var request = try document.data(as: LogisticsRequest.self)
                        request.id = document.documentID
                        return request
                    } catch {
                        print("😡 ERROR: Decoding logistics request failed: \(error.localizedDescription)")
                        return nil
                    }
                }
            }
    }
}

struct LogisticsRequestRowView: View {
    let request: LogisticsRequest
    
    var typeLabel: String {
        switch request.type {
        case "early_pickup":
            return "Early Pickup"
        case "absence":
            return "Absence"
        default:
            return request.type.capitalized
        }
    }
    
    var formattedDateTime: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: request.dateTime)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(typeLabel)
                    .font(.headline)
                
                Spacer()
                
                Text(formattedDateTime)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if !request.parentEmail.isEmpty {
                Text(request.parentEmail)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            if !request.note.isEmpty {
                Text(request.note)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        LogisticsTabView()
    }
}

