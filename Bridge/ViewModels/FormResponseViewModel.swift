//
//  FormResponseViewModel.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import Foundation
import FirebaseFirestore

@MainActor
@Observable
class FormResponseViewModel {
    
    static func save(response: FormResponse) async -> String? {
        let db = Firestore.firestore()
        do {
            guard !response.messageId.isEmpty else {
                print("😡 ERROR: FormResponse must have a messageId")
                return nil
            }
            
            let encoder = Firestore.Encoder()
            let data = try encoder.encode(response)
            
            if let id = response.id {
                // Update existing
                try await db.collection("messages").document(response.messageId)
                    .collection("formResponses").document(id).setData(data, merge: false)
                return id
            } else {
                // Create new
                let docRef = try await db.collection("messages").document(response.messageId)
                    .collection("formResponses").addDocument(data: data)
                return docRef.documentID
            }
        } catch {
            print("😡 ERROR: Saving form response failed: \(error.localizedDescription)")
            return nil
        }
    }
    
    static func fetchResponse(messageId: String, parentId: String) async -> FormResponse? {
        let db = Firestore.firestore()
        do {
            guard !messageId.isEmpty, !parentId.isEmpty else {
                print("😡 ERROR: FormResponse fetch requires non-empty messageId and parentId")
                return nil
            }
            
            let querySnapshot = try await db.collection("messages").document(messageId)
                .collection("formResponses")
                .whereField("parentId", isEqualTo: parentId)
                .limit(to: 1)
                .getDocuments()
            
            guard let document = querySnapshot.documents.first else {
                return nil
            }
            
            var formResponse = try document.data(as: FormResponse.self)
            formResponse.id = document.documentID
            return formResponse
        } catch {
            print("😡 ERROR: Fetching form response failed: \(error.localizedDescription)")
            return nil
        }
    }
}

