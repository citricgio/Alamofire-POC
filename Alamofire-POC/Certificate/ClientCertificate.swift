//
//  ClientCertificate.swift
//  Alamofire-POC
//
//  Created by Giovanna Micher on 03/12/26.
//

import Foundation

/// Loads the client identity from the bundled `client.p12` (same thing your app does with its .pfx).
enum ClientCertificate {
    static let password = "poc123"

    static let credential: URLCredential = {
        guard let url = Bundle.main.url(forResource: "client", withExtension: "p12"),
              let data = try? Data(contentsOf: url) else {
            fatalError("client.p12 not found in bundle")
        }
        var items: CFArray?
        let status = SecPKCS12Import(
            data as CFData,
            [kSecImportExportPassphrase as String: password] as CFDictionary,
            &items
        )
        guard status == errSecSuccess,
              let first = (items as? [[String: Any]])?.first,
              let identityRef = first[kSecImportItemIdentity as String] else {
            fatalError("SecPKCS12Import failed: \(status)")
        }
        let identity = identityRef as! SecIdentity
        let chain = first[kSecImportItemCertChain as String] as? [SecCertificate]
        return URLCredential(identity: identity, certificates: chain, persistence: .forSession)
    }()
}
