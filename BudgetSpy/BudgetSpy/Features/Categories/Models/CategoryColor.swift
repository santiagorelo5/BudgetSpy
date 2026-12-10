//
//  CategoryColor.swift
//  BudgetSpy
//

import SwiftUI

/// Fixed palette of a category. Stored as its raw token; resolved with system colors so it adapts to light and dark mode.
enum CategoryColor: String, CaseIterable, Identifiable {
    case red, orange, yellow, green, mint, teal, blue, indigo, purple, pink, brown, gray

    static let `default`: CategoryColor = .red

    /// An unknown token resolves to gray so a category never shows without color.
    init(token: String?) {
        self = token.flatMap(CategoryColor.init(rawValue:)) ?? .gray
    }

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .red: "Rojo"
        case .orange: "Naranja"
        case .yellow: "Amarillo"
        case .green: "Verde"
        case .mint: "Menta"
        case .teal: "Turquesa"
        case .blue: "Azul"
        case .indigo: "Índigo"
        case .purple: "Morado"
        case .pink: "Rosa"
        case .brown: "Marrón"
        case .gray: "Gris"
        }
    }

    var color: Color {
        switch self {
        case .red: .red
        case .orange: .orange
        case .yellow: .yellow
        case .green: .green
        case .mint: .mint
        case .teal: .teal
        case .blue: .blue
        case .indigo: .indigo
        case .purple: .purple
        case .pink: .pink
        case .brown: .brown
        case .gray: .gray
        }
    }
}
