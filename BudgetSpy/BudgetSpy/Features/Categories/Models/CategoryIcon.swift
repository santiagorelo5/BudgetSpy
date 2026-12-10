//
//  CategoryIcon.swift
//  BudgetSpy
//

/// An SF Symbol the user can choose for a category or subcategory.
struct CategoryIcon: Hashable, Identifiable {
    let symbolName: String
    /// Name VoiceOver reads in the icon picker.
    let accessibilityName: String

    var id: String { symbolName }

    /// Fixed catalog of common expense icons. The first one is the default.
    static let all: [CategoryIcon] = [
        // Hogar
        CategoryIcon(symbolName: "house.fill", accessibilityName: "Casa"),
        CategoryIcon(symbolName: "key.fill", accessibilityName: "Llave"),
        CategoryIcon(symbolName: "lightbulb.fill", accessibilityName: "Bombillo"),
        CategoryIcon(symbolName: "hammer.fill", accessibilityName: "Martillo"),
        CategoryIcon(symbolName: "wifi", accessibilityName: "Wifi"),
        CategoryIcon(symbolName: "leaf.fill", accessibilityName: "Hoja"),
        // Comida
        CategoryIcon(symbolName: "fork.knife", accessibilityName: "Cubiertos"),
        CategoryIcon(symbolName: "takeoutbag.and.cup.and.straw.fill", accessibilityName: "Comida para llevar"),
        CategoryIcon(symbolName: "cup.and.saucer.fill", accessibilityName: "Café"),
        CategoryIcon(symbolName: "wineglass.fill", accessibilityName: "Copa de vino"),
        CategoryIcon(symbolName: "party.popper.fill", accessibilityName: "Fiesta"),
        // Compras
        CategoryIcon(symbolName: "bag.fill", accessibilityName: "Bolsa de compras"),
        CategoryIcon(symbolName: "cart.fill", accessibilityName: "Carrito de compras"),
        CategoryIcon(symbolName: "tshirt.fill", accessibilityName: "Camiseta"),
        CategoryIcon(symbolName: "laptopcomputer", accessibilityName: "Computador portátil"),
        CategoryIcon(symbolName: "iphone", accessibilityName: "Celular"),
        CategoryIcon(symbolName: "gift.fill", accessibilityName: "Regalo"),
        CategoryIcon(symbolName: "scissors", accessibilityName: "Tijeras"),
        // Transporte
        CategoryIcon(symbolName: "car.fill", accessibilityName: "Carro"),
        CategoryIcon(symbolName: "fuelpump.fill", accessibilityName: "Gasolina"),
        CategoryIcon(symbolName: "checkmark.shield.fill", accessibilityName: "Escudo"),
        CategoryIcon(symbolName: "parkingsign.circle.fill", accessibilityName: "Parqueadero"),
        CategoryIcon(symbolName: "wrench.and.screwdriver.fill", accessibilityName: "Herramientas"),
        CategoryIcon(symbolName: "bus.fill", accessibilityName: "Bus"),
        // Viajes
        CategoryIcon(symbolName: "airplane", accessibilityName: "Avión"),
        CategoryIcon(symbolName: "suitcase.fill", accessibilityName: "Maleta"),
        CategoryIcon(symbolName: "beach.umbrella.fill", accessibilityName: "Playa"),
        // Salud y deporte
        CategoryIcon(symbolName: "figure.run", accessibilityName: "Persona corriendo"),
        CategoryIcon(symbolName: "dumbbell.fill", accessibilityName: "Pesa"),
        CategoryIcon(symbolName: "cross.case.fill", accessibilityName: "Botiquín"),
        CategoryIcon(symbolName: "heart.fill", accessibilityName: "Corazón"),
        CategoryIcon(symbolName: "pills.fill", accessibilityName: "Medicamentos"),
        // Ocio
        CategoryIcon(symbolName: "gamecontroller.fill", accessibilityName: "Videojuegos"),
        CategoryIcon(symbolName: "film.fill", accessibilityName: "Cine"),
        CategoryIcon(symbolName: "music.note", accessibilityName: "Música"),
        // Educación
        CategoryIcon(symbolName: "book.fill", accessibilityName: "Libro"),
        CategoryIcon(symbolName: "graduationcap.fill", accessibilityName: "Educación"),
        // Familia y mascotas
        CategoryIcon(symbolName: "figure.2.and.child.holdinghands", accessibilityName: "Familia"),
        CategoryIcon(symbolName: "pawprint.fill", accessibilityName: "Mascotas"),
        // Finanzas y trabajo
        CategoryIcon(symbolName: "creditcard.fill", accessibilityName: "Tarjeta de crédito"),
        CategoryIcon(symbolName: "banknote.fill", accessibilityName: "Billete"),
        CategoryIcon(symbolName: "briefcase.fill", accessibilityName: "Maletín"),
        // Otros
        CategoryIcon(symbolName: "ellipsis.circle.fill", accessibilityName: "Otros"),
    ]

    static let `default` = all[0]

    /// Looks up an icon of the catalog by its symbol name.
    static func named(_ symbolName: String?) -> CategoryIcon? {
        all.first { $0.symbolName == symbolName }
    }
}
