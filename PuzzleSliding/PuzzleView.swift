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
    private func TopView() -> some View {
        return AnyView(VStack{
            Text("\(NSLocalizedString("points", comment: "")) \(game.points)")
            
                .font(.system(size: Constants.dynamicFontSize))
                .padding(.all,0)
                .foregroundColor(.white)
                .frame(width:nil,height: 44)
          Text("\(countdownTimer.timeLeft / 60 > 0 ? "0" : "")\(countdownTimer.timeLeft / 60) : \(countdownTimer.timeLeft % 60 > 9 ? "" : "0")\(countdownTimer.timeLeft % 60 ) ")
            
                .font(.system(size: Constants.dynamicFontSize))
                .padding(.all,10)
                .foregroundColor(.white)
                .frame(width:nil,height: 20)
        })
    }
    private func GridView() -> some View {
        return AnyView( LazyVGrid(columns: Array(repeating: GridItem(.flexible(),spacing: 0), count: columns), spacing: 0) {
            ForEach(game.tiles) { tile in
                ZStack {
                           GeometryReader { geometry in
                               TileView(tile: tile, columns: columns)
                                   .frame(width: tileSize + 1, height: tileSize + 1)
                                   .background(
                                       tile.isMoving
                                           ? FireEffect(tileSize: tileSize, tilePosition: CGPoint(x: geometry.frame(in: .local).midX, y: geometry.frame(in: .local).midY))
                                           : nil
                                   )
                           }
                           .frame(width: tileSize, height: tileSize)
                       }
                    .onTapGesture {
                        
                        if tile.value != 0 {
                            
                            if let index = game.tiles.firstIndex(where: { $0.id == tile.id }) {
                              
                                                          game.moveTile(at: index)
                                SoundManager.shared.playSound(named: "tick_tok")
                                                 
                                if game.checkSolution() {
                                    alertMessage = NSLocalizedString("congratulations", comment: "")
                                    showAlert = true
                                }
                            }
                        }
                    }
            }
        }.clipped()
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
        ))
    }
    private func ButtonAdsRemove() -> some View {
        if !Constants.isAdsRemoved{
            return  AnyView (NavigationLink(destination: PurchaseView())
            {
                
                TextAdsView(textTitle: NSLocalizedString("removeAds", comment: ""))
               
            }.buttonStyle(.bordered)
              
               
                .simultaneousGesture(TapGesture().onEnded {
                    print("NavigationLink tapped")
                }))
            
        }else{
            return AnyView(EmptyView())
        }
    }
    private func BannerViewAds() -> some View {
        if !Constants.isAdsRemoved{
            // Integrating the BannerAdView at the bottom
           return AnyView(BannerAdView().frame(minWidth: 0, maxWidth: GADAdSizeBanner.size.width, minHeight: 0, maxHeight: 50)
                .frame(width: GADAdSizeBanner.size.width, height: GADAdSizeBanner.size.height))
        }else{
            return AnyView(EmptyView().frame(width: 0, height: 0))
    }
        
    }
    private func StartNewGameButton() ->some View {
        return AnyView(
            Button(action: {
                
                countdownTimer.stopTimer()
                startNewGame()
            }) {
                Text(NSLocalizedString("newGame", comment: ""))
                    .font(.system(size: Constants.dynamicFontSize))
                    .padding(.all, 10)
                    .background(Constants.Colors.WoodColor)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                
            }
            .buttonStyle(PlainButtonStyle())
            .frame(width: nil, height: Constants.dynamicFontSize )
            )
       
    }
        
    private func GroupBottomButton() ->some View {
        return AnyView(
            HStack
                          {
                              Button(action: {
                                  
                                  countdownTimer.pause()
                                  startNewGame()
                              }) {
                                  Text(NSLocalizedString("shuffle", comment: ""))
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
                          })
    }
    private func startNewGame() {
        countdownTimer.start()
        game.shuffleTiles()
      
      
      
        
      
      }
    var body: some View {
     
            
            VStack(spacing: 0)  {
               
                BannerViewAds()
                
                
                
               
                TopView()
              
                SpaceView()
                GridView()
                SpaceView()
                Group {
                    if countdownTimer.isComplete {
                        StartNewGameButton()
                    } else {
                        GroupBottomButton()
                    }
                }
             
                SpaceView()
                
                ButtonAdsRemove()
              
                SpaceView()
            }.safeAreaInset(edge: .top) {
                Color.clear.frame(height: 40)
            }
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: 20)
            } .navigationViewStyle(StackNavigationViewStyle())
                .onAppear {
                    
                    if !countdownTimer.isComplete{
                        countdownTimer.resumeTimer()
                      
                    }
               
                }
                .onDisappear {
                    countdownTimer.pause()
                 
                  
               
                }
                .onChange(of: countdownTimer.isComplete) { newValue in
                    showGameOverAlert = newValue
                    if(newValue){
                        alertMessage =  NSLocalizedString("keepTrying", comment: "")
                        showAlert = true
                    }
                 
                   
                }
                .background(
                    Image("stone-texture-background")
                    
                    
                )
            
            
                .alert(isPresented: $showAlert) {
                    Alert(
                        title: Text(""),
                        message: Text(alertMessage),
                        dismissButton: .default(
                            Text("OK"),action: {
                                if(showGameOverAlert){
                                    SoundManager.shared.playSound(named: "win_sound")
                                    viewModel.showAd()
                                }
                            })
                        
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
   
   

}
#Preview {
    PuzzleView(game: PuzzleGame(level: "3x3"))
}






