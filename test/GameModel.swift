import Foundation
import SwiftUI
import Combine

struct ModelConstants {
    static let playerStart = CGPoint(x: 100, y: 0)
    static let greenObstacleStart = CGPoint(x: 0, y: 0)
    static let orangeObstacleStart = CGPoint(x: 0, y: 0)
    static let gravityChangeAmt = 20.0
    static let playerMoveAmt = 100.0
    static let obstacleMoveAmt = 20.0
    static var orangeObstacleMoveAmt = CGFloat.random(in: 10...30)
    
}

@Observable
class GameModel {
    private(set) var playerPosition = ModelConstants.playerStart
    private(set) var greenObstaclePosition = ModelConstants.greenObstacleStart
    var orangeObstacleHeight: CGFloat = CGFloat.random(in: 75...150)
    private(set) var orangeObstaclePosition = CGPoint(x: 300, y: 300)
    private var orangeY: [CGFloat] = []
    private(set) var gameOver = false
    private(set) var score = 0.0
    private(set) var timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    private(set) var stars: [Star] = []
    var reverseGravity = false
    var powerUp: PowerUp? = nil
    var coin: Coin? = nil
    var lastCoinSpawnScore: Int = 0
    var lastPowerUpSpawnScore: Int = 0
    
    init() {
        generateStars(count: 75)

        orangeY = [
            orangeObstacleHeight / 2,
            393 - orangeObstacleHeight / 2
        ]

        orangeObstaclePosition = CGPoint(
            x: 700,
            y: Bool.random()
                ? orangeObstacleHeight / 2
                : 393 - orangeObstacleHeight / 2
        )
    }
    
    
    func generateStars(count: Int) {
        var newStars: [Star] = []
        for _ in 0..<count {
            let randomX = CGFloat.random(in: 0...852) // Screen width bounds
            let randomY = CGFloat.random(in: 0...393) // Screen height bounds
            let randomSize = CGFloat.random(in: 1.0...5.0)
            let randomSpeed = CGFloat.random(in: 10.0...50.0)
            
            newStars.append(Star(
                position: CGPoint(x: randomX, y: randomY),
                size: randomSize,
                speed: randomSpeed
            ))
        }
        self.stars = newStars
    }
    
    func spawnPowerUp(windowSize: CGSize) {
        let x = CGFloat.random(in: 300...windowSize.width)
        let y = CGFloat.random(in: 50...windowSize.height - 50)
        powerUp = PowerUp(position: CGPoint(x: x, y: y))
    }
    
    func spawnCoin(windowSize: CGSize) {
        let x = CGFloat.random(in: 300...windowSize.width)
        let y = CGFloat.random(in: 50...windowSize.height - 50)
        coin = Coin(position: CGPoint(x: x, y: y))
    }
    
    func moveStars() {
        for idx in stars.indices {
            stars[idx].position.x -= stars[idx].speed
        }
    }
    
    func movePowerUp() {
        guard var p = powerUp else { return }
        p.position.x -= 15
        powerUp = p

        if p.position.x < -50 {
            powerUp = nil
        }
    }
    
    func moveCoin() {
        guard var c = coin else { return }
        c.position.x -= 15
        coin = c
        
        if c.position.x < -50 {
            coin = nil
        }
    }
    
    func playerGravity() {
        
        if reverseGravity {
            playerPosition.y -= ModelConstants.gravityChangeAmt
        }
        else {
            playerPosition.y += ModelConstants.gravityChangeAmt
        }

        if playerPosition.y > 375 {
            playerPosition.y = 375
        }

        if playerPosition.y < 17 {
            playerPosition.y = 17
        }
    }
    
    func movePlayerOnTap() {
        if reverseGravity {
            playerPosition.y = max(17, playerPosition.y + ModelConstants.playerMoveAmt)

        }
        else {
            playerPosition.y = max(17, playerPosition.y - ModelConstants.playerMoveAmt)

        }
    }
    
    func moveObstacle(color: Color) {
        if (color == .green) {
            greenObstaclePosition.x -= ModelConstants.obstacleMoveAmt
        }
        else if (color == .orange) {
            orangeObstaclePosition.x -= ModelConstants.orangeObstacleMoveAmt
        }
        
        detectCollision();
        score += 0.1
    }
    
    
    func resetObstacle(windowSize: CGSize, color: Color) {
        if (color == .green) {
            let resetXGreen = windowSize.width + ObstacleConstants.obstacleWidth
            greenObstaclePosition.x = resetXGreen
            let yMin = ObstacleConstants.obstacleHeight / 2
            let yMax = windowSize.height - yMin
            let resetY = CGFloat.random(in: yMin...yMax)
            greenObstaclePosition.y = resetY
        }
        if (color == .orange) {
            let resetXOrange = windowSize.width + ObstacleConstants.orangeObstacleWidth
            orangeObstaclePosition.x = resetXOrange
            ModelConstants.orangeObstacleMoveAmt = CGFloat.random(in: 10...30)
            self.orangeObstacleHeight = CGFloat.random(in: 75...150)
            orangeObstaclePosition.y = Bool.random()
                ? self.orangeObstacleHeight / 2
                : windowSize.height - self.orangeObstacleHeight / 2
        }
        
    }
    
    func resetStar(at index: Int) {
        stars[index].position.x = 852
        stars[index].position.y = CGFloat.random(in: 0...393)
    }
    
    func reset() {
        // Reset timer
        timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

        // Reset player
        playerPosition = CGPoint(x: 100, y: 100)

        // Reset obstacles
        greenObstaclePosition.x = 1000
        orangeObstaclePosition.x = 1000

        // Reset orange obstacle height + Y position
        orangeObstacleHeight = CGFloat.random(in: 90...200)
        orangeObstaclePosition.y = orangeObstacleHeight / 2

        // Reset score + game state
        gameOver = false
        score = 0

        // Reset gravity
        reverseGravity = false

        // Remove any active power-up/coins
        powerUp = nil
        coin = nil
        
    }

    
    private func detectCollision() {
        if intersects(player: playerPosition,
                      playerSize: PlayerConstants.playerSize,
                      obstacle: greenObstaclePosition,
                      obstacleSize: CGSize(width: ObstacleConstants.obstacleWidth,
                                           height: ObstacleConstants.obstacleHeight)) ||
           intersects(player: playerPosition,
                      playerSize: PlayerConstants.playerSize,
                      obstacle: orangeObstaclePosition,
                      obstacleSize: CGSize(width: ObstacleConstants.orangeObstacleWidth,
                                           height: self.orangeObstacleHeight)) {
            
            stopTimer()
            gameOver = true
        }
    }

    private func intersects(player: CGPoint,
                            playerSize: CGSize,
                            obstacle: CGPoint,
                            obstacleSize: CGSize) -> Bool {
        
        let playerRect = CGRect(
            x: player.x - playerSize.width / 2,
            y: player.y - playerSize.height / 2,
            width: playerSize.width,
            height: playerSize.height
        )
        
        let obstacleRect = CGRect(
            x: obstacle.x - obstacleSize.width / 2,
            y: obstacle.y - obstacleSize.height / 2,
            width: obstacleSize.width,
            height: obstacleSize.height
        )
        
        return playerRect.intersects(obstacleRect)
    }
    
    func detectCoinCollision() {
        guard let c = coin else { return }

        let playerRect = CGRect(
            x: playerPosition.x - PlayerConstants.playerSize.width / 2,
            y: playerPosition.y - PlayerConstants.playerSize.height / 2,
            width: PlayerConstants.playerSize.width,
            height: PlayerConstants.playerSize.height
        )

        let CoinRect = CGRect(
            x: c.position.x - c.size / 2,
            y: c.position.y - c.size / 2,
            width: c.size,
            height: c.size
        )

        if playerRect.intersects(CoinRect) {
            score += 10
            coin = nil
        }
    }
    
    func detectPowerUpCollision() {
        guard let p = powerUp else { return }

        let playerRect = CGRect(
            x: playerPosition.x - PlayerConstants.playerSize.width / 2,
            y: playerPosition.y - PlayerConstants.playerSize.height / 2,
            width: PlayerConstants.playerSize.width,
            height: PlayerConstants.playerSize.height
        )

        let powerRect = CGRect(
            x: p.position.x - p.size / 2,
            y: p.position.y - p.size / 2,
            width: p.size,
            height: p.size
        )

        if playerRect.intersects(powerRect) {
            activateGravityFlip()
            powerUp = nil
        }
    }
    
    func activateGravityFlip() {
        reverseGravity.toggle()
    }
    
    private func stopTimer() {
        timer.upstream.connect().cancel()
    }
}
