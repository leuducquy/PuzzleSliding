//
//  FireEffect.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 11/25/24.
//

import SwiftUI

struct FireEffect: View {
    @State private var animate = false
    var tileSize: CGFloat
    var tilePosition: CGPoint // Pass the tile position to the FireEffect

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.red, .orange, .yellow],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: tileSize * 0.8, height: tileSize * 0.8)
                .scaleEffect(animate ? 1.5 : 1.0)
                .opacity(animate ? 0.0 : 0.5)
                .position(tilePosition) // Position the effect at the tile's center
                .animation(
                    Animation.easeOut(duration: 0.5)
                        .repeatForever(autoreverses: false),
                    value: animate
                )
        }
        .onAppear {
            animate.toggle()
        }
    }
}

