//
//  CategoryIconTests.swift
//  BudgetSpyTests
//

import Testing
import UIKit
@testable import BudgetSpy

struct CategoryIconTests {
    private let symbolNames = CategoryIcon.all.map(\.symbolName)

    @Test func catalogHasNoDuplicates() {
        #expect(Set(symbolNames).count == symbolNames.count)
    }

    @Test func firstIconIsHouseAndIsTheDefault() {
        #expect(symbolNames.first == "house.fill")
        #expect(CategoryIcon.default.symbolName == "house.fill")
    }

    @Test func everyIconHasASpanishAccessibilityName() {
        #expect(CategoryIcon.all.allSatisfy { !$0.accessibilityName.isEmpty })
    }

    @Test(arguments: CategoryIcon.all.map(\.symbolName))
    func iconExistsInTheSystem(symbolName: String) {
        #expect(UIImage(systemName: symbolName) != nil)
    }

    @Test func everySeedIconIsInTheCatalog() {
        let seedIcons = CategorySeed.all.flatMap { [$0.iconName] + $0.subcategories.map(\.iconName) }
        for iconName in seedIcons {
            #expect(symbolNames.contains(iconName), "Falta \(iconName) en el catálogo")
        }
    }
}
