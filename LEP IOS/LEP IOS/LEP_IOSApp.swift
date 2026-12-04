//
//  LEP_IOSApp.swift
//  LEP IOS
//
//  Created by Alex Cranford on 10/21/26.
//

import SwiftUI
import FirebaseCore

@main
struct LEP_IOSApp: App {
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            LanguageSelectView()
        }
    }
}
