//
//  CategoryBadge.swift
//  BudgetSpy
//

import SwiftUI

/// White icon inside a circle of the category's color.
struct CategoryBadge: View {
    enum Size {
        case regular, large

        var diameter: CGFloat {
            switch self {
            case .regular: 30
            case .large: 72
            }
        }
    }

    let iconName: String
    let color: CategoryColor
    var size: Size = .regular

    @ScaledMetric private var scale: CGFloat = 1

    var body: some View {
        let diameter = size.diameter * scale
        Image(systemName: iconName)
            .font(.system(size: diameter * 0.5, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: diameter, height: diameter)
            .background(color.color, in: Circle())
            .accessibilityHidden(true)
    }
}

#Preview("Claro") {
    HStack {
        ForEach(CategorySeed.all, id: \.name) { seed in
            CategoryBadge(iconName: seed.iconName, color: seed.color)
        }
        CategoryBadge(iconName: "house.fill", color: .yellow, size: .large)
    }
    .padding()
}

#Preview("Oscuro") {
    HStack {
        ForEach(CategorySeed.all, id: \.name) { seed in
            CategoryBadge(iconName: seed.iconName, color: seed.color)
        }
        CategoryBadge(iconName: "house.fill", color: .yellow, size: .large)
    }
    .padding()
    .preferredColorScheme(.dark)
}
