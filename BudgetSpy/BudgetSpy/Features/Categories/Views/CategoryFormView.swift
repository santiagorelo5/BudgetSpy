//
//  CategoryFormView.swift
//  BudgetSpy
//

import CoreData
import SwiftUI

/// Modal form to create or edit a category or subcategory.
struct CategoryFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: CategoryFormViewModel
    // Typed text is kept here so the field is rewritten when the view model truncates it.
    @State private var name: String
    @State private var discardConfirmationIsPresented = false

    init(route: CategoryFormRoute, context: NSManagedObjectContext) {
        let viewModel = CategoryFormViewModel(route: route, context: context)
        _viewModel = State(initialValue: viewModel)
        _name = State(initialValue: viewModel.draft.name)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    CategoryBadge(iconName: viewModel.draft.iconName, color: viewModel.previewColor, size: .large)
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                }

                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        TextField("Nombre", text: $name)
                            .textInputAutocapitalization(.sentences)
                        if let error = viewModel.visibleNameError {
                            Text(error.message)
                                .font(.footnote)
                                .foregroundStyle(.red)
                        }
                    }
                }

                Section("Ícono") {
                    CategoryIconPicker(selectedIconName: viewModel.draft.iconName, color: viewModel.previewColor) {
                        viewModel.select(icon: $0)
                    }
                }

                if viewModel.showsColorPicker {
                    Section("Color") {
                        CategoryColorPicker(selectedColor: viewModel.draft.color) {
                            viewModel.select(color: $0)
                        }
                    }
                }
            }
            .navigationTitle(viewModel.navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar", action: cancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar", action: save)
                        .disabled(!viewModel.canSave)
                }
            }
            .interactiveDismissDisabled(viewModel.hasChanges)
            .confirmationDialog(
                "¿Descartar los cambios?",
                isPresented: $discardConfirmationIsPresented,
                titleVisibility: .visible
            ) {
                Button("Descartar cambios", role: .destructive) { dismiss() }
                Button("Seguir editando", role: .cancel) {}
            }
            .alert(viewModel.saveErrorMessage, isPresented: $viewModel.saveErrorIsPresented) {
                Button("Aceptar", role: .cancel) {}
            }
            .onChange(of: name) { _, newName in
                viewModel.updateName(newName)
                if name != viewModel.draft.name {
                    name = viewModel.draft.name
                }
            }
        }
    }

    private func cancel() {
        if viewModel.hasChanges {
            discardConfirmationIsPresented = true
        } else {
            dismiss()
        }
    }

    private func save() {
        if viewModel.save() {
            dismiss()
        }
    }
}

#Preview("Nueva categoría") {
    CategoryFormView(route: .createCategory, context: PersistenceController.preview.container.viewContext)
}

#Preview("Editar categoría") {
    if let category = Category.preview(named: "Casa") {
        CategoryFormView(route: .editCategory(category), context: PersistenceController.preview.container.viewContext)
    }
}

#Preview("Nueva subcategoría") {
    if let category = Category.preview(named: "Casa") {
        CategoryFormView(route: .createSubcategory(parent: category), context: PersistenceController.preview.container.viewContext)
    }
}

#Preview("Editar subcategoría") {
    if let subcategory = Category.preview(named: "Gym") {
        CategoryFormView(route: .editSubcategory(subcategory), context: PersistenceController.preview.container.viewContext)
            .preferredColorScheme(.dark)
    }
}
