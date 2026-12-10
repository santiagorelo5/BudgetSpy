//
//  CategoryFormViewModelTests.swift
//  BudgetSpyTests
//

import CoreData
import Testing
@testable import BudgetSpy

@MainActor
struct CategoryFormViewModelTests {
    private let context = makeInMemoryContext()

    private func category(named name: String) throws -> BudgetSpy.Category {
        try #require(try fetchAll(BudgetSpy.Category.self, in: context).first { $0.name == name })
    }

    @Test func createStartsWithDefaultsAndCannotSave() {
        let viewModel = CategoryFormViewModel(route: .createCategory, context: context)

        #expect(viewModel.draft.iconName == CategoryIcon.all[0].symbolName)
        #expect(viewModel.draft.color == .red)
        #expect(viewModel.canSave == false)
        #expect(viewModel.hasChanges == false)
        #expect(viewModel.visibleNameError == nil)
        #expect(viewModel.nameError == .emptyName)
    }

    @Test func nameIsTruncatedToThirtyCharacters() {
        let viewModel = CategoryFormViewModel(route: .createCategory, context: context)
        viewModel.updateName(String(repeating: "a", count: 31))
        #expect(viewModel.draft.name.count == 30)
    }

    @Test func errorIsVisibleOnlyAfterEditingTheName() {
        let viewModel = CategoryFormViewModel(route: .createCategory, context: context)
        #expect(viewModel.visibleNameError == nil)

        viewModel.updateName("casa")
        #expect(viewModel.visibleNameError == .duplicateCategory)

        viewModel.updateName("  ")
        #expect(viewModel.visibleNameError == .emptyName)
    }

    @Test func hasChangesFollowsTheDraft() throws {
        let viewModel = CategoryFormViewModel(route: .editCategory(try category(named: "Casa")), context: context)
        #expect(viewModel.hasChanges == false)
        #expect(viewModel.canSave)

        viewModel.select(color: .green)
        #expect(viewModel.hasChanges)

        viewModel.select(color: .yellow)
        #expect(viewModel.hasChanges == false)
    }

    @Test func titlesAndColorPickerDependOnTheRoute() throws {
        let home = try category(named: "Casa")
        let rent = try category(named: "Alquiler")
        let cases: [(CategoryFormRoute, String, Bool)] = [
            (.createCategory, "Nueva categoría", true),
            (.editCategory(home), "Editar categoría", true),
            (.createSubcategory(parent: home), "Nueva subcategoría", false),
            (.editSubcategory(rent), "Editar subcategoría", false),
        ]
        for (route, title, showsColorPicker) in cases {
            let viewModel = CategoryFormViewModel(route: route, context: context)
            #expect(viewModel.navigationTitle == title)
            #expect(viewModel.showsColorPicker == showsColorPicker)
        }
    }

    @Test func subcategoryPreviewUsesTheParentColor() throws {
        let viewModel = CategoryFormViewModel(route: .createSubcategory(parent: try category(named: "Casa")), context: context)
        #expect(viewModel.previewColor == .yellow)
    }

    @Test func createCategorySavesTheTrimmedName() throws {
        let viewModel = CategoryFormViewModel(route: .createCategory, context: context)
        viewModel.updateName("  Mascotas  ")
        viewModel.select(icon: try #require(CategoryIcon.named("pawprint.fill")))
        viewModel.select(color: .orange)

        #expect(viewModel.save())

        let pets = try category(named: "Mascotas")
        #expect(pets.iconName == "pawprint.fill")
        #expect(pets.colorName == "orange")
        #expect(pets.parent == nil)
        #expect(pets.subcategoryCount == 0)
    }

    @Test func createSubcategoryAssignsTheParentWithoutColor() throws {
        let home = try category(named: "Casa")
        let viewModel = CategoryFormViewModel(route: .createSubcategory(parent: home), context: context)
        viewModel.updateName("Internet")
        viewModel.select(icon: try #require(CategoryIcon.named("wifi")))

        #expect(viewModel.save())

        let internet = try category(named: "Internet")
        #expect(internet.parent == home)
        #expect(internet.colorName == nil)
        #expect(internet.categoryColor == .yellow)
    }

    @Test func duplicateSubcategoryCannotBeSaved() throws {
        let viewModel = CategoryFormViewModel(route: .createSubcategory(parent: try category(named: "Casa")), context: context)
        viewModel.updateName("servicios")

        #expect(viewModel.visibleNameError == .duplicateSubcategory(categoryName: "Casa"))
        #expect(viewModel.save() == false)
    }

    @Test func editCategoryUpdatesNameIconAndColorOfItsSubcategories() throws {
        let home = try category(named: "Casa")
        let viewModel = CategoryFormViewModel(route: .editCategory(home), context: context)
        #expect(viewModel.draft == CategoryDraft(name: "Casa", iconName: "house.fill", color: .yellow))

        viewModel.updateName("Hogar")
        viewModel.select(icon: try #require(CategoryIcon.named("leaf.fill")))
        viewModel.select(color: .green)
        #expect(viewModel.save())

        #expect(home.name == "Hogar")
        #expect(home.iconName == "leaf.fill")
        #expect(home.colorName == "green")
        let children = try #require(home.children as? Set<BudgetSpy.Category>)
        #expect(children.count == 3)
        #expect(children.allSatisfy { $0.categoryColor == .green })
    }

    @Test func editSubcategoryKeepsItsParent() throws {
        let gym = try category(named: "Gym")
        let sport = try #require(gym.parent)
        let viewModel = CategoryFormViewModel(route: .editSubcategory(gym), context: context)
        viewModel.updateName("GYM")
        #expect(viewModel.canSave)

        viewModel.updateName("Gimnasio")
        #expect(viewModel.save())

        #expect(gym.name == "Gimnasio")
        #expect(gym.parent == sport)
        #expect(gym.colorName == nil)
    }

    @Test func editingOtherDoesNotSave() throws {
        let other = try category(named: "Otros")
        let viewModel = CategoryFormViewModel(route: .editCategory(other), context: context)
        viewModel.updateName("Varios")

        #expect(viewModel.canSave == false)
        #expect(viewModel.save() == false)
        #expect(other.name == "Otros")
    }

    @Test func saveErrorRollsBackAndShowsTheAlert() throws {
        let viewModel = CategoryFormViewModel(route: .createCategory, context: context)
        viewModel.updateName("Mascotas")
        // An account without its required attributes makes the save fail.
        _ = Account(context: context)

        #expect(viewModel.save() == false)

        #expect(viewModel.saveErrorIsPresented)
        #expect(viewModel.saveErrorMessage == "No se pudo guardar la Categoría. Intenta de nuevo.")
        #expect(viewModel.draft.name == "Mascotas")
        #expect(context.hasChanges == false)
        #expect(try fetchAll(BudgetSpy.Category.self, in: context).contains { $0.name == "Mascotas" } == false)
    }

    @Test func subcategorySaveErrorMessage() throws {
        let viewModel = CategoryFormViewModel(route: .createSubcategory(parent: try category(named: "Casa")), context: context)
        #expect(viewModel.saveErrorMessage == "No se pudo guardar la Subcategoría. Intenta de nuevo.")
    }
}
