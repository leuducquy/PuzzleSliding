//
//  PuzzleView.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/16/24.
//
import SwiftUI
import GoogleMobileAds
struct PuzzleView: View {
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
        let spacing: CGFloat = 10 // Adjust spacing between tiles if needed
        let sizeOftile = (screenWidth - CGFloat(columns + 1) * spacing) / CGFloat(columns)
       
        return sizeOftile
    }
    var body: some View {
        VStack {
            Text("Your Points: \(game.points)")
                .font(.title)
                .padding()
                .foregroundColor(.white)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: columns), spacing: 10) {
                ForEach(game.tiles) { tile in
                    TileView(tile: tile, columns: columns )
                        .frame(width: tileSize, height: tileSize)
                        .onTapGesture {
                          
                            if tile.value != 0 {
                              
                                if let index = game.tiles.firstIndex(where: { $0.id == tile.id }) {
                                    game.moveTile(at: index)
                                    if game.checkSolution() {
                                        alertMessage = "Congratulations! You solved the puzzle!"
                                        showAlert = true
                                    }
                                }
                            }
                        }
                }
            }
            .padding()
            
            // Shuffle Button
            Button(action: {
                game.shuffleTiles() // Call the shuffle method
                countdownTimer.pause()
                startNewGame()
            }) {
                Text("Shuffle")
                    .font(.headline)
                    .padding(.all, 20)
                    .background(Constants.Colors.WoodColor)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .shadow(color: Constants.Colors.WoodColor, radius: 10, x: 0, y: 5)
            }
            .buttonStyle(PlainButtonStyle())
      
            // Check Solution Button
            Button(action: {
                if game.checkSolution() {
                    alertMessage = "Congratulations! You solved the puzzle!"
                    game.shuffleTiles() // Call the shuffle method
                } else {
                    alertMessage = "The puzzle is not yet solved. Keep trying!"
                }
                showAlert = true
            }) {
                Text("Check Solution")
                    .font(.headline)
                    .padding(.all, 20)
                    .background(Constants.Colors.WoodColor)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .shadow(color: Constants.Colors.WoodColor, radius: 10, x: 0, y: 5)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .onAppear {
            print("PuzzleView level: \(level)") // This will show if the level is passed correctly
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
                title: Text("Puzzle Status"),
                message: Text(alertMessage),
                dismissButton: .default(
                    Text("OK"),
                    action: {
                               viewModel.showAd()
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
        }
      
        Spacer()
                   // Integrating the BannerAdView at the bottom
        BannerAdView().frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: 50)
                        .frame(width: GADAdSizeBanner.size.width, height: GADAdSizeBanner.size.height)
    }
    private func startNewGame() {
        countdownTimer.start()
        Task {
          await viewModel.loadAd()
        }
      }
}








