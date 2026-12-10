//
//  CategoryListView.swift
//  BudgetSpy
//

import CoreData
import SwiftUI

/// Categories (without subcategories) in alphabetical order.
struct CategoryListView: View {
    @Environment(\.managedObjectContext) private var context
    @FetchRequest(sortDescriptors: [CategorySort.byName], predicate: NSPredicate(format: "parent == nil"))
    private var categories: FetchedResults<Category>
    @State private var formRoute: CategoryFormRoute?
    @State private var deletion = CategoryDeletionViewModel()

    var body: some View {
        List(categories) { category in
            NavigationLink {
                CategoryDetailView(category: category)
            } label: {
                CategoryRow(category: category)
            }
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                if !category.isProtected {
                    Button("Eliminar", systemImage: "trash", role: .destructive) {
                        deletion.requestDeletion(of: category)
                    }
                }
            }
        }
        .navigationTitle("Categorías")
        .toolbar {
            Button("Nueva categoría", systemImage: "plus") {
                formRoute = .createCategory
            }
        }
        .sheet(item: $formRoute) { route in
            CategoryFormView(route: route, context: context)
        }
        .categoryDeletionConfirmation(deletion)
    }
}

/// A category's icon in a circle of its color, and its name.
private struct CategoryRow: View {
    @ObservedObject var category: Category

    var body: some View {
        HStack(spacing: 12) {
            CategoryBadge(iconName: category.icon.symbolName, color: category.categoryColor)
            Text(category.displayName)
        }
        .accessibilityElement(children: .combine)
    }
}

extension View {
    /// Confirmation and error alert shared by the list and the detail.
    func categoryDeletionConfirmation(_ deletion: CategoryDeletionViewModel) -> some View {
        modifier(CategoryDeletionConfirmation(deletion: deletion))
    }
}

private struct CategoryDeletionConfirmation: ViewModifier {
    @Bindable var deletion: CategoryDeletionViewModel

    func body(content: Content) -> some View {
        content
            .confirmationDialog(
                deletion.confirmationTitle,
                isPresented: $deletion.confirmationIsPresented,
                titleVisibility: .visible
            ) {
                Button("Eliminar", role: .destructive) { deletion.confirm() }
                Button("Cancelar", role: .cancel) { deletion.cancel() }
            } message: {
                Text(deletion.confirmationMessage)
            }
            .alert("No se pudo eliminar. Intenta de nuevo.", isPresented: $deletion.errorIsPresented) {
                Button("Aceptar", role: .cancel) {}
            }
    }
}

#Preview {
    NavigationStack {
        CategoryListView()
    }
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
