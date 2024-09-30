//
//  TitleView.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/16/24.
//
import SwiftUI
struct TileView: View {
    let tile: Tile
    
    var body: some View {
        ZStack {
            if tile.value != 0 {
                RoundedRectangle(cornerRadius: 10).fill(Color.clear).background(
                    Image("itembackground")
                      
                )
                    
                Text("\(tile.value)")
                    .font(.largeTitle)
                    .foregroundColor(.white)
            } else {
                Color.clear
            }
        }
        .frame(width: 80, height: 80)
    }
}

