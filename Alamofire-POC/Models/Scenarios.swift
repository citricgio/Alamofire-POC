//
//  Scenarios.swift
//  Alamofire-POC
//
//  Created by Giovanna Micher on 03/12/26.
//

import Foundation
import Alamofire
import DebugSwift

enum Scenario: String, CaseIterable {
    case alamofireOnly
    case registeredDelegate
    case authenticationChallengeHandler
    
    var title: String {
        switch self {
        case .alamofireOnly:
            "Alamofire com certificado (como atua hoje, bug!)"
        case .registeredDelegate:
            "registerDelegateForDebugSwift()"
        case .authenticationChallengeHandler:
            "authenticationChallengeHandler (correção)"
        }
    }
    
    var expectation: String {
        switch self {
        case .alamofireOnly:
            "esperado: falha 403 / empty data"
        case .registeredDelegate:
            "esperado: falha 403 / empty data"
        case .authenticationChallengeHandler:
            "esperado 200"
        }
    }
}

final class Client {
    
    
    static let url = "https://localhost:8443/ping"
    private lazy var session = Session(configuration: .default)
    
    func run(scenario: Scenario) async -> String {
        switch scenario {
        case .alamofireOnly:
            break
        case .registeredDelegate:
            session.session.registerDelegateForDebugSwift()
        case .authenticationChallengeHandler:
            let credential = ClientCertificate.credential
            DebugSwift.Network.shared.authe
        }
        
        let response = await session
            .request(Self.url)
            .authenticate(with: ClientCertificate.credential)
            .serializingDecodable(Pong.self)
            .response
        
        let status = response.response.map { String($0.statusCode) } ?? "-"
        
        switch response.result {
        case .success(let pong):
            return "deu bom, HTTP: \(status)"
        case .failure(let error):
            return "deu ruim, HTTP: \(status) \(error.localizedDescription)"
        }
    }
}
