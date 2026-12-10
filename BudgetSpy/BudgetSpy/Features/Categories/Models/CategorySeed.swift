//
//  CategorySeed.swift
//  BudgetSpy
//

/// Definition of a seed category created the first time the app opens.
struct CategorySeed {
    struct Subcategory {
        let name: String
        let iconName: String
    }

    let name: String
    let iconName: String
    let color: CategoryColor
    let subcategories: [Subcategory]
    let seedKey: String?

    init(name: String, iconName: String, color: CategoryColor, subcategories: [Subcategory] = [], seedKey: String? = nil) {
        self.name = name
        self.iconName = iconName
        self.color = color
        self.subcategories = subcategories
        self.seedKey = seedKey
    }

    /// Identifies the fallback category "Otros", which always exists.
    static let otherKey = "other"

    static let other = CategorySeed(name: "Otros", iconName: "ellipsis.circle.fill", color: .gray, seedKey: otherKey)

    static let all: [CategorySeed] = [
        CategorySeed(name: "Casa", iconName: "house.fill", color: .yellow, subcategories: [
            Subcategory(name: "Alquiler", iconName: "key.fill"),
            Subcategory(name: "Servicios", iconName: "lightbulb.fill"),
            Subcategory(name: "Reparación", iconName: "hammer.fill"),
        ]),
        CategorySeed(name: "Comida", iconName: "fork.knife", color: .red, subcategories: [
            Subcategory(name: "Restaurante", iconName: "takeoutbag.and.cup.and.straw.fill"),
            Subcategory(name: "Bar", iconName: "wineglass.fill"),
            Subcategory(name: "Salidas", iconName: "party.popper.fill"),
        ]),
        CategorySeed(name: "Compras", iconName: "bag.fill", color: .blue, subcategories: [
            Subcategory(name: "Ropa", iconName: "tshirt.fill"),
            Subcategory(name: "Tecnología", iconName: "laptopcomputer"),
        ]),
        CategorySeed(name: "Deporte", iconName: "figure.run", color: .green, subcategories: [
            Subcategory(name: "Gym", iconName: "dumbbell.fill"),
            Subcategory(name: "Terapia", iconName: "cross.case.fill"),
        ]),
        CategorySeed(name: "Vehículo", iconName: "car.fill", color: .purple, subcategories: [
            Subcategory(name: "Gasolina", iconName: "fuelpump.fill"),
            Subcategory(name: "Seguro", iconName: "checkmark.shield.fill"),
            Subcategory(name: "Parqueo", iconName: "parkingsign.circle.fill"),
            Subcategory(name: "Mantenimiento", iconName: "wrench.and.screwdriver.fill"),
        ]),
        other,
    ]
}
