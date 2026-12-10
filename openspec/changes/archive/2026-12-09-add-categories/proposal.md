# Propuesta: add-categories

## Why

BudgetSpy va a clasificar los Movimientos por Categoría, pero hoy la app no tiene Categorías. Antes de poder asignarlas a los Movimientos (change futuro), el usuario necesita un conjunto inicial de Categorías y Subcategorías útil desde la primera apertura, y poder adaptarlo a sus gastos desde Configuración → Datos Maestros.

## What Changes

- La pantalla Datos Maestros pasa a tener un tercer ítem, **"Categorías"**, después de "Tipos de cuenta" y "Tipos de movimiento". Abre la nueva pantalla "Categorías".
- La primera vez que se abre la app se crean 6 Categorías semilla con sus Subcategorías, íconos y colores: Casa, Comida, Compras, Deporte, Vehículo y "Otros". Abrir la app varias veces nunca las duplica, y las que el usuario elimina o renombra no se vuelven a crear. "Otros" siempre existe: si falta al abrir la app, se crea.
- La pantalla "Categorías" lista las Categorías (ícono en un círculo de su color y nombre) en orden alfabético. Tocar una abre su detalle, con sus datos y sus Subcategorías en orden alfabético, o el texto "Sin subcategorías".
- El usuario puede **crear** Categorías (nombre, ícono y color) con el botón "+" y Subcategorías (nombre e ícono) con "Agregar subcategoría"; **editar** nombre, ícono y color de una Categoría y nombre e ícono de una Subcategoría; y **eliminar** Categorías y Subcategorías deslizando a la izquierda, con confirmación. Eliminar una Categoría elimina también sus Subcategorías.
- Las Subcategorías siempre se ven con el color de su Categoría. Los nombres son únicos sin distinguir mayúsculas ni tildes: entre Categorías, y entre las Subcategorías de una misma Categoría.
- "Otros" no se puede editar ni eliminar y no admite Subcategorías.
- El requisito "Datos Maestros en Configuración" de `account-types` deja de exigir exactamente 2 ítems en Datos Maestros. De paso se corrige su texto, que todavía decía que Configuración tiene un único ítem, aunque `app-navigation` ya define dos ("Datos Maestros" y "Apariencia").

### Decisiones de negocio

| Fecha | Decisión |
|---|---|
| 2026-12-09 | Las Categorías se gestionan desde Configuración → Datos Maestros → "Categorías", tercer ítem de la lista. |
| 2026-12-09 | Solo hay dos niveles: Categoría y Subcategoría. Una Subcategoría pertenece a una sola Categoría y no se puede mover a otra. |
| 2026-12-09 | Nombre obligatorio de 1 a 30 caracteres, sin contar los espacios al inicio y al final. No se puede escribir el carácter 31. |
| 2026-12-09 | El ícono se elige de una lista fija de SF Symbols de gastos comunes; por defecto, el primero de la lista. |
| 2026-12-09 | El color se elige de una paleta fija de 12 colores (Rojo, Naranja, Amarillo, Verde, Menta, Turquesa, Azul, Índigo, Morado, Rosa, Marrón, Gris); por defecto, Rojo. Varias Categorías pueden compartir color. |
| 2026-12-09 | Las Subcategorías no tienen color propio: siempre usan el de su Categoría, también cuando este cambia. |
| 2026-12-09 | Unicidad sin distinguir mayúsculas ni tildes: entre Categorías, y entre Subcategorías de la misma Categoría. Una Subcategoría puede llamarse igual que una Categoría. |
| 2026-12-09 | Categorías semilla: Casa, Comida, Compras, Deporte, Vehículo y "Otros", con las Subcategorías, colores e íconos de la spec `categories`. Se crean solo la primera vez; las eliminadas o renombradas no se recrean. |
| 2026-12-09 | "Otros" es la Categoría de respaldo: siempre existe, no se puede editar ni eliminar y no admite Subcategorías. |
| 2026-12-09 | La eliminación es definitiva y pide confirmación; al eliminar una Categoría se eliminan sus Subcategorías y el mensaje dice cuántas. |
| 2026-12-09 | Cancelar o volver desde un formulario con cambios sin guardar pide confirmación para descartarlos. |

### Fuera de alcance

- Asignar Categorías a Movimientos y usar "Otros" en "Saldo inicial" o "Ajuste de saldo" (change futuro, que también definirá qué pasa con los Movimientos al eliminar una Categoría o Subcategoría).
- Tipo de movimiento por Categoría (Gasto o Ingreso).
- Proponer el ícono automáticamente a partir del nombre.
- Reordenar Categorías a mano, archivarlas, buscarlas o filtrarlas.
- Mover una Subcategoría a otra Categoría o convertir una Subcategoría en Categoría (y al revés).
- Restaurar las Categorías semilla eliminadas.
- Presupuestos o informes por Categoría.
- Cambios en Tipos de cuenta, Tipos de movimiento, Apariencia o en la pantalla Configuración.

## Capabilities

### New Capabilities
- `categories`: Categorías y Subcategorías — semillas, consulta (lista y detalle), creación, edición y eliminación desde Configuración → Datos Maestros, con sus reglas de validación, unicidad y la Categoría "Otros".

### Modified Capabilities
- `account-types`: el requisito "Datos Maestros en Configuración" pasa de 2 a 3 ítems en Datos Maestros ("Tipos de cuenta", "Tipos de movimiento" y "Categorías") y deja de decir que Configuración tiene un único ítem.

## Impact

- **Modelo de datos**: nueva versión del modelo Core Data con la entidad `Category` (relación consigo misma Categoría ↔ Subcategorías). Migración ligera; las entidades existentes no cambian.
- **Persistencia**: nuevo seeder de Categorías que se ejecuta al iniciar, junto a los de Tipos de cuenta y Tipos de movimiento.
- **Código**: nueva feature `Features/Categories/` (lista, detalle, formulario, ViewModels, paleta e íconos); `MasterDataView` agrega el ítem "Categorías".
- **Pruebas**: nuevas pruebas del seeder, del validador y de los ViewModels de Categorías.
- **Dependencias**: ninguna nueva.
