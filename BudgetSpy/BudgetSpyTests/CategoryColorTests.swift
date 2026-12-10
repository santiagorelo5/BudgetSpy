//
//  CategoryColorTests.swift
//  BudgetSpyTests
//

import Testing
@testable import BudgetSpy

struct CategoryColorTests {
    @Test func paletteHasTwelveColorsInOrder() {
        #expect(CategoryColor.allCases.map(\.rawValue) == [
            "red", "orange", "yellow", "green", "mint", "teal",
            "blue", "indigo", "purple", "pink", "brown", "gray",
        ])
    }

    @Test func displayNamesAreInSpanish() {
        #expect(CategoryColor.allCases.map(\.displayName) == [
            "Rojo", "Naranja", "Amarillo", "Verde", "Menta", "Turquesa",
            "Azul", "Índigo", "Morado", "Rosa", "Marrón", "Gris",
        ])
    }

    @Test func defaultIsRed() {
        #expect(CategoryColor.default == .red)
    }

    @Test func knownTokenResolvesToItsColor() {
        #expect(CategoryColor(token: "purple") == .purple)
    }

    @Test(arguments: [nil, "", "magenta"])
    func unknownTokenResolvesToGray(token: String?) {
        #expect(CategoryColor(token: token) == .gray)
    }
}
