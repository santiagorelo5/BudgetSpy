//
//  CategoryDeletionViewModel.swift
//  BudgetSpy
//

import CoreData
import Observation
import OSLog

/// Confirms and performs the deletion of a category (with its subcategories) or a subcategory.
@Observable
final class CategoryDeletionViewModel {
    private(set) var pendingDeletion: Category?
    var confirmationIsPresented = false
    var errorIsPresented = false

    private let logger = Logger(subsystem: "BudgetSpy", category: "CategoryDeletion")

    /// "Otros" can never be deleted, so it is ignored.
    func requestDeletion(of category: Category) {
        guard !category.isProtected else { return }
        pendingDeletion = category
        confirmationIsPresented = true
    }

    var confirmationTitle: String {
        "¿Eliminar «\(pendingDeletion?.displayName ?? "")»?"
    }

    var confirmationMessage: String {
        let irreversible = "Esta acción no se puede deshacer."
        guard let category = pendingDeletion, !category.isSubcategory else { return irreversible }
        switch category.subcategoryCount {
        case 0: return irreversible
        case 1: return "También se eliminará su subcategoría. \(irreversible)"
        case let count: return "También se eliminarán sus \(count) subcategorías. \(irreversible)"
        }
    }

    /// Deletes the pending category; its subcategories go with it through the Cascade rule.
    func confirm() {
        guard let category = pendingDeletion, let context = category.managedObjectContext else { return }
        pendingDeletion = nil
        confirmationIsPresented = false
        context.delete(category)
        do {
            try context.save()
        } catch {
            logger.error("No se pudo eliminar la categoría: \(error)")
            context.rollback()
            errorIsPresented = true
        }
    }

    func cancel() {
        pendingDeletion = nil
        confirmationIsPresented = false
    }
}
