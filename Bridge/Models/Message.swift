//
//  Message.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import Foundation
import FirebaseFirestore

struct Message: Identifiable, Codable {
    @DocumentID var id: String?
    var title = ""
    var body = ""
    var category = "general"   // "general", "homework", "event", "urgent"
    var timestamp = Date()
    var teacherId = ""
    var hasForm = false
    var formQuestion = ""
}

