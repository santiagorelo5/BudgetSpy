//
//  CategoryFormRoute.swift
//  BudgetSpy
//

import CoreData

/// The four actions of the single category form.
enum CategoryFormRoute: Identifiable {
    case createCategory
    case editCategory(Category)
    case createSubcategory(parent: Category)
    case editSubcategory(Category)

    var id: String {
        switch self {
        case .createCategory: "createCategory"
        case .editCategory(let category): "editCategory-\(category.objectID.uriRepresentation())"
        case .createSubcategory(let parent): "createSubcategory-\(parent.objectID.uriRepresentation())"
        case .editSubcategory(let subcategory): "editSubcategory-\(subcategory.objectID.uriRepresentation())"
        }
    }

    var isSubcategory: Bool {
        switch self {
        case .createCategory, .editCategory: false
        case .createSubcategory, .editSubcategory: true
        }
    }

    var isEditing: Bool {
        switch self {
        case .createCategory, .createSubcategory: false
        case .editCategory, .editSubcategory: true
        }
    }

    /// The record being edited, if any.
    var editedCategory: Category? {
        switch self {
        case .editCategory(let category), .editSubcategory(let category): category
        case .createCategory, .createSubcategory: nil
        }
    }

    /// The category a subcategory belongs to.
    var parent: Category? {
        switch self {
        case .createSubcategory(let parent): parent
        case .editSubcategory(let subcategory): subcategory.parent
        case .createCategory, .editCategory: nil
        }
    }
}
