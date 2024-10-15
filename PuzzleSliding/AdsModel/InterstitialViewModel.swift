//
//   GADMobileAds.sharedInstance.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/27/24.
//

import GoogleMobileAds

class InterstitialViewModel: NSObject, GADFullScreenContentDelegate, ObservableObject {
  private var interstitialAd: GADInterstitialAd?
    private var timer: Timer?
    override  init()  {
            super.init()
            loadAd()
        }

    func loadAd() {
        let testFullScreenAds = "ca-app-pub-3940256099942544/4411468910"
            let adUnitID = DebugModeUtil.isDebug ? testFullScreenAds: Constants.AppKey.FullScrenAds
            GADInterstitialAd.load(withAdUnitID: adUnitID, request: GADRequest()) { [weak self] ad, error in
                if let error = error {
                    print("Failed to load interstitial ad: \(error.localizedDescription)")
                    return
                }
                self?.interstitialAd = ad
                self?.interstitialAd?.fullScreenContentDelegate = self
            }
        }
  
    func showAd(from rootViewController: UIViewController) {
        if let interstitial = interstitialAd {
            interstitial.present(fromRootViewController: rootViewController)
            // After showing the ad, load a new one
            loadAd()
        } else {
            print("Ad wasn't ready")
            loadAd()  // Try to load it again if it wasn't ready
        }
    }
  // [END show_ad]
    func startAdTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 300.0, repeats: true) { [weak self] _ in
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                print("show ads")
                self?.showAd(from: window.rootViewController! )
            }
             
               
            }
        }

        // Stop the timer if needed
        func stopAdTimer() {
            timer?.invalidate()
            timer = nil
        }
  // MARK: - GADFullScreenContentDelegate methods

  // [START ad_events]
  func adDidRecordImpression(_ ad: GADFullScreenPresentingAd) {
    print("\(#function) called")
  }

  func adDidRecordClick(_ ad: GADFullScreenPresentingAd) {
    print("\(#function) called")
  }

  func ad(
    _ ad: GADFullScreenPresentingAd,
    didFailToPresentFullScreenContentWithError error: Error
  ) {
    print("\(#function) called")
      loadAd()
  }

  func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
    print("\(#function) called")
  }

  func adWillDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
    print("\(#function) called")
  }

  func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
    print("\(#function) called")
    // Clear the interstitial ad.
    interstitialAd = nil
  }
  // [END ad_events]
}
