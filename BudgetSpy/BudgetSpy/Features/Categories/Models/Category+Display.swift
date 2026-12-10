//
//  Category+Display.swift
//  BudgetSpy
//

import CoreData

extension Category {
    var displayName: String {
        name ?? ""
    }

    var icon: CategoryIcon {
        CategoryIcon.named(iconName) ?? .default
    }

    /// Subcategories have no color of their own: they always use their category's.
    var categoryColor: CategoryColor {
        CategoryColor(token: parent?.colorName ?? colorName)
    }

    /// "Otros" cannot be edited, deleted or given subcategories.
    var isProtected: Bool {
        seedKey == CategorySeed.otherKey
    }

    var isSubcategory: Bool {
        parent != nil
    }

    var subcategoryCount: Int {
        children?.count ?? 0
    }

    static func findOther(in context: NSManagedObjectContext) throws -> Category? {
        let request: NSFetchRequest<Category> = Category.fetchRequest()
        request.predicate = NSPredicate(format: "seedKey == %@", CategorySeed.otherKey)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }
}

/// Alphabetical order that ignores case and accents, supported by the SQLite store.
enum CategorySort {
    static let byName = NSSortDescriptor(
        key: "name",
        ascending: true,
        selector: #selector(NSString.localizedStandardCompare(_:))
    )
}

#if DEBUG
extension Category {
    /// Finds a seeded category or subcategory by name, for previews.
    static func preview(named name: String) -> Category? {
        let request: NSFetchRequest<Category> = Category.fetchRequest()
        request.predicate = NSPredicate(format: "name == %@", name)
        request.fetchLimit = 1
        return try? PersistenceController.preview.container.viewContext.fetch(request).first
    }
}
#endif
