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
    @State private var didStartServices = false
    @State private var showUpdateAlert = false

    var body: some Scene {
        WindowGroup {
            ContentView()
                .task { await PurchaseManager.observePurchases() }
                .task(id: scenePhase) {
                    guard scenePhase == .active, !didStartServices else { return }
                    didStartServices = true

                    await PurchaseManager.refreshAccess()
                    if ATTrackingManager.trackingAuthorizationStatus == .notDetermined {
                        _ = await ATTrackingManager.requestTrackingAuthorization()
                    }
                    GADMobileAds.sharedInstance().start(completionHandler: nil)
                    UpdateChecker.checkForUpdate { isUpdateAvailable in
                        DispatchQueue.main.async {
                            showUpdateAlert = isUpdateAvailable
                        }
                    }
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
