//
//  BridgeUser.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import Foundation
import FirebaseFirestore

struct BridgeUser: Identifiable, Codable {
    @DocumentID var id: String?
    var email = ""
    var role = "parent" // "parent" or "teacher"
    var language = "en" // e.g. "en", "es"
}

