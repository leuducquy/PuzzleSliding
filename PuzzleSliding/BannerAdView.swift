import SwiftUI
import GoogleMobileAds
import UIKit

struct BannerAdView: View {
    var body: some View {
        ViewThatFits(in: .horizontal) {
            Banner()
                .frame(width: GADAdSizeBanner.size.width, height: GADAdSizeBanner.size.height)
            Color.clear.frame(height: 0)
        }
        .frame(maxWidth: .infinity)
    }

    private struct Banner: UIViewRepresentable {
        func makeUIView(context: Context) -> GADBannerView {
            let banner = GADBannerView(adSize: GADAdSizeBanner)
            let testAdUnitID = "ca-app-pub-3940256099942544/6300978111"
            banner.adUnitID = DebugModeUtil.isDebug ? testAdUnitID : Constants.AppKey.Ads
            // The SDK uses the banner's containing view controller when none is assigned.
            banner.load(GADRequest())
            return banner
        }

        func updateUIView(_ banner: GADBannerView, context: Context) {}
    }
}
