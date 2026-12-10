//
//  CategoryValidator.swift
//  BudgetSpy
//

import Foundation

enum CategoryValidationError: Equatable {
    case emptyName
    case duplicateCategory
    case duplicateSubcategory(categoryName: String)

    var message: String {
        switch self {
        case .emptyName: "El nombre es obligatorio"
        case .duplicateCategory: "Ya existe una Categoría con ese nombre"
        case .duplicateSubcategory(let categoryName): "Ya existe esa Subcategoría en \(categoryName)"
        }
    }
}

/// Name rules of categories and subcategories; the only source of the form's validation errors.
struct CategoryValidator {
    static let maximumNameLength = 30

    /// - Parameters:
    ///   - siblingNames: names of the other categories, or of the other subcategories of the same category,
    ///     excluding the record being edited.
    ///   - parentName: the category's name when validating a subcategory; `nil` for categories.
    func error(for draft: CategoryDraft, siblingNames: [String], parentName: String?) -> CategoryValidationError? {
        let key = Self.comparisonKey(draft.name)
        if key.isEmpty {
            return .emptyName
        }
        guard siblingNames.contains(where: { Self.comparisonKey($0) == key }) else { return nil }
        if let parentName {
            return .duplicateSubcategory(categoryName: parentName)
        }
        return .duplicateCategory
    }

    /// Ignores case, accents and surrounding whitespace.
    static func comparisonKey(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "es_CO"))
    }
}
