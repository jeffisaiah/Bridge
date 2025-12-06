//
//  BridgeUserViewModel.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import Foundation
import FirebaseFirestore

@MainActor
@Observable
class BridgeUserViewModel {
    
    static func save(user: BridgeUser) async -> String? {
        let db = Firestore.firestore()
        do {
            if let id = user.id {
                // Update existing
                let encoder = Firestore.Encoder()
                let data = try encoder.encode(user)
                try await db.collection("users").document(id).setData(data, merge: false)
                return id
            } else {
                // Create new
                let encoder = Firestore.Encoder()
                let data = try encoder.encode(user)
                let docRef = try await db.collection("users").addDocument(data: data)
                return docRef.documentID
            }
        } catch {
            print("😡 ERROR: Saving user failed: \(error.localizedDescription)")
            return nil
        }
    }
    
    static func fetchUser(uid: String) async -> BridgeUser? {
        let db = Firestore.firestore()
        do {
            let document = try await db.collection("users").document(uid).getDocument()
            return try document.data(as: BridgeUser.self)
        } catch {
            print("😡 ERROR: Fetching user failed: \(error.localizedDescription)")
            return nil
        }
    }
}

