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
        let testAdUnitID = "ca-app-pub-3940256099942544/6300978111"
//        banner.adUnitID = testAdUnitID
        banner.adUnitID = DebugModeUtil.isDebug ? testAdUnitID : Constants.AppKey.Ads
      

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            banner.rootViewController = window.rootViewController
            
            let frame = { () -> CGRect in
                return banner.rootViewController!.view.frame.inset(by: banner.rootViewController!.view.safeAreaInsets)
            }()
            let viewWidth = frame.size.width

            banner.adSize = GADCurrentOrientationAnchoredAdaptiveBannerAdSizeWithWidth(viewWidth)

            banner.load(GADRequest())
            print("Banner frame: \(banner.frame)")
            return banner
        }else{
            return banner
        }

      
        
       
    }
    
    func updateUIView(_ uiView: GADBannerView, context: UIViewRepresentableContext<BannerAdView>) {
    }
}
