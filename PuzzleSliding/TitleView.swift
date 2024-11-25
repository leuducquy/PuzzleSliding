//
//  TitleView.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/16/24.
//
import SwiftUI
struct TileView: View {
    let tile: Tile
    let columns: Int
   
    var body: some View {
        ZStack {
            if tile.value != 0 {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.clear)
                    .background(
                        Image("itembackground")
                            .resizable()
                            .scaledToFill()
                           
                    )
                   
                  
                    
                Text("\(tile.value)")
                    .font(.system(size: tileFontSize(for: columns)))
                    .foregroundColor(.white)
            } else {
                Color.clear
            }
        }.padding(0)
       
    }
   
    private func tileFontSize(for columns: Int) -> CGFloat {
           switch columns {
           case 3:
               return 40 // Smaller than title size for 3x3
           case 4:
               return 35 // Smaller than title size for 4x4
           case 5:
               return 30 // Smaller than title size for 5x5
           case 6:
               return 25 // Smaller than title size for 6x6
           case 7:
               return 16 // Smaller than title size for 7x7
           case 8:
               return 14 // Smaller than title size for 8x8
           default:
               return 20 // Default size if none matches
           }
       }
}

