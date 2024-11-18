//
//  PuzzleView.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/16/24.
//
import SwiftUI
import GoogleMobileAds
struct PuzzleView: View {
   
  
    @State private var isNavigated = false
    private let viewModel = InterstitialViewModel()
    @StateObject private var countdownTimer = CountdownTimer(300)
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
     
            
            VStack(spacing: 0)  {
                SpaceView40()
                if !Constants.isAdsRemoved{
                    NavigationLink(destination: PurchaseView())
                    {
                        
                        TextAdsView(textTitle: NSLocalizedString("removeAds", comment: ""))
                        
                        
                        
                        
                        
                        
                    }.buttonStyle(.bordered)
                      
                       
                        .simultaneousGesture(TapGesture().onEnded {
                            print("NavigationLink tapped")
                        })
                    
                }
                
                
                
                
                Text("\(NSLocalizedString("points", comment: "")) \(game.points)")
                
                    .font(.system(size: Constants.dynamicFontSize)) // Set dynamic font size
                    .padding(.all,0)
                    .foregroundColor(.white)
                    .frame(width:nil,height: 44)
              Text("\(countdownTimer.timeLeft / 60 > 0 ? "0" : "")\(countdownTimer.timeLeft / 60) : \(countdownTimer.timeLeft % 60)")
                
                    .font(.system(size: Constants.dynamicFontSize)) // Set dynamic font size
                    .padding(.all,10)
                    .foregroundColor(.white)
                    .frame(width:nil,height: 20)
                SpaceView()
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
                SpaceView()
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
                            .cornerRadius(8)
                        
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
                SpaceView()
                if !Constants.isAdsRemoved{
                    // Integrating the BannerAdView at the bottom
                    BannerAdView().frame(minWidth: 0, maxWidth: UIScreen.main.bounds.width, minHeight: 0, maxHeight: Constants.dynamicFontSize + 20)
                        .frame(width: UIScreen.main.bounds.width, height: GADAdSizeBanner.size.height)
                }
                SpaceView()
            }.safeAreaInset(edge: .top) {
                Color.clear.frame(height: 40) // Insert a transparent space at the top
            }
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: 20) // Insert a transparent space at the bottom
            } .navigationViewStyle(StackNavigationViewStyle())
                .onAppear {
                    
                    if !countdownTimer.isComplete {
                        startNewGame()
                      
                    }
                    viewModel.startAdTimer()
                }
                .onDisappear {
                    countdownTimer.pause()
                    viewModel.stopAdTimer()
                  
               
                }
                .onChange(of: countdownTimer.isComplete) { newValue in
                    showGameOverAlert = newValue
                    alertMessage =  NSLocalizedString("keepTrying", comment: "")
                    showAlert = true
                    
                }
                .background(
                    Image("stone-texture-background") // Use your background image here
                    
                    
                )
            
            
                .alert(isPresented: $showAlert) {
                    Alert(
                        title: Text(""),
                        message: Text(alertMessage),
                        dismissButton: .default(
                            Text("OK"))
                        
                    )
                } .modifier(NavigationBack())
      

       
    }
    private func startNewGame() {
        countdownTimer.start()
        game.shuffleTiles()
      
      
      
        
      
      }
   

}
#Preview {
    PuzzleView(game: PuzzleGame(level: "3x3"))
}






