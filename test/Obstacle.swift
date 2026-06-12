import SwiftUI

struct ObstacleConstants {
    static let obstacleWidth = 35.0
    static let obstacleHeight = 175.0
    static let orangeObstacleWidth = 50.0    
}

struct Obstacle: View {
    let width: Double
    let height: Double
    let color: Color
    
    var body: some View {
        Rectangle()
            .frame(width: width, height: height)
            .foregroundColor(color)
    }
}

#Preview {
    Obstacle(width: ObstacleConstants.obstacleWidth, height: ObstacleConstants.obstacleHeight, color: .green)
}
