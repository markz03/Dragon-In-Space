import SwiftUI

struct PlayerConstants {
    static let cellSize: CGFloat = 5
    
    static let cells: [[Color]] = [[.yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow],
                                   [.yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow],
                                   [.yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow],
                                   [.yellow, .yellow, .black, .yellow, .yellow, .yellow, .black, .yellow, .yellow],
                                   [.yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow, .yellow],
                                   [.yellow, .white, .yellow, .white, .white, .white, .yellow, .white, .yellow],
                                   [.white, .white, .white, .white, .white, .white, .white, .white, .white],
                                   [.white, .white, .white, .white, .white, .white, .white, .white, .white]]
    
    // computed property
    static var playerSize: CGSize {
        let w = CGFloat(cells.count) * cellSize
        let h = CGFloat(cells[0].count) * cellSize
        return CGSize(width: w, height: h)
    }
}

struct Player: View {
    @Environment(GameModel.self) private var model
    
    var body: some View {
        let rows = PlayerConstants.cells.count
        let cols = PlayerConstants.cells[0].count
        VStack (spacing: 0) {
            ForEach((0 ..< rows), id: \.self) { row in
                HStack (spacing: 0) {
                    ForEach((0 ..< cols), id: \.self) { col in
                        VStack (spacing: 0) {
                            Pixel(size: PlayerConstants.cellSize, color: PlayerConstants.cells[row][col])
                        }
                    }
                }
            }
        }
        .rotationEffect(.degrees(model.reverseGravity ? 180 : 0))
        .animation(.easeInOut(duration: 0.25), value: model.reverseGravity)
    }
}

#Preview {
    Player()
}
