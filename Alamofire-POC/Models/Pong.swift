//
//  Pong.swift
//  Alamofire-POC
//
//  Created by Giovanna Micher on 03/12/26.
//

import Foundation

nonisolated struct Pong: Decodable {
    let ok: Bool
    let clientCN: String //client certificate name
}

// Backend response example
// {"ok": true, clientCN: "poc-client", "path": "/ping"}
