//
//  CategoryDeletionViewModelTests.swift
//  BudgetSpyTests
//

import CoreData
import Testing
@testable import BudgetSpy

@MainActor
struct CategoryDeletionViewModelTests {
    private let context = makeInMemoryContext()
    private let viewModel = CategoryDeletionViewModel()

    private func category(named name: String) throws -> BudgetSpy.Category {
        try #require(try fetchAll(BudgetSpy.Category.self, in: context).first { $0.name == name })
    }

    private func exists(_ name: String) throws -> Bool {
        try fetchAll(BudgetSpy.Category.self, in: context).contains { $0.name == name }
    }

    @Test func deletingACategoryCascadesToItsSubcategories() throws {
        context.delete(try category(named: "Deporte"))
        try context.save()

        #expect(try exists("Gym") == false)
        #expect(try exists("Terapia") == false)
    }

    @Test func otherIsNeverPending() throws {
        viewModel.requestDeletion(of: try category(named: "Otros"))

        #expect(viewModel.pendingDeletion == nil)
        #expect(viewModel.confirmationIsPresented == false)
    }

    @Test func messageWarnsAboutSeveralSubcategories() throws {
        viewModel.requestDeletion(of: try category(named: "Deporte"))

        #expect(viewModel.confirmationIsPresented)
        #expect(viewModel.confirmationTitle == "¿Eliminar «Deporte»?")
        #expect(viewModel.confirmationMessage == "También se eliminarán sus 2 subcategorías. Esta acción no se puede deshacer.")
    }

    @Test func messageWarnsAboutASingleSubcategory() throws {
        context.delete(try category(named: "Ropa"))
        try context.save()

        viewModel.requestDeletion(of: try category(named: "Compras"))

        #expect(viewModel.confirmationMessage == "También se eliminará su subcategoría. Esta acción no se puede deshacer.")
    }

    @Test func messageDoesNotMentionSubcategoriesWhenThereAreNone() throws {
        let pets = BudgetSpy.Category(context: context)
        pets.name = "Mascotas"
        pets.iconName = "pawprint.fill"
        pets.colorName = "orange"
        try context.save()

        viewModel.requestDeletion(of: pets)
        #expect(viewModel.confirmationMessage == "Esta acción no se puede deshacer.")

        viewModel.requestDeletion(of: try category(named: "Bar"))
        #expect(viewModel.confirmationMessage == "Esta acción no se puede deshacer.")
    }

    @Test func confirmDeletesTheCategoryAndItsSubcategories() throws {
        viewModel.requestDeletion(of: try category(named: "Deporte"))
        viewModel.confirm()

        #expect(viewModel.pendingDeletion == nil)
        #expect(viewModel.errorIsPresented == false)
        #expect(try exists("Deporte") == false)
        #expect(try exists("Gym") == false)
        #expect(try exists("Terapia") == false)
    }

    @Test func deletingASubcategoryKeepsTheOthers() throws {
        let food = try category(named: "Comida")
        viewModel.requestDeletion(of: try category(named: "Bar"))
        viewModel.confirm()

        let remaining = (food.children as? Set<BudgetSpy.Category>)?.map(\.displayName).sorted()
        #expect(remaining == ["Restaurante", "Salidas"])
    }

    @Test func cancelChangesNothing() throws {
        viewModel.requestDeletion(of: try category(named: "Casa"))
        viewModel.cancel()

        #expect(viewModel.pendingDeletion == nil)
        #expect(try exists("Casa"))
        #expect(try category(named: "Casa").subcategoryCount == 3)
    }

    @Test func deletionErrorRollsBackAndShowsTheAlert() throws {
        viewModel.requestDeletion(of: try category(named: "Casa"))
        // An account without its required attributes makes the save fail.
        _ = Account(context: context)

        viewModel.confirm()

        #expect(viewModel.errorIsPresented)
        #expect(try exists("Casa"))
        #expect(try category(named: "Casa").subcategoryCount == 3)
    }
}
