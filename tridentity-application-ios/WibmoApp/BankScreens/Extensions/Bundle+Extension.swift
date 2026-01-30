//
//  NSBundle+Extension.swift
//  CD-BANK
//
//  Created by Amrendra Roy on 01/09/23.
//

import Foundation

extension Bundle {

    var releaseVersionNumber: String? {
        return self.infoDictionary?["CFBundleShortVersionString"] as? String
    }

    var buildVersionNumber: String? {
        return self.infoDictionary?["CFBundleVersion"] as? String
    }

}
