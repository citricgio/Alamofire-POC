//
//  Client.swift
//  Alamofire-POC
//
//  Created by Giovanna Micher on 05/12/26.
//

import Foundation
import DebugSwift
import Alamofire

final class Client {
    
    static let url = "https://localhost:8443/ping"
    private lazy var session = Session(configuration: .default)
    private var delegate: ClientCertificateDelegate? //needs to store a strong reference for the request to run with a certificate (in this case, doesn't cause memory leak)
    
    func run(scenario: Scenario) async -> String {
        // The handler is global: reset it so each scenario starts clean.
        DebugSwift.Network.shared.authenticationChallengeHandler = nil

        switch scenario {
        case .alamofireOnly:
            delegate = nil
        case .registeredDelegate:
            let delegate = ClientCertificateDelegate()
            self.delegate = delegate
            URLSessionDelegateRegistry.shared.register(delegate: delegate)
        case .challengeHandler:
            let credential = ClientCertificate.credential
            DebugSwift.Network.shared.authenticationChallengeHandler = { challenge, completion in
                if challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodClientCertificate {
                    completion(.useCredential, credential)
                } else {
                    completion(.performDefaultHandling, nil)
                }
            }
        }
        
        let response = await session
            .request(Self.url)
            .authenticate(with: ClientCertificate.credential)
            .serializingDecodable(Pong.self)
            .response
        
        let status = response.response.map { String($0.statusCode) } ?? "-"
        
        switch response.result {
        case .success(let pong):
            return "SUCCESS HTTP: \(status), clientCN=\(pong.clientCN)"
        case .failure(let error):
            return "FAILURE HTTP: \(status) \(error.localizedDescription)"
        }
    }
}

private final class ClientCertificateDelegate: NSObject, URLSessionDelegate {
    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        if challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodClientCertificate {
            completionHandler(.useCredential, ClientCertificate.credential)
        } else {
            completionHandler(.performDefaultHandling, nil)
        }
    }
}
