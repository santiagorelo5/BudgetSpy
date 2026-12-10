# Tasks

## 1. Modelo de datos

- [x] 1.1 Crear la versión `BudgetSpy 4.xcdatamodel` a partir de la 3, marcarla como actual en `.xccurrentversion` y agregar la entidad `Category` (`name`, `iconName`, `colorName?`, `seedKey?`, `parent` a uno Nullify, `children` a muchos Cascade, inversas entre sí) según design.md §1; verificar que el proyecto compila y que la app abre sobre un almacenamiento creado con la versión 3 sin errores de migración
- [x] 1.2 Agregar en `BudgetSpyTests/CategoryDeletionViewModelTests.swift` (o un archivo de pruebas de modelo) una prueba que borra una Categoría con Subcategorías y verifica que el `Cascade` las elimina; verificar que pasa

## 2. Paleta, íconos y semillas

- [x] 2.1 Crear `Features/Categories/Models/CategoryColor.swift` (12 tokens en orden, `displayName` en español, `color` del sistema, `default = .red`, token desconocido → gris) y `BudgetSpyTests/CategoryColorTests.swift` (12 casos en orden, nombres en español, `default`, token desconocido); verificar que las pruebas pasan
- [x] 2.2 Crear `Features/Categories/Models/CategoryIcon.swift` con el catálogo fijo de design.md §3 (primero `house.fill`, nombres de accesibilidad en español) y `BudgetSpyTests/CategoryIconTests.swift` (sin repetidos, primero = `house.fill`, cada ícono existe con `UIImage(systemName:)`); verificar que las pruebas pasan
- [x] 2.3 Crear `Features/Categories/Models/CategorySeed.swift` con las 6 Categorías semilla, sus 14 Subcategorías, colores e íconos de la spec y `otherKey = "other"`; verificar con una prueba en `CategoryIconTests` que todos los íconos semilla están en el catálogo
- [x] 2.4 Crear `Core/Persistence/CategorySeeder.swift` (regla de design.md §2) y llamarlo en `Persistence.swift` después de `MovementTypeSeeder`, con log de error; verificar con `BudgetSpyTests/CategorySeederTests.swift`: primera siembra crea 6 Categorías y 14 Subcategorías con sus colores e íconos y "Otros" con `seedKey`; sembrar 3 veces no duplica; tras eliminar "Deporte" o renombrar "Casa" no se recrean; si falta solo "Otros" se crea solo "Otros"

## 3. Dominio del formulario

- [x] 3.1 Crear `Features/Categories/Models/Category+Display.swift` (`displayName`, `icon`, `categoryColor` propio o del padre, `isProtected`, `isSubcategory`) y probar en `CategorySeederTests` que una Subcategoría semilla resuelve el color de su Categoría y que solo "Otros" es `isProtected`; verificar que pasan
- [x] 3.2 Crear `CategoryDraft.swift`, `CategoryFormRoute.swift` (Identifiable) y `CategoryValidator.swift` con `CategoryValidationError` y sus mensajes; verificar con `BudgetSpyTests/CategoryValidatorTests.swift`: vacío y solo espacios → "El nombre es obligatorio"; "casa", "otros" y "vehiculo" duplican; "Casa" → "CASA" al editar no duplica; Subcategoría duplicada en la misma Categoría con el mensaje "Ya existe esa Subcategoría en Casa"; mismo nombre en otra Categoría y nombre igual a una Categoría son válidos
- [x] 3.3 Crear `Features/Categories/ViewModels/CategoryFormViewModel.swift` (design.md §5) y verificar con `BudgetSpyTests/CategoryFormViewModelTests.swift`: valores por defecto (primer ícono, Rojo); truncado a 30 caracteres; error visible solo tras editar el nombre; `canSave` falso al abrir; `hasChanges`; títulos y `showsColorPicker` por ruta; crear Categoría guarda el nombre recortado; crear Subcategoría asigna el padre y deja `colorName` en `nil`; editar Categoría cambia nombre, ícono y color y sus Subcategorías resuelven el nuevo color; editar "Otros" no guarda; error de guardado hace rollback y activa la alerta
- [x] 3.4 Crear `Features/Categories/ViewModels/CategoryDeletionViewModel.swift` (design.md §6) y verificar con `BudgetSpyTests/CategoryDeletionViewModelTests.swift`: "Otros" no queda pendiente; mensaje con "sus 2 subcategorías", singular y sin mención; confirmar elimina la Categoría y sus Subcategorías; eliminar una Subcategoría conserva las demás; cancelar no cambia nada

## 4. Vistas

- [x] 4.1 Crear `Views/CategoryBadge.swift`, `Views/CategoryIconPicker.swift` y `Views/CategoryColorPicker.swift` con etiquetas de accesibilidad en español y rasgo seleccionado, cada una con `#Preview` en claro y oscuro; verificar que los previews compilan y se ven
- [x] 4.2 Crear `Views/CategoryFormView.swift` (hoja con `NavigationStack`, vista previa, nombre con error debajo, selectores, "Cancelar"/"Guardar", `interactiveDismissDisabled(hasChanges)`, diálogo de descarte, alerta de error) con `#Preview` para las cuatro rutas; verificar en el preview que Subcategoría no muestra selector de color y que "Guardar" está deshabilitado con nombre vacío
- [x] 4.3 Crear `Views/CategoryDetailView.swift` (datos, Subcategorías ordenadas o "Sin subcategorías", "Agregar subcategoría", "Editar", swipe "Eliminar" en Subcategorías con confirmación, sin acciones en "Otros") con `#Preview` de "Casa" y de "Otros"; verificar en los previews el orden y la ausencia de acciones en "Otros"
- [x] 4.4 Crear `Views/CategoryListView.swift` (`@FetchRequest` de Categorías ordenadas con `localizedStandardCompare`, botón "+", swipe "Eliminar" excepto "Otros", navegación al detalle) con `#Preview`; verificar en el preview el orden Casa, Comida, Compras, Deporte, Otros, Vehículo
- [x] 4.5 Agregar `NavigationLink("Categorías")` en `Features/Settings/Views/MasterDataView.swift` después de "Tipos de movimiento" y conservar su `#Preview`; verificar en el preview los tres ítems en orden

## 5. Verificación integral

- [x] 5.1 Ejecutar todas las pruebas (`xcodebuild test` del esquema BudgetSpy en un simulador iOS 26) y verificar que pasan, incluidas las existentes
- [x] 5.2 En el simulador, recorrer CA1–CA14 del prompt (Docs/propose.categoryConfig.txt) sobre una instalación limpia y sobre una instalación con datos de la versión 3; verificar cada uno, incluido cerrar y reabrir la app para CA3 y CA13
- [x] 5.3 Verificar CA15 en el simulador: VoiceOver (Accessibility Inspector) en filas de Categoría y Subcategoría y en los selectores, tamaño de texto de accesibilidad más grande en lista, detalle y formulario, y los 12 colores en modo claro y oscuro
- [x] 5.4 Ejecutar `openspec validate add-categories --strict` y verificar que es válido
