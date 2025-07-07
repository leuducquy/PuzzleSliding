//
//  Constanst.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/16/24.
//

import Foundation
import SwiftUI
import AppTrackingTransparency
import AdSupport
struct Constants {

    static let widthScreen =  UIScreen.main.bounds.width
    static  let heightScreen =  UIScreen.main.bounds.height

  static public  func requestPermission() {
        if #available(iOS 14, *) {
            ATTrackingManager.requestTrackingAuthorization { status in
                switch status {
                case .authorized:
                    // Tracking authorization dialog was shown
                    // and we are authorized
                    print("Authorized")
                    
                    // Now that we are authorized we can get the IDFA
                    print(ASIdentifierManager.shared().advertisingIdentifier)
                case .denied:
                    // Tracking authorization dialog was
                    // shown and permission is denied
                    print("Denied")
                case .notDetermined:
                    // Tracking authorization dialog has not been shown
                    print("Not Determined")
                case .restricted:
                    print("Restricted")
                @unknown default:
                    print("Unknown")
                }
            }
        }
    }
    struct Colors {
        static let WoodColor = Color(hex:"#84240c")
         
        }
    struct AppKey {
       
        static let Ads = "ca-app-pub-3733116056188444/9616766105"
        static let FullScrenAds = "ca-app-pub-3733116056188444/9498130420"
        static let bundleId = "quy.PuzzleSliding"
        static let AppUrl = "https://apps.apple.com/vn/app/brain-teaser-quest/id6689494597"
        static let ProductId = "quy.PuzzleSliding.InAppPuchase"
        static let AdRemoves = "adsRemoved"

        
    }
  static  var isAdsRemoved: Bool {
      return UserDefaults.standard.bool(forKey: AppKey.AdRemoves)
    }

    static var dynamicFontSize: CGFloat {
           let screenHeight = UIScreen.main.bounds.height
           return screenHeight * 0.03 // Adjust this multiplier as needed
       }
}
struct DebugModeUtil {
    static var isDebug: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
}

struct TextAdsView: View {
    var textTitle:String
    var body: some View {
        Text(textTitle)
            .font(.system(size: 20))
            .foregroundColor(.white)
            .fontWeight(.bold)
            .padding()
            .background(LinearGradient(gradient: Gradient(colors: [Color.green, Color.blue]), startPoint: .leading, endPoint: .trailing))
            .cornerRadius(10)
    }
    
    
}
struct SpaceView: View {
  
    var body: some View {
        Spacer().frame(height:20)
    }
    
    
}
struct SpaceView40: View {
  
    var body: some View {
        Spacer().frame(height:40)
    }
    
    
}
struct NavigationBack: ViewModifier {
    @Environment(\.dismiss)  var dissmis

        func body(content: Content) -> some View {
            content.navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            dissmis()
                        }) {
                            Image(systemName: "arrow.left.circle")
                                .foregroundColor(.white)
                                .font(.title2)
                        }
                    }
                }
        }
}


extension Color {
    init(hex string: String) {
        var string: String = string.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        if string.hasPrefix("#") {
            _ = string.removeFirst()
        }

        // Double the last value if incomplete hex
        if !string.count.isMultiple(of: 2), let last = string.last {
            string.append(last)
        }

        // Fix invalid values
        if string.count > 8 {
            string = String(string.prefix(8))
        }

        // Scanner creation
        let scanner = Scanner(string: string)

        var color: UInt64 = 0
        scanner.scanHexInt64(&color)

        if string.count == 2 {
            let mask = 0xFF

            let g = Int(color) & mask

            let gray = Double(g) / 255.0

            self.init(.sRGB, red: gray, green: gray, blue: gray, opacity: 1)

        } else if string.count == 4 {
            let mask = 0x00FF

            let g = Int(color >> 8) & mask
            let a = Int(color) & mask

            let gray = Double(g) / 255.0
            let alpha = Double(a) / 255.0

            self.init(.sRGB, red: gray, green: gray, blue: gray, opacity: alpha)

        } else if string.count == 6 {
            let mask = 0x0000FF
            let r = Int(color >> 16) & mask
            let g = Int(color >> 8) & mask
            let b = Int(color) & mask

            let red = Double(r) / 255.0
            let green = Double(g) / 255.0
            let blue = Double(b) / 255.0

            self.init(.sRGB, red: red, green: green, blue: blue, opacity: 1)

        } else if string.count == 8 {
            let mask = 0x000000FF
            let r = Int(color >> 24) & mask
            let g = Int(color >> 16) & mask
            let b = Int(color >> 8) & mask
            let a = Int(color) & mask

            let red = Double(r) / 255.0
            let green = Double(g) / 255.0
            let blue = Double(b) / 255.0
            let alpha = Double(a) / 255.0

            self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)

        } else {
            self.init(.sRGB, red: 1, green: 1, blue: 1, opacity: 1)
        }
    }
}
