//
//  PuzzleView.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/16/24.
//
import SwiftUI
import GoogleMobileAds
struct PuzzleView: View {
   
    
    @ObservedObject var inAppPurchaseManager = InAppPurchaseManager.shared
  
    private let viewModel = InterstitialViewModel()
    @StateObject private var countdownTimer = CountdownTimer()
    @State private var showGameOverAlert = false
    @ObservedObject var game: PuzzleGame  // No default initialization here
    @State private var showAlert = false
    @State private var alertMessage = ""
    @Environment(\.dismiss) var dismiss
   var  level: String = ""
    
    var columns: Int {
     
        switch level {
        case "3x3":
            return 3
        case "4x4":
            return 4
        case "5x5":
            return 5
        case "6x6":
            return 6
        case "7x7":
            return 7
        case "8x8":
            return 8
        default:
            return 4 // Default to 4x4
        }
    }
    // Dynamically calculate tile size
    var tileSize: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
      // Adjust spacing between tiles if needed
        let sizeOftile = (screenWidth - CGFloat(columns ) ) / CGFloat(columns)
       
        return sizeOftile
    }
    var body: some View {
        VStack {
          
                    if !UserDefaults.standard.bool(forKey: Constants.AppKey.AdRemoves){
                        
                        Button(action: {
                            if let product = inAppPurchaseManager.products.first {
                                inAppPurchaseManager.purchase(product: product)
                               
                            }
                        }) {
                            Text("Remove Ads")
                                .font(.system(size: Constants.dynamicFontSize)) // Set dynamic font size
                                .padding()
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                                
                        }.frame(width: nil, height: 40)
                    }
             
           

            Text("\(NSLocalizedString("points", comment: "")) \(game.points)")
         
                .font(.system(size: Constants.dynamicFontSize)) // Set dynamic font size
                .padding()
                .foregroundColor(.white)
              
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(),spacing: 0), count: columns), spacing: 0) {
                ForEach(game.tiles) { tile in
                    TileView(tile: tile, columns: columns )
                        .frame(width: tileSize + 1, height: tileSize + 1)
                        .onTapGesture {
                          
                            if tile.value != 0 {
                              
                                if let index = game.tiles.firstIndex(where: { $0.id == tile.id }) {
                                    game.moveTile(at: index)
                                    if game.checkSolution() {
                                        alertMessage = NSLocalizedString("congratulations", comment: "")
                                        showAlert = true
                                    }
                                }
                            }
                        }
                }
            }
            .border(Color.brown, width: 5) // Thick border around the game board
            .padding(0) // Remove padding inside LazyVGrid
            Spacer().frame(height: Constants.dynamicFontSize)
            // Shuffle Button
            HStack
            {
                Button(action: {
                 
                    countdownTimer.pause()
                    startNewGame()
                }) {
                    Text("shuffle")
                        .font(.system(size: Constants.dynamicFontSize)) // Set dynamic font size
                        .padding(.all, 10)
                        .background(Constants.Colors.WoodColor)
                        .foregroundColor(.white)
                     
                       
                }
                .buttonStyle(PlainButtonStyle())
                .frame(width: nil, height: Constants.dynamicFontSize )
          
                // Check Solution Button
                Button(action: {
                    if game.checkSolution() {
                        alertMessage =  NSLocalizedString("congratulations", comment: "")
                        countdownTimer.pause()
                        startNewGame()
                    } else {
                        alertMessage =  NSLocalizedString("keepTrying", comment: "")
                    }
                    showAlert = true
                }) {
                    Text(NSLocalizedString("checkSolution", comment: ""))
                        .font(.system(size: Constants.dynamicFontSize)) // Set dynamic font size
                        .padding(.all, 10)
                        .background(Constants.Colors.WoodColor)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                      
                }
                .buttonStyle(PlainButtonStyle())
            }
            if !inAppPurchaseManager.adsRemoved {
                // Integrating the BannerAdView at the bottom
                BannerAdView().frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: 50)
                    .frame(width: GADAdSizeBanner.size.width, height: GADAdSizeBanner.size.height)
            }
            Spacer()
        }
        .onAppear {
          
              if !countdownTimer.isComplete {
                startNewGame()
              }
            }
            .onDisappear {
              countdownTimer.pause()
              // [END_EXCLUDE]
            }
            .onChange(of: countdownTimer.isComplete) { newValue in
              showGameOverAlert = newValue
            }
        .background(
            Image("stone-texture-background") // Use your background image here
              
               
        )
       
       
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text(""),
                message: Text(alertMessage),
                dismissButton: .default(
                    Text("OK"),
                    action: {
                        if !UserDefaults.standard.bool(forKey: Constants.AppKey.AdRemoves){
                            viewModel.showAd()
                        }
                             })
                
            )
        }  .navigationBarBackButtonHidden(true).toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName:  "arrow.left.circle")
                        .foregroundColor(.white)
                        .foregroundStyle(Color.white)
                }
            }
        }.padding(.top,10)
           
      
        
       
    }
    private func startNewGame() {
        countdownTimer.start()
        game.shuffleTiles()
        Task {
          await viewModel.loadAd()
        }
      }
    
}








