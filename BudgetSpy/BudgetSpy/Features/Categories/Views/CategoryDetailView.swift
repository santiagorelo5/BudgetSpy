//
//  CategoryDetailView.swift
//  BudgetSpy
//

import CoreData
import SwiftUI

/// Data of a category and its subcategories in alphabetical order.
struct CategoryDetailView: View {
    @Environment(\.managedObjectContext) private var context
    @ObservedObject var category: Category
    @FetchRequest private var subcategories: FetchedResults<Category>
    @State private var formRoute: CategoryFormRoute?
    @State private var deletion = CategoryDeletionViewModel()

    init(category: Category) {
        self.category = category
        _subcategories = FetchRequest(
            sortDescriptors: [CategorySort.byName],
            predicate: NSPredicate(format: "parent == %@", category)
        )
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: 16) {
                    CategoryBadge(iconName: category.icon.symbolName, color: category.categoryColor, size: .large)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(category.displayName)
                            .font(.title2.bold())
                        Text(category.categoryColor.displayName)
                            .foregroundStyle(.secondary)
                    }
                }
                .accessibilityElement(children: .combine)
            }

            Section("Subcategorías") {
                if subcategories.isEmpty {
                    Text("Sin subcategorías")
                        .foregroundStyle(.secondary)
                }
                ForEach(subcategories) { subcategory in
                    subcategoryRow(subcategory)
                }
                if !category.isProtected {
                    Button("Agregar subcategoría", systemImage: "plus") {
                        formRoute = .createSubcategory(parent: category)
                    }
                }
            }
        }
        .navigationTitle(category.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !category.isProtected {
                Button("Editar") {
                    formRoute = .editCategory(category)
                }
            }
        }
        .sheet(item: $formRoute) { route in
            CategoryFormView(route: route, context: context)
        }
        .categoryDeletionConfirmation(deletion)
    }

    private func subcategoryRow(_ subcategory: Category) -> some View {
        Button {
            formRoute = .editSubcategory(subcategory)
        } label: {
            Label {
                Text(subcategory.displayName)
                    .foregroundStyle(.primary)
            } icon: {
                // The parent's color is read from `category` so a color change refreshes every row.
                Image(systemName: subcategory.icon.symbolName)
                    .foregroundStyle(category.categoryColor.color)
            }
        }
        .accessibilityLabel("\(subcategory.displayName), subcategoría de \(category.displayName)")
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button("Eliminar", systemImage: "trash", role: .destructive) {
                deletion.requestDeletion(of: subcategory)
            }
        }
    }
}

#Preview("Casa") {
    NavigationStack {
        if let category = Category.preview(named: "Casa") {
            CategoryDetailView(category: category)
        }
    }
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

#Preview("Otros") {
    NavigationStack {
        if let category = Category.preview(named: "Otros") {
            CategoryDetailView(category: category)
        }
    }
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    .preferredColorScheme(.dark)
}
