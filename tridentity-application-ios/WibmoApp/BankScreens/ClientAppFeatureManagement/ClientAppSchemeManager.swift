//
//  ClientAppSchemeManager.swift
//  CD-BANK
//
//  Created by Amrendra Roy on 10/11/23.
//

import Foundation

/*
 This file changes only applicable for Client Side. Please modify SDK feature flag, scheme to change in SDK
 */
class ClientAppSchemeManager {
    static let shared = ClientAppSchemeManager()
    private init() { }
}

extension ClientAppSchemeManager {
    
    var clientAppName: Client {
        return .NonSeamless
    }
}

public enum Client: String {    
    case NonSeamless
}

public enum Enviroment: String {
    case PROD
    case UAT
}
