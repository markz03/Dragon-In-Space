//
//  StarView.swift
//  FinalProject
//
//  Created by Student on 5/29/26.
//

import SwiftUI

struct StarView: View {
    let star: Star

    var body: some View {
        Pixel(size: star.size, color: .white)
            .position(star.position)
    }
}

#Preview {
    StarView(star: Star(position: CGPoint(x: 200, y: 300), size: 20.0, speed: 2.0))
}
