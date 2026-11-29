//
//  PuzzleSlidingApp.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/16/24.
//

import AppTrackingTransparency
import GoogleMobileAds
import SwiftUI

@main
struct PuzzleSlidingApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var didCheckForUpdate = false
    @State private var didRequestTracking = false
    @State private var showUpdateAlert = false

    var body: some Scene {
        WindowGroup {
            ContentView()
                .task {
                    guard !didCheckForUpdate else { return }
                    didCheckForUpdate = true
                    UpdateChecker.checkForUpdate { isUpdateAvailable in
                        DispatchQueue.main.async {
                            showUpdateAlert = isUpdateAvailable
                        }
                    }
                }
                .task(id: scenePhase) {
                    guard scenePhase == .active, !didRequestTracking else { return }
                    didRequestTracking = true

                    if ATTrackingManager.trackingAuthorizationStatus == .notDetermined {
                        _ = await ATTrackingManager.requestTrackingAuthorization()
                    }
                    GADMobileAds.sharedInstance().start(completionHandler: nil)
                }
                .alert("updateApp", isPresented: $showUpdateAlert) {
                    Button("update") {
                        if let url = URL(string: Constants.AppKey.AppUrl) {
                            UIApplication.shared.open(url)
                        }
                    }
                    Button("later", role: .cancel) {}
                } message: {
                    Text("newVersion")
                }
        }
    }
}
