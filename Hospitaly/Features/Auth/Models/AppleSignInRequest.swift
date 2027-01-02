//
//  AppleSignInRequest.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

struct AppleSignInRequest: Encodable {
    let identityToken: String
    let nonce: String
    let fullName: String?
    let email: String?
}
