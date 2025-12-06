//
//  LogisticsRequest.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import Foundation
import FirebaseFirestore

struct LogisticsRequest: Identifiable, Codable {
    @DocumentID var id: String?
    var parentId = ""
    var parentEmail = ""
    var type = ""              // "early_pickup", "absence"
    var dateTime = Date()
    var note = ""
    var createdAt = Date()
}

