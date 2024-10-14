//
//  SplashScreenView.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 10/4/24.
//

import Foundation
import SwiftUI
import AppTrackingTransparency
import AdSupport
import GoogleMobileAds
struct SplashScreenView: View {
    @State private var isActive = false
    @State private var showAlert = false
   
    var body: some View {
        ZStack {
                   // Set the background color for the entire view
                   Constants.Colors.WoodColor
                       .edgesIgnoringSafeArea(.all) // Extend the background color to fill the safe area
                   
            if isActive {
                // Navigate to the main app view after splash screen
                ContentView().onAppear {
                  
                     
                 
                  
                    UpdateChecker.checkForUpdate { isUpdateAvailable in
                        if isUpdateAvailable {
                            showAlert = true
                        }
                    }
                }
                  
                .alert(isPresented: $showAlert) {
                    Alert(
                        title: Text("\(NSLocalizedString("updateApp", comment: ""))") ,
                        message: Text("\(NSLocalizedString("newVersion", comment: ""))") ,
                        primaryButton: .default(Text("\(NSLocalizedString("update", comment: ""))"), action: {
                            // Open App Store
                            if let url = URL(string: Constants.AppKey.AppUrl) {
                                UIApplication.shared.open(url)
                            }
                        }),
                        secondaryButton: .cancel(Text("\(NSLocalizedString("later", comment: ""))"))
                    )
                }
            } else {
                // Splash screen content
                Image("splashImage") // Your splash image
                    .resizable()
                    .scaledToFit().background(Constants.Colors.WoodColor)
                  
            }
        }  .background(Constants.Colors.WoodColor) // Set the background color to wood
            .edgesIgnoringSafeArea(.all) // Make sure the background covers t
        .onAppear {
          
            // Simulate a delay for the splash screen
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation {
                    requestPermission()
                }
            }
        }
    }
    func requestNonPersonalAds() {
        let requestConfiguration = GADMobileAds.sharedInstance().requestConfiguration
           
         
           let extras = GADExtras()
           extras.additionalParameters = ["npa": "1"]
           
           let request = GADRequest()
           request.register(extras)
           
          
           GADMobileAds.sharedInstance().start(completionHandler: nil)
    }
    func requestPermission() {
         if #available(iOS 14, *) {
             ATTrackingManager.requestTrackingAuthorization { status in
                 switch status {
                 case .authorized:
                     GADMobileAds.sharedInstance().start(completionHandler: nil)
                     // Tracking authorization dialog was shown
                     // and we are authorized
                     print("Authorized")
                     self.isActive = true
                     // Now that we are authorized we can get the IDFA
                     print(ASIdentifierManager.shared().advertisingIdentifier)
                 case .denied:
                     requestNonPersonalAds()
                     self.isActive = true
                     print("Denied")
                 case .notDetermined:
                     self.isActive = true
                     requestNonPersonalAds()
                     // Tracking authorization dialog has not been shown
                     print("Not Determined")
                 case .restricted:
                     self.isActive = true
                     requestNonPersonalAds()
                     print("Restricted")
                 @unknown default:
                     requestNonPersonalAds()
                     self.isActive = true
                     print("Unknown")
                 }
             }
         }else{
             GADMobileAds.sharedInstance().start(completionHandler: nil)
             self.isActive = true
         }
     }
}
#Preview {
    SplashScreenView()
}
