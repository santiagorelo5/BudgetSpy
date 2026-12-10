//
//  CategoryIconPicker.swift
//  BudgetSpy
//

import SwiftUI

/// Grid with the fixed catalog of icons; the selected one is highlighted with the category's color.
struct CategoryIconPicker: View {
    let selectedIconName: String
    let color: CategoryColor
    let onSelect: (CategoryIcon) -> Void

    @ScaledMetric private var cellSize: CGFloat = 44

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: cellSize), spacing: 8)], spacing: 8) {
            ForEach(CategoryIcon.all) { icon in
                let isSelected = icon.symbolName == selectedIconName
                Button {
                    onSelect(icon)
                } label: {
                    Image(systemName: icon.symbolName)
                        .font(.title3)
                        .foregroundStyle(isSelected ? .white : color.color)
                        .frame(width: cellSize, height: cellSize)
                        .background(isSelected ? color.color : Color(.tertiarySystemFill), in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(icon.accessibilityName)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview("Claro") {
    @Previewable @State var iconName = CategoryIcon.default.symbolName
    Form {
        CategoryIconPicker(selectedIconName: iconName, color: .blue) { iconName = $0.symbolName }
    }
}

#Preview("Oscuro") {
    @Previewable @State var iconName = CategoryIcon.default.symbolName
    Form {
        CategoryIconPicker(selectedIconName: iconName, color: .blue) { iconName = $0.symbolName }
    }
    .preferredColorScheme(.dark)
}
