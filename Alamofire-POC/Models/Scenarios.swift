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
    case challengeHandler
    
    var title: String {
        switch self {
        case .alamofireOnly:
            "Request using Alamofire with certificate (causing a bug)"
        case .registeredDelegate:
            "Request using URLSessionDelegateRegistry.shared.register"
        case .challengeHandler:
            "Request using authenticationChallengeHandler (my fix for debug swift)"
        }
    }
    
    var expectation: String {
        switch self {
        case .alamofireOnly:
            "Expected: failure 403 / empty data"
        case .registeredDelegate:
            "Expected: 200"
        case .challengeHandler:
            "Expected: 200"
        }
    }
}
