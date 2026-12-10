# Design: add-categories

## Context

Ver proposal.md (Why) y la spec `categories` para el comportamiento. Estado actual relevante:

- **Modelo**: `BudgetSpy 3.xcdatamodel` es la versión actual (`Account`, `AccountType`, `Movement`, `MovementType`), con codegen `class`.
- **Semillas**: `PersistenceController.init` ejecuta `AccountTypeSeeder` y `MovementTypeSeeder`, que crean lo que falta buscando por un valor fijo (abreviación o nombre). Ese patrón no sirve tal cual para Categorías, porque el usuario puede renombrarlas o eliminarlas.
- **Datos Maestros**: `Features/Settings/Views/MasterDataView.swift` es una `List` con dos `NavigationLink`.
- **Formularios**: el patrón de referencia es Cuentas: `AccountDraft` (struct), `AccountValidator` (única fuente de errores), `AccountFormRoute` (crear/editar), `AccountFormViewModel` (`@Observable`, `editedFields`, `hasChanges`, `save()` con `rollback` y alerta) y `AccountFormView` (texto truncado vía `onChange`, `confirmationDialog` para descartar).
- **Pruebas**: Swift Testing en `BudgetSpy/BudgetSpyTests/`, con `makeInMemoryContext()` y `fetchAll(_:in:)` de `TestSupport.swift`. El contexto en memoria ya corre los seeders al crearse.

## Goals / Non-Goals

**Goals:**
- Una sola entidad Core Data para Categorías y Subcategorías, con migración ligera.
- Siembra idempotente que respeta los renombres y borrados del usuario, sin estado fuera del almacenamiento.
- Un único formulario (vista + ViewModel) para las cuatro acciones: crear/editar Categoría y crear/editar Subcategoría.
- Reglas de nombre y unicidad en un validador puro, fácil de probar.

**Non-Goals:**
- Relación de Categorías con Movimientos (change futuro).
- Restricción de unicidad a nivel de base de datos: la valida la app (no hay concurrencia; un solo usuario y un solo contexto de escritura).

## Decisions

### 1. Modelo de Core Data: nueva versión `BudgetSpy 4`

Se crea `BudgetSpy 4.xcdatamodel` a partir de la versión 3 y se marca como actual en `.xccurrentversion`. Las versiones 1–3 no se tocan.

Nueva entidad `Category` (codegen `class`):

| Atributo / relación | Tipo | Opcional | Notas |
|---|---|---|---|
| `name` | String | No | Guardado sin espacios al inicio y al final. |
| `iconName` | String | No | Nombre del SF Symbol (de `CategoryIcon.all`). |
| `colorName` | String | Sí | Token de `CategoryColor` (`"red"`, `"yellow"`…). Solo en Categorías; `nil` en Subcategorías, que usan el de su Categoría. |
| `seedKey` | String | Sí | Solo `"other"` para "Otros". `nil` en todas las demás. |
| `parent` | → `Category`, a uno | Sí | `nil` = Categoría; con valor = Subcategoría. Regla de borrado: Nullify. Inversa: `children`. |
| `children` | → `Category`, a muchos | Sí | Regla de borrado: **Cascade** (eliminar una Categoría elimina sus Subcategorías). Inversa: `parent`. |

- Color como token y no como RGB: el color se resuelve con colores del sistema, que se adaptan solos a claro/oscuro, y el token sobrevive a cambios de diseño.
- Subcategorías sin `colorName`: así es imposible que se desincronicen del color de su Categoría (spec: "siempre el de su Categoría").
- Alternativa descartada: dos entidades (`Category` y `Subcategory`). Duplica atributos, validador y formulario; la relación consigo misma con dos niveles es más simple y es lo que pide la nota técnica.
- **Nombre de clase `Category`**: el runtime de Objective‑C también declara un tipo `Category`. En el target de la app gana el tipo propio del módulo; si en el target de pruebas el compilador reporta ambigüedad, se califica como `BudgetSpy.Category` solo ahí. No se renombra la entidad.

**Migración**: ligera. Solo se agrega una entidad nueva; ninguna entidad existente cambia. `NSPersistentContainer` ya infiere el mapeo automáticamente, así que `Persistence.swift` no necesita cambios para migrar. Los usuarios existentes reciben las Categorías semilla en la primera apertura con la versión 4 (su almacenamiento no tiene Categorías).

### 2. Siembra: `CategorySeeder` sin marca persistente

Regla:
1. Si no existe ninguna `Category` → crear todas las Categorías semilla y sus Subcategorías (incluida "Otros" con `seedKey = "other"`).
2. Si ya existe alguna → buscar la Categoría con `seedKey == "other"`; si no existe, crear solo "Otros".
3. Guardar solo si se creó algo.

Por qué funciona sin marca: "Otros" no se puede eliminar desde la app, así que después de la primera siembra siempre existe al menos una Categoría. "Almacenamiento sin Categorías" equivale a "nunca se sembró".

- **Desviación de la nota técnica del prompt**, que sugería guardar una marca persistente de "siembra hecha". Se descarta por el principio de simplicidad: una marca en `UserDefaults` vive fuera del almacenamiento (se desincroniza con los contenedores en memoria de previews y pruebas, y con un almacenamiento recreado); una marca en los metadatos del almacenamiento funciona, pero agrega código sin cubrir ningún caso que la regla anterior no cubra.
- Caso no cubierto, aceptado: si "Otros" desapareciera por un fallo externo **y** el usuario hubiera eliminado todas las demás Categorías, se volverían a sembrar todas. No se puede llegar a ese estado desde la app.
- Las definiciones de las semillas (nombre, ícono, color, Subcategorías) viven en `CategorySeed`, separadas del seeder, para que las pruebas las recorran sin duplicar la tabla de la spec.
- `PersistenceController.init` llama a `CategorySeeder.seed(in:)` después de los otros dos seeders, con el mismo manejo de error (log y seguir). El preview también queda sembrado porque usa el mismo `init`.

### 3. Paleta e íconos como tipos de dominio

- `CategoryColor: String, CaseIterable` con los 12 tokens en el orden de la spec (`red, orange, yellow, green, mint, teal, blue, indigo, purple, pink, brown, gray`), `displayName` en español ("Rojo"… "Gris") y `color: Color` con los colores del sistema (`.red`, `.orange`, `.yellow`, `.green`, `.mint`, `.teal`, `.blue`, `.indigo`, `.purple`, `.pink`, `.brown`, `.gray`). `default = .red`. Un token desconocido se resuelve como `.gray` (defensivo).
- `CategoryIcon` (struct `symbolName` + `accessibilityName` en español) con un catálogo fijo `CategoryIcon.all`. El primero, `house.fill`, es el valor por defecto. El catálogo contiene todos los íconos semilla y además, como mínimo: `cart.fill`, `bus.fill`, `airplane`, `suitcase.fill`, `heart.fill`, `pills.fill`, `gamecontroller.fill`, `film.fill`, `music.note`, `book.fill`, `graduationcap.fill`, `pawprint.fill`, `gift.fill`, `cup.and.saucer.fill`, `iphone`, `wifi`, `creditcard.fill`, `banknote.fill`, `briefcase.fill`, `beach.umbrella.fill`, `scissors`, `leaf.fill`, `figure.2.and.child.holdinghands`. Una prueba verifica que todos los íconos semilla están en el catálogo y que no hay repetidos.

### 4. Validación: `CategoryValidator`

Puro, sin Core Data. Recibe el borrador, los nombres de los hermanos (Categorías, o Subcategorías de la misma Categoría, **excluyendo** la que se edita) y, para Subcategorías, el nombre de la Categoría. Devuelve un `CategoryValidationError?`:

- `.emptyName` → "El nombre es obligatorio".
- `.duplicateCategory` → "Ya existe una Categoría con ese nombre".
- `.duplicateSubcategory(categoryName:)` → "Ya existe esa Subcategoría en <Categoría>".

Comparación con una clave normalizada: `trimmingCharacters(in: .whitespacesAndNewlines).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "es_CO"))`. Excluir el registro que se edita hace que "Casa" → "CASA" no sea duplicado. `maximumNameLength = 30`; el límite se aplica truncando al escribir (como en Cuentas), no como error.

### 5. Formulario único: `CategoryFormRoute` + `CategoryFormViewModel` + `CategoryFormView`

`CategoryFormRoute: Identifiable` (para `.sheet(item:)`):
- `.createCategory`
- `.editCategory(Category)`
- `.createSubcategory(parent: Category)`
- `.editSubcategory(Category)`

`CategoryFormViewModel` (`@Observable`), siguiendo `AccountFormViewModel`:
- `draft: CategoryDraft` (`name`, `iconName`, `color: CategoryColor`), `initialDraft`, `hasChanges`, `nameWasEdited` (el error solo se muestra tras editar el nombre; "Guardar" sí se deshabilita desde el inicio).
- Derivados de la ruta: `navigationTitle` ("Nueva categoría", "Editar categoría", "Nueva subcategoría", "Editar subcategoría"), `showsColorPicker` (solo Categorías), `previewColor` (el del borrador o el de la Categoría padre), `saveErrorMessage`.
- Al crearse lee una vez los nombres hermanos del contexto.
- `updateName(_:)` trunca a 30, `select(icon:)`, `select(color:)`, `save() -> Bool`: crea o actualiza la `Category`, guarda el nombre recortado, en Subcategorías asigna `parent` y deja `colorName = nil`; ante un error hace `rollback`, registra en `Logger` y activa la alerta.
- Defensa: si la ruta es `.editCategory` de "Otros", `save()` no hace nada (la UI nunca la ofrece).

`CategoryFormView` se presenta como hoja con su propio `NavigationStack`: `Form` con la vista previa (`CategoryBadge` grande), el campo nombre con el error debajo, `CategoryIconPicker` (rejilla `LazyVGrid` de botones) y, si aplica, `CategoryColorPicker` (rejilla de círculos con marca de seleccionado). Barra: "Cancelar" (`.cancellationAction`) y "Guardar" (`.confirmationAction`, deshabilitado si `!canSave`). `.interactiveDismissDisabled(viewModel.hasChanges)` y `confirmationDialog` "¿Descartar los cambios?" con "Descartar cambios" / "Seguir editando", igual que Cuentas. SwiftUI no permite interceptar el gesto de deslizar para mostrar la confirmación; por eso la spec dice que, con cambios, la hoja simplemente no se cierra al deslizar.

Alternativa descartada: formularios separados para Categoría y Subcategoría. Comparten el 90 % (nombre, ícono, validación, descarte); la diferencia (selector de color y padre) es un booleano derivado de la ruta.

### 6. Eliminación: `CategoryDeletionViewModel`

`@Observable`, usado por la lista y por el detalle: `requestDeletion(of:)` (ignora "Otros"), `pendingDeletion`, `confirmationTitle` ("¿Eliminar «Deporte»?"), `confirmationMessage` ("También se eliminarán sus 2 subcategorías. Esta acción no se puede deshacer." / "su subcategoría" en singular / sin mención si no tiene o si es Subcategoría), `confirm()` (borra, guarda; el `Cascade` elimina las Subcategorías; ante error `rollback` + `errorIsPresented`) y `cancel()`.

### 7. Vistas de lectura con `@FetchRequest`

- `CategoryListView`: `@FetchRequest` con `NSPredicate(format: "parent == nil")` y `NSSortDescriptor(key: "name", ascending: true, selector: #selector(NSString.localizedStandardCompare(_:)))`, soportado por el almacenamiento SQLite; ordena sin distinguir mayúsculas ni tildes. Botón "+" en la barra (`systemImage: "plus"`, etiqueta "Nueva categoría"). `swipeActions` con "Eliminar" solo si `!category.isProtected`.
- `CategoryDetailView(category:)`: `@ObservedObject` de la Categoría (cambios de nombre/color se ven al instante) y un `@FetchRequest` de Subcategorías (`parent == %@`, mismo orden) creado en el `init`. Sección de datos (insignia y nombre; sin el nombre del color, que ya se ve en el círculo), sección "Subcategorías" con filas o "Sin subcategorías" y un botón "Agregar subcategoría" al final de la sección; "Editar" en la barra. Ambos se ocultan si `isProtected`. Tocar una Subcategoría abre el formulario `.editSubcategory`.
- `CategoryBadge`: ícono blanco dentro de un círculo del color (Categorías y vista previa). Las filas de Subcategoría muestran el ícono con `foregroundStyle` del color de su Categoría, sin círculo.
- `Category+Display`: `displayName`, `icon`, `categoryColor` (propio o del `parent`), `isProtected` (`seedKey == CategorySeed.otherKey`), `isSubcategory`.
- Accesibilidad: filas con `.accessibilityElement(children: .combine)` e íconos `accessibilityHidden(true)`; Subcategorías con `accessibilityLabel("\(name), subcategoría de \(parentName)")`; botones de los selectores con `accessibilityLabel` en español y el rasgo `.isSelected`. `Label`/`HStack` sin `lineLimit` para que el texto grande haga salto de línea.

### 8. Datos Maestros

`MasterDataView` agrega `NavigationLink("Categorías") { CategoryListView() }` después de "Tipos de movimiento". Sin otros cambios en Settings.

### Archivos

Nuevos:
- `BudgetSpy/BudgetSpy/Core/Persistence/BudgetSpy.xcdatamodeld/BudgetSpy 4.xcdatamodel/contents`
- `BudgetSpy/BudgetSpy/Core/Persistence/CategorySeeder.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Models/CategorySeed.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Models/CategoryColor.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Models/CategoryIcon.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Models/Category+Display.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Models/CategoryDraft.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Models/CategoryFormRoute.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Models/CategoryValidator.swift` (incluye `CategoryValidationError`)
- `BudgetSpy/BudgetSpy/Features/Categories/ViewModels/CategoryFormViewModel.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/ViewModels/CategoryDeletionViewModel.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Views/CategoryListView.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Views/CategoryDetailView.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Views/CategoryFormView.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Views/CategoryBadge.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Views/CategoryIconPicker.swift`
- `BudgetSpy/BudgetSpy/Features/Categories/Views/CategoryColorPicker.swift`
- `BudgetSpy/BudgetSpyTests/CategorySeederTests.swift`, `CategoryColorTests.swift`, `CategoryIconTests.swift`, `CategoryValidatorTests.swift`, `CategoryFormViewModelTests.swift`, `CategoryDeletionViewModelTests.swift`

Modificados:
- `BudgetSpy/BudgetSpy/Core/Persistence/BudgetSpy.xcdatamodeld/.xccurrentversion`
- `BudgetSpy/BudgetSpy/Core/Persistence/Persistence.swift` (llamar a `CategorySeeder`)
- `BudgetSpy/BudgetSpy/Features/Settings/Views/MasterDataView.swift`

Sin dependencias nuevas: solo SwiftUI, Core Data y SF Symbols.

## Risks / Trade-offs

- [Ambigüedad del nombre `Category` con el runtime de Objective‑C] → Calificar `BudgetSpy.Category` donde el compilador lo pida (previsiblemente solo en pruebas).
- [Un SF Symbol del catálogo no existe en iOS 26 y se ve vacío] → Prueba que comprueba `UIImage(systemName:) != nil` para cada ícono del catálogo.
- [Ícono blanco sobre Amarillo o Menta con poco contraste] → Es el estilo de Recordatorios/Ajustes de Apple; se revisa en claro y oscuro durante la verificación manual. Si no es legible, se usa `.foregroundStyle(.white)` con sombra sutil o símbolo en negro solo para esos dos tokens, sin cambiar la spec.
- [Sin unicidad a nivel de base de datos] → Un solo usuario y un solo contexto de escritura; el validador es la única puerta de entrada.
- [Siembra repetida en el caso límite descrito en la decisión 2] → Inalcanzable desde la UI; aceptado.
- [Eliminar es definitivo y en cascada] → Confirmación con el número de Subcategorías; en el change que relacione Movimientos se definirá qué pasa con ellos.

## Migration Plan

1. Crear `BudgetSpy 4.xcdatamodel` desde la 3 y marcarla como actual; la migración ligera agrega la tabla de `Category` al abrir.
2. En la primera apertura con la versión nueva, `CategorySeeder` siembra las Categorías (el almacenamiento migrado no tiene ninguna).
3. Reversión: revertir el change en git. Un almacenamiento ya migrado a la versión 4 no abre con un build anterior, así que hay que borrar la app del simulador o del dispositivo. Aceptable: no hay datos de usuarios en producción.
