//
//  CatlasApp.swift
//  Catlas
//
//  Created by Kántor Tibor on 02/12/2026.
//

import SwiftUI

@main
struct CatlasApp: App {
    @State private var dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            CatBreedsView(viewModel: dependencies.makeCatBreedsViewModel())
        }
    }
}
