//
//  UpdateChecker.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/27/24.
//

import SwiftUI

struct UpdateChecker {
    
    static func checkForUpdate(completion: @escaping (Bool) -> Void) {
        // Replace with your app's bundle ID
        let bundleID = Bundle.main.bundleIdentifier ?? Constants.AppKey.bundleId
        let url = URL(string: "https://itunes.apple.com/lookup?bundleId=\(bundleID)")!
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else {
                completion(false)
                return
            }
            
            // Decode the JSON response
            if let lookup = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
               let results = lookup["results"] as? [[String: Any]],
               let appStoreVersion = results.first?["version"] as? String {
                
                // Get current app version
                if let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                    print("Current version: \(currentVersion), App Store version: \(appStoreVersion)")
                    
                    // Compare versions
                    if appStoreVersion.compare(currentVersion, options: .numeric) == .orderedDescending {
                        // Update available
                        completion(true)
                    } else {
                        // No update available
                        completion(false)
                    }
                }
            } else {
                completion(false)
            }
        }.resume()
    }
}
