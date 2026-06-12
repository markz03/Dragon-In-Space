//
//  Coins.swift
//  FinalProject
//
//  Created by Student on 6/12/26.
//

import Foundation

struct Coin: Identifiable {
    let id = UUID()
    var position: CGPoint
    let size: CGFloat = 30
}

