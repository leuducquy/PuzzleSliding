import GoogleMobileAds
import UIKit

final class InterstitialViewModel: NSObject, GADFullScreenContentDelegate, ObservableObject {
    private static let minimumInterval: TimeInterval = 120
    private static var lastPresentation: TimeInterval?

    private var interstitialAd: GADInterstitialAd?
    private var isLoading = false
    private var isPresenting = false

    func loadAd() {
        guard !Constants.isAdsRemoved, interstitialAd == nil, !isLoading, !isPresenting else { return }

        let testAdUnitID = "ca-app-pub-3940256099942544/4411468910"
        let adUnitID = DebugModeUtil.isDebug ? testAdUnitID : Constants.AppKey.FullScrenAds
        isLoading = true
        GADInterstitialAd.load(withAdUnitID: adUnitID, request: GADRequest()) { [weak self] ad, error in
            guard let self else { return }
            self.isLoading = false
            if let error {
                print("Failed to load interstitial ad: \(error.localizedDescription)")
                return
            }
            ad?.fullScreenContentDelegate = self
            self.interstitialAd = ad
        }
    }

    func showAd() {
        guard !Constants.isAdsRemoved, !isPresenting else { return }
        if let lastPresentation = Self.lastPresentation,
           ProcessInfo.processInfo.systemUptime - lastPresentation < Self.minimumInterval {
            return
        }
        guard let ad = interstitialAd else {
            loadAd()
            return
        }

        let presenter = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive }
            .compactMap { $0.keyWindow?.rootViewController }
            .first
        guard let presenter, presenter.presentedViewController == nil else { return }

        isPresenting = true
        ad.present(fromRootViewController: presenter)
    }

    func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        Self.lastPresentation = ProcessInfo.processInfo.systemUptime
    }

    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        finishPresentation()
    }

    func ad(
        _ ad: GADFullScreenPresentingAd,
        didFailToPresentFullScreenContentWithError error: Error
    ) {
        print("Failed to present interstitial ad: \(error.localizedDescription)")
        finishPresentation()
    }

    private func finishPresentation() {
        interstitialAd = nil
        isPresenting = false
        loadAd()
    }
}
