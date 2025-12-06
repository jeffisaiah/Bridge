//
//  LogisticsRequestViewModel.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import Foundation
import FirebaseFirestore

@MainActor
@Observable
class LogisticsRequestViewModel {
    
    static func save(request: LogisticsRequest) async -> String? {
        let db = Firestore.firestore()
        do {
            if let id = request.id {
                // Update existing
                let encoder = Firestore.Encoder()
                let data = try encoder.encode(request)
                try await db.collection("logisticsRequests").document(id).setData(data, merge: false)
                return id
            } else {
                // Create new
                let encoder = Firestore.Encoder()
                let data = try encoder.encode(request)
                let docRef = try await db.collection("logisticsRequests").addDocument(data: data)
                return docRef.documentID
            }
        } catch {
            print("😡 ERROR: Saving logistics request failed: \(error.localizedDescription)")
            return nil
        }
    }
}

