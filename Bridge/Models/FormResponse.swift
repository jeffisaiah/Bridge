//
//  FormResponse.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import Foundation
import FirebaseFirestore

struct FormResponse: Identifiable, Codable {
    @DocumentID var id: String?
    var messageId = ""
    var parentId = ""
    var parentEmail: String? = nil
    var response = ""          // "yes" or "no"
    var timestamp = Date()
}

