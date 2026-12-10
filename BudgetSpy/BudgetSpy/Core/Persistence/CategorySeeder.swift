//
//  CategorySeeder.swift
//  BudgetSpy
//

import CoreData

/// Seeds the categories without a persistent flag: an empty store means it was never seeded,
/// because "Otros" cannot be deleted from the app. Later it only restores "Otros" when missing.
enum CategorySeeder {
    static func seed(in context: NSManagedObjectContext) throws {
        let request: NSFetchRequest<Category> = Category.fetchRequest()
        request.fetchLimit = 1
        let isEmpty = try context.count(for: request) == 0

        if isEmpty {
            CategorySeed.all.forEach { insert($0, in: context) }
        } else if try Category.findOther(in: context) == nil {
            insert(.other, in: context)
        } else {
            return
        }
        try context.save()
    }

    private static func insert(_ seed: CategorySeed, in context: NSManagedObjectContext) {
        let category = Category(context: context)
        category.name = seed.name
        category.iconName = seed.iconName
        category.colorName = seed.color.rawValue
        category.seedKey = seed.seedKey

        for subcategorySeed in seed.subcategories {
            let subcategory = Category(context: context)
            subcategory.name = subcategorySeed.name
            subcategory.iconName = subcategorySeed.iconName
            subcategory.parent = category
        }
    }
}
