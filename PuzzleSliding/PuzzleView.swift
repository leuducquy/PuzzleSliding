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
    @State private var showGuide = false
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
            return 4
        }
    }
   
    var tileSize: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
     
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
                
                    .font(.system(size: Constants.dynamicFontSize))
                    .padding(.all,0)
                    .foregroundColor(.white)
                    .frame(width:nil,height: 44)
              Text("\(countdownTimer.timeLeft / 60 > 0 ? "0" : "")\(countdownTimer.timeLeft / 60) : \(countdownTimer.timeLeft % 60)")
                
                    .font(.system(size: Constants.dynamicFontSize))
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
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.3, blendDuration: 0.5)) {
                                                                  game.moveTile(at: index)
                                                              }
                                        if game.checkSolution() {
                                            alertMessage = NSLocalizedString("congratulations", comment: "")
                                            showAlert = true
                                        }
                                    }
                                }
                            }
                    }
                }
                .border(Color.brown, width: 8)
               
                .background(Constants.Colors.WoodColor)
                .padding(0)
                .overlay(
                    showGuide ? Color.black.opacity(0.5).edgesIgnoringSafeArea(.all) : nil
                )
                .overlay(
                    showGuide ? VStack {
                        Text(NSLocalizedString("guideTitle", comment: ""))
                            .font(.title)
                            .padding()
                        
                        ScrollView {
                               Text(NSLocalizedString("guide", comment: ""))
                                   .multilineTextAlignment(.leading)
                                   .padding()
                           }
                        Button(action: {
                            showGuide = false
                        }) {
                            Text(NSLocalizedString("gotIt", comment: ""))
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                                .fontWeight(.bold)
                                .padding()
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.green, Color.blue]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(10)
                        }
                      
                        
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(15)
                    .shadow(radius: 10)
                    : nil
                )
                SpaceView()
              
                HStack
                {
                    Button(action: {
                        
                        countdownTimer.pause()
                        startNewGame()
                    }) {
                        Text("shuffle")
                            .font(.system(size: Constants.dynamicFontSize))
                            .padding(.all, 10)
                            .background(Constants.Colors.WoodColor)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        
                    }
                    .buttonStyle(PlainButtonStyle())
                    .frame(width: nil, height: Constants.dynamicFontSize )
                    
                  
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
                            .font(.system(size: Constants.dynamicFontSize))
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
                Color.clear.frame(height: 40)
            }
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: 20)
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
                    Image("stone-texture-background")
                    
                    
                )
            
            
                .alert(isPresented: $showAlert) {
                    Alert(
                        title: Text(""),
                        message: Text(alertMessage),
                        dismissButton: .default(
                            Text("OK"))
                        
                    )
                    
                } .modifier(NavigationBack())
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showGuide = true
                    }) {
                        Image(systemName: "questionmark.circle")
                                        .font(.title2)
                                        .foregroundColor(.white)
                    }
                }
            }
      

       
    }
    private func startNewGame() {
        countdownTimer.start()
        game.shuffleTiles()
      
      
      
        
      
      }
   

}
#Preview {
    PuzzleView(game: PuzzleGame(level: "3x3"))
}






