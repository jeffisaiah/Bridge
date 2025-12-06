//
//  QuickReply.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import Foundation
import FirebaseFirestore

struct QuickReply: Identifiable, Codable {
    @DocumentID var id: String?
    var messageId = ""
    var parentId = ""
    var parentEmail: String? = nil
    var type = ""              // "got_it", "question", "call_me"
    var timestamp = Date()
}

