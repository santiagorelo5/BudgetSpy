//
//  CategoryValidatorTests.swift
//  BudgetSpyTests
//

import Testing
@testable import BudgetSpy

struct CategoryValidatorTests {
    private let validator = CategoryValidator()
    private let categoryNames = ["Casa", "Comida", "Compras", "Deporte", "Otros", "Vehículo"]

    private func categoryError(_ name: String, siblings: [String]? = nil) -> CategoryValidationError? {
        validator.error(for: CategoryDraft(name: name), siblingNames: siblings ?? categoryNames, parentName: nil)
    }

    @Test(arguments: ["", "   "])
    func emptyNameIsRequired(name: String) {
        #expect(categoryError(name) == .emptyName)
        #expect(CategoryValidationError.emptyName.message == "El nombre es obligatorio")
    }

    @Test func validNameHasNoError() {
        #expect(categoryError("Mascotas") == nil)
    }

    @Test(arguments: ["casa", "otros", "vehiculo", "  CASA  "])
    func duplicateCategoryIgnoresCaseAccentsAndSpaces(name: String) {
        #expect(categoryError(name) == .duplicateCategory)
        #expect(CategoryValidationError.duplicateCategory.message == "Ya existe una Categoría con ese nombre")
    }

    @Test(arguments: ["Casa", "CASA"])
    func editingKeepsItsOwnName(name: String) {
        let siblingsWithoutHome = categoryNames.filter { $0 != "Casa" }
        #expect(categoryError(name, siblings: siblingsWithoutHome) == nil)
    }

    @Test func duplicateSubcategoryInTheSameCategory() {
        let error = validator.error(
            for: CategoryDraft(name: "servicios"),
            siblingNames: ["Alquiler", "Servicios", "Reparación"],
            parentName: "Casa"
        )
        #expect(error == .duplicateSubcategory(categoryName: "Casa"))
        #expect(error?.message == "Ya existe esa Subcategoría en Casa")
    }

    @Test func sameSubcategoryNameInAnotherCategoryIsValid() {
        let error = validator.error(
            for: CategoryDraft(name: "Servicios"),
            siblingNames: ["Gasolina", "Seguro", "Parqueo", "Mantenimiento"],
            parentName: "Vehículo"
        )
        #expect(error == nil)
    }

    @Test func subcategoryNamedLikeACategoryIsValid() {
        let error = validator.error(
            for: CategoryDraft(name: "Compras"),
            siblingNames: ["Alquiler", "Servicios", "Reparación"],
            parentName: "Casa"
        )
        #expect(error == nil)
    }
}
