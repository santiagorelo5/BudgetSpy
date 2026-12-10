//
//  CategoryFormViewModel.swift
//  BudgetSpy
//

import CoreData
import Observation
import OSLog

/// Single form for creating and editing categories and subcategories.
@Observable
final class CategoryFormViewModel {
    private(set) var draft: CategoryDraft
    /// The name error is shown only after the user edits the name.
    private(set) var nameWasEdited = false
    var saveErrorIsPresented = false

    private let initialDraft: CategoryDraft
    private let route: CategoryFormRoute
    private let siblingNames: [String]
    private let context: NSManagedObjectContext
    private let validator: CategoryValidator
    private let logger = Logger(subsystem: "BudgetSpy", category: "CategoryForm")

    init(route: CategoryFormRoute, context: NSManagedObjectContext, validator: CategoryValidator = CategoryValidator()) {
        let draft = route.editedCategory.map { CategoryDraft(category: $0) } ?? CategoryDraft()
        self.draft = draft
        self.initialDraft = draft
        self.route = route
        self.context = context
        self.validator = validator
        self.siblingNames = Self.siblingNames(for: route, in: context)
    }

    var navigationTitle: String {
        switch route {
        case .createCategory: "Nueva categoría"
        case .editCategory: "Editar categoría"
        case .createSubcategory: "Nueva subcategoría"
        case .editSubcategory: "Editar subcategoría"
        }
    }

    var showsColorPicker: Bool {
        !route.isSubcategory
    }

    /// The draft's color for categories; the parent's color for subcategories.
    var previewColor: CategoryColor {
        route.parent?.categoryColor ?? draft.color
    }

    var saveErrorMessage: String {
        route.isSubcategory
            ? "No se pudo guardar la Subcategoría. Intenta de nuevo."
            : "No se pudo guardar la Categoría. Intenta de nuevo."
    }

    var nameError: CategoryValidationError? {
        validator.error(for: draft, siblingNames: siblingNames, parentName: route.parent?.displayName)
    }

    var visibleNameError: CategoryValidationError? {
        nameWasEdited ? nameError : nil
    }

    var canSave: Bool {
        nameError == nil && !isProtected
    }

    var hasChanges: Bool {
        draft != initialDraft
    }

    func updateName(_ name: String) {
        draft.name = String(name.prefix(CategoryValidator.maximumNameLength))
        nameWasEdited = true
    }

    func select(icon: CategoryIcon) {
        draft.iconName = icon.symbolName
    }

    func select(color: CategoryColor) {
        guard showsColorPicker else { return }
        draft.color = color
    }

    /// Returns `true` when the category was saved; on failure it shows the save error.
    @discardableResult
    func save() -> Bool {
        guard canSave else { return false }
        let category = route.editedCategory ?? Category(context: context)
        category.name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        category.iconName = draft.iconName
        if let parent = route.parent {
            category.parent = parent
            category.colorName = nil
        } else {
            category.colorName = draft.color.rawValue
        }

        do {
            try context.save()
            return true
        } catch {
            logger.error("No se pudo guardar la categoría: \(error)")
            context.rollback()
            saveErrorIsPresented = true
            return false
        }
    }

    /// "Otros" is never offered for editing; this guards against it anyway.
    private var isProtected: Bool {
        route.editedCategory?.isProtected ?? false
    }

    private static func siblingNames(for route: CategoryFormRoute, in context: NSManagedObjectContext) -> [String] {
        let edited = route.editedCategory
        let siblings: [Category]
        if let parent = route.parent {
            siblings = (parent.children as? Set<Category>).map(Array.init) ?? []
        } else {
            let request: NSFetchRequest<Category> = Category.fetchRequest()
            request.predicate = NSPredicate(format: "parent == nil")
            siblings = (try? context.fetch(request)) ?? []
        }
        return siblings.filter { $0 != edited }.map(\.displayName)
    }
}
