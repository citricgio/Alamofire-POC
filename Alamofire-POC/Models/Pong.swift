//
//  Pong.swift
//  Alamofire-POC
//
//  Created by Giovanna Micher on 03/12/26.
//

import Foundation

struct Pong {
    let ok: Bool
    let clientCN: String //nome do certificado q o servidor recebeu (common name)
}

// exemplo de response do backend
// {"ok": true, clientCN: "poc-client", "path": "/ping"}
