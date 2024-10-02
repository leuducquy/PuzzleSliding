//
//  ContentView.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/16/24.
//

import SwiftUI

struct ContentView: View {
    let levels = [
        (name: "3x3", locked: false),
           (name: "4x4", locked: false),
            (name: "5x5", locked: false),
            (name: "6x6", locked: false),
          
        ]
    @ObservedObject var inAppPurchaseManager = InAppPurchaseManager.shared
    @State private var selectedLevel: String = ""
        @State private var showAlert = false
   
        var body: some View {
            NavigationView {
                ZStack {
                    Image("backgound") // Replace with your background image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .edgesIgnoringSafeArea(.all)
                    
                    VStack {
                        ForEach(levels, id: \.name) { level in
                            if !level.locked {
                                NavigationLink(destination:  PuzzleView(game: PuzzleGame(level: level.name), level: level.name)) {
                                    HStack {
                                        Text(level.name)
                                            .font(.largeTitle)
                                            .foregroundColor(.white)
                                            
                                    }
                                    .padding()
                                    .frame(width: 200)
                                    .background(Constants.Colors.WoodColor)
                                    .cornerRadius(10)
                                }
                                .padding(10)
                            } else {
//                                Button(action: {
//                                    showAlert = true
//                                }) {
//                                    HStack {
//                                        Text(level.name)
//                                            .font(.largeTitle)
//                                            .foregroundColor(.white)
//                                        Image(systemName: "lock.fill")
//                                            .foregroundColor(.yellow)
//                                    }
//                                    .padding()
//                                    .frame(width: 200)
//                                    .background(Color.brown)
//                                    .cornerRadius(10)
//                                }
//                                .padding(10)
                            }
                        }
                    }
                  
                }
                .alert(isPresented: $showAlert) {
                    Alert(title: Text("Locked Level"),
                          message: Text("This level is locked. Complete previous levels to unlock."),
                          dismissButton: .default(Text("OK")))
                }
                .onAppear() {
                    checkAppPurchase()
                }
            }
        }
    private func checkAppPurchase() {
        inAppPurchaseManager.fetchProducts()
        inAppPurchaseManager.adsRemoved = UserDefaults.standard.bool(forKey: Constants.AppKey.AdRemoves)
    }
    }

#Preview {
    ContentView()
}
