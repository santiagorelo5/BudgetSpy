//
//  CategoryColorPicker.swift
//  BudgetSpy
//

import SwiftUI

/// Grid with the 12 palette colors; the selected one shows a checkmark.
struct CategoryColorPicker: View {
    let selectedColor: CategoryColor
    let onSelect: (CategoryColor) -> Void

    @ScaledMetric private var cellSize: CGFloat = 36

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: cellSize), spacing: 12)], spacing: 12) {
            ForEach(CategoryColor.allCases) { color in
                let isSelected = color == selectedColor
                Button {
                    onSelect(color)
                } label: {
                    Circle()
                        .fill(color.color)
                        .frame(width: cellSize, height: cellSize)
                        .overlay {
                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.body.bold())
                                    .foregroundStyle(.white)
                            }
                        }
                        .padding(3)
                        .overlay {
                            if isSelected {
                                Circle().strokeBorder(color.color, lineWidth: 2)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(color.displayName)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview("Claro") {
    @Previewable @State var color = CategoryColor.default
    Form {
        CategoryColorPicker(selectedColor: color) { color = $0 }
    }
}

#Preview("Oscuro") {
    @Previewable @State var color = CategoryColor.default
    Form {
        CategoryColorPicker(selectedColor: color) { color = $0 }
    }
    .preferredColorScheme(.dark)
}
