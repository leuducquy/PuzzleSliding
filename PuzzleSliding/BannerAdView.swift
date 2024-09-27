//
//  BannerAdView.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/26/24.
//

import SwiftUI
import GoogleMobileAds
import UIKit

struct BannerAdView : UIViewRepresentable {
    @State private var banner: GADBannerView = GADBannerView(adSize: GADAdSizeBanner)
    
    func makeUIView(context: UIViewRepresentableContext<BannerAdView>) -> GADBannerView {
        #if DEBUG
        banner.adUnitID = Constants.AppKey.Ads
        #else
        banner.adUnitID = Constants.AppKey.Ads
        #endif

        guard let rootViewController = UIApplication.shared.windows.first?.rootViewController else {
            return banner
        }
        
        banner.rootViewController = rootViewController
        
        let frame = { () -> CGRect in
            return banner.rootViewController!.view.frame.inset(by: banner.rootViewController!.view.safeAreaInsets)
        }()
        let viewWidth = frame.size.width

        banner.adSize = GADCurrentOrientationAnchoredAdaptiveBannerAdSizeWithWidth(viewWidth)

        banner.load(GADRequest())
        return banner
    }
    
    func updateUIView(_ uiView: GADBannerView, context: UIViewRepresentableContext<BannerAdView>) {
    }
}
