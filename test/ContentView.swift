//
//  ContentView.swift
//  FinalProject
//
//  Created by Student on 5/22/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(GameModel.self) private var model: GameModel
    
    var body: some View {
        // GeometryReader provides size of enclosing view as parameter "geo"
        // since ZStack stretches to fill screen, geo.size will be width and height of screen
        GeometryReader { geo in
            ZStack {
                Player()
                    .position(model.playerPosition)
                    .onReceive(model.timer) {_ in
                        withAnimation {
                            model.playerGravity()
                        }
                    }

                Obstacle(width: ObstacleConstants.obstacleWidth, height: ObstacleConstants.obstacleHeight, color: .green)
                    .position(model.greenObstaclePosition)
                    .onReceive(model.timer) {_ in
                        if model.greenObstaclePosition.x > 0 {
                            withAnimation {
                                model.moveObstacle(color: .green)
                            }
                        } else {
                            // pass in window size;
                            // no animation on reset
                            model.resetObstacle(windowSize: geo.size, color: .green)
                        }
                    }
                
                Obstacle(width: ObstacleConstants.orangeObstacleWidth, height: model.orangeObstacleHeight, color: .orange)
                    .position(model.orangeObstaclePosition)
                    .onReceive(model.timer) {_ in
                        if model.orangeObstaclePosition.x > 0 {
                            withAnimation {
                                model.moveObstacle(color: .orange)
                            }
                        } else {
                            model.resetObstacle(windowSize: geo.size, color: .orange)
                            
                        }
                    }
                
                if let coin = model.coin {
                    Circle()
                        .fill(.yellow)
                        .frame(width: coin.size, height: coin.size)
                        .position(coin.position)
                }
                
                if let powerUp = model.powerUp {
                    Circle()
                        .fill(.red)
                        .frame(width: powerUp.size, height: powerUp.size)
                        .position(powerUp.position)
                }
                
                ZStack {
                    ForEach(model.stars) { star in
                        StarView(star: star)
                    }
                }
                .onReceive(model.timer) { _ in
                    withAnimation {
                        model.moveStars()
                    }
                    for idx in 0..<model.stars.count {
                        if model.stars[idx].position.x < 0 {
                            model.resetStar(at: idx)
                        }
                    }
                }
                
                Text(model.score, format: .number.rounded(increment: 1.0))
                    .foregroundColor(.white)
                    // place the score in top right corner:
                    // x = 90% of screen width, y = 10% of screen height
                    .position(x: geo.size.width * 0.9, y: geo.size.height * 0.1 )
                    .font(.system(size: 24))
                
                if model.gameOver {
                    Button("Reset") {
                        model.reset()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .background(Color(red: 0.0, green: 0.0, blue: 0.0, opacity: 0.8))  // dark gray
            .gesture(
                TapGesture()
                    .onEnded {
                        if !model.gameOver {
                            withAnimation{
                                model.movePlayerOnTap()
                            }
                        }
                    })
            .onReceive(model.timer) { _ in
                let currentScore = Int(model.score)

                if currentScore % 30 == 0 &&
                   currentScore >= 30 &&
                   model.powerUp == nil &&
                   currentScore != model.lastCoinSpawnScore {
                    
                    model.spawnPowerUp(windowSize: geo.size)
                    model.lastPowerUpSpawnScore = currentScore
                }
                
                if currentScore >= 20 &&
                   currentScore % 20 == 0 &&
                   model.coin == nil &&
                   currentScore != model.lastCoinSpawnScore {

                    model.spawnCoin(windowSize: geo.size)
                    model.lastCoinSpawnScore = currentScore
                }

                model.detectCoinCollision()
                model.detectPowerUpCollision()
                
                withAnimation() {
                    model.moveCoin()
                    model.movePowerUp()
                }
            }
        }
        .edgesIgnoringSafeArea(.all)
    }
}

#Preview {
    ContentView()
        .environment(GameModel())
}

