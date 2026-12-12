import GoogleMobileAds
import UIKit

final class InterstitialViewModel: NSObject, GADFullScreenContentDelegate, ObservableObject {
    private static let minimumInterval: TimeInterval = 120
    private static var lastDismissal: TimeInterval?

    static func canShowBeforeNewGame(moves: Int, finished: Bool, now: TimeInterval, lastDismissal: TimeInterval?) -> Bool {
        guard moves >= (finished ? 2 : 10) else { return false }
        guard let lastDismissal else { return true }
        return now - lastDismissal >= minimumInterval
    }

    private var interstitialAd: GADInterstitialAd?
    private var isLoading = false
    private var isPresenting = false
    private var onFinish: (() -> Void)?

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

    func beforeNewGame(moves: Int, finished: Bool, start: @escaping () -> Void) {
        guard !isPresenting else { return }
        // Never present a late load over an active board.
        guard !Constants.isAdsRemoved,
              Self.canShowBeforeNewGame(moves: moves, finished: finished,
                                        now: ProcessInfo.processInfo.systemUptime,
                                        lastDismissal: Self.lastDismissal),
              let ad = interstitialAd else {
            start()
            return
        }

        let presenter = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive }
            .compactMap { $0.keyWindow?.rootViewController }
            .first
        guard let presenter, presenter.presentedViewController == nil else {
            start()
            return
        }

        onFinish = start

        isPresenting = true
        ad.present(fromRootViewController: presenter)
    }

    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        Self.lastDismissal = ProcessInfo.processInfo.systemUptime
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
        let start = onFinish
        onFinish = nil
        start?()
    }
}
