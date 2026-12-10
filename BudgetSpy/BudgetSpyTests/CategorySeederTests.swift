//
//  CategorySeederTests.swift
//  BudgetSpyTests
//

import CoreData
import Testing
@testable import BudgetSpy

@MainActor
struct CategorySeederTests {
    private let context = makeInMemoryContext()

    private func categories() throws -> [BudgetSpy.Category] {
        try fetchAll(BudgetSpy.Category.self, in: context).filter { $0.parent == nil }
    }

    private func subcategories() throws -> [BudgetSpy.Category] {
        try fetchAll(BudgetSpy.Category.self, in: context).filter { $0.parent != nil }
    }

    private func categoryNames() throws -> [String] {
        try categories().map(\.displayName).sorted()
    }

    @Test func firstSeedCreatesTheSeedCategoriesAndSubcategories() throws {
        try categories().forEach(context.delete)
        try context.save()
        #expect(try fetchAll(BudgetSpy.Category.self, in: context).isEmpty)

        try CategorySeeder.seed(in: context)

        #expect(try categoryNames() == ["Casa", "Comida", "Compras", "Deporte", "Otros", "Vehículo"])
        #expect(try subcategories().count == 14)
        for seed in CategorySeed.all {
            let category = try #require(try categories().first { $0.name == seed.name })
            #expect(category.colorName == seed.color.rawValue)
            #expect(category.iconName == seed.iconName)
            let children = try subcategories().filter { $0.parent == category }
            #expect(Set(children.map(\.displayName)) == Set(seed.subcategories.map(\.name)))
            for subcategorySeed in seed.subcategories {
                let child = try #require(children.first { $0.name == subcategorySeed.name })
                #expect(child.iconName == subcategorySeed.iconName)
                #expect(child.colorName == nil)
            }
        }
        let other = try #require(try BudgetSpy.Category.findOther(in: context))
        #expect(other.name == "Otros")
        #expect(other.colorName == "gray")
        #expect(other.subcategoryCount == 0)
    }

    @Test func seedingThreeTimesDoesNotDuplicate() throws {
        for _ in 1...3 {
            try CategorySeeder.seed(in: context)
        }

        #expect(try categories().count == 6)
        #expect(try subcategories().count == 14)
    }

    @Test func deletedSeedIsNotRecreated() throws {
        let sport = try #require(try categories().first { $0.name == "Deporte" })
        context.delete(sport)
        try context.save()

        try CategorySeeder.seed(in: context)

        #expect(try categoryNames() == ["Casa", "Comida", "Compras", "Otros", "Vehículo"])
        #expect(try subcategories().contains { ["Gym", "Terapia"].contains($0.name) } == false)
    }

    @Test func renamedSeedIsNotRecreated() throws {
        let home = try #require(try categories().first { $0.name == "Casa" })
        home.name = "Hogar"
        try context.save()

        try CategorySeeder.seed(in: context)

        #expect(try categoryNames() == ["Comida", "Compras", "Deporte", "Hogar", "Otros", "Vehículo"])
        #expect(home.subcategoryCount == 3)
    }

    @Test func missingOtherIsTheOnlyCategoryCreated() throws {
        try context.delete(#require(try BudgetSpy.Category.findOther(in: context)))
        let sport = try #require(try categories().first { $0.name == "Deporte" })
        context.delete(sport)
        try context.save()

        try CategorySeeder.seed(in: context)

        #expect(try categoryNames() == ["Casa", "Comida", "Compras", "Otros", "Vehículo"])
        let other = try #require(try BudgetSpy.Category.findOther(in: context))
        #expect(other.colorName == "gray")
        #expect(other.iconName == "ellipsis.circle.fill")
        #expect(other.subcategoryCount == 0)
    }

    @Test func subcategoryResolvesItsCategoryColor() throws {
        let rent = try #require(try subcategories().first { $0.name == "Alquiler" })
        #expect(rent.categoryColor == .yellow)
        #expect(rent.isSubcategory)

        rent.parent?.colorName = CategoryColor.green.rawValue
        #expect(rent.categoryColor == .green)
    }

    @Test func onlyOtherIsProtected() throws {
        let protected = try fetchAll(BudgetSpy.Category.self, in: context).filter(\.isProtected)
        #expect(protected.map(\.displayName) == ["Otros"])
    }
}
