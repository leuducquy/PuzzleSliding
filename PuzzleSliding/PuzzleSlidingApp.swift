//
//  PuzzleSlidingApp.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/16/24.
//

import SwiftUI
import GoogleMobileAds
@main
struct PuzzleSlidingApp: App {
    @State private var showAlert = false
    init() {
        Constants.requestPermission()
           // Admob SDK
        GADMobileAds.sharedInstance().start(completionHandler: nil)
//        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = ["0BE02DAD-423D-4AD1-8080-43E29630D0EA"];
           // If you are going to use a test device, you must call it before the start method.
       }
   
    var body: some Scene {
        WindowGroup {
          ContentView().onAppear {
              UpdateChecker.checkForUpdate { isUpdateAvailable in
                  if isUpdateAvailable {
                      showAlert = true
                  }
              }
          }
          .alert(isPresented: $showAlert) {
              Alert(
                  title: Text("Update Available"),
                  message: Text("A newer version of the app is available on the App Store. Please update."),
                  primaryButton: .default(Text("Update"), action: {
                      // Open App Store
                      if let url = URL(string: Constants.AppKey.AppUrl) {
                          UIApplication.shared.open(url)
                      }
                  }),
                  secondaryButton: .cancel(Text("Later"))
              )
          }
  }
        }
    

}
