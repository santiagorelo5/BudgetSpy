//
//  CategoryDraft.swift
//  BudgetSpy
//

/// Values being edited in the category form. `color` is ignored for subcategories.
struct CategoryDraft: Equatable {
    var name = ""
    var iconName = CategoryIcon.default.symbolName
    var color = CategoryColor.default
}

extension CategoryDraft {
    init(category: Category) {
        self.init(
            name: category.displayName,
            iconName: category.icon.symbolName,
            color: category.categoryColor
        )
    }
}
