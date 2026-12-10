# categories Specification

## Purpose

Define las Categorías y Subcategorías con las que el usuario va a clasificar sus Movimientos: las Categorías semilla que se crean la primera vez que se abre la app, la Categoría de respaldo "Otros", y cómo el usuario las consulta, crea, edita y elimina desde Configuración → Datos Maestros → Categorías.

## Requirements

### Requirement: Categorías semilla
La primera vez que se abre la app, el sistema MUST crear estas Categorías, con sus Subcategorías, colores e íconos (formato: nombre — ícono SF Symbol):

| Categoría | Color | Ícono | Subcategorías |
|---|---|---|---|
| Casa | Amarillo | house.fill | Alquiler — key.fill; Servicios — lightbulb.fill; Reparación — hammer.fill |
| Comida | Rojo | fork.knife | Restaurante — takeoutbag.and.cup.and.straw.fill; Bar — wineglass.fill; Salidas — party.popper.fill |
| Compras | Azul | bag.fill | Ropa — tshirt.fill; Tecnología — laptopcomputer |
| Deporte | Verde | figure.run | Gym — dumbbell.fill; Terapia — cross.case.fill |
| Vehículo | Morado | car.fill | Gasolina — fuelpump.fill; Seguro — checkmark.shield.fill; Parqueo — parkingsign.circle.fill; Mantenimiento — wrench.and.screwdriver.fill |
| Otros | Gris | ellipsis.circle.fill | (ninguna) |

El sistema MUST crear las Categorías semilla solo en la primera apertura y MUST NOT duplicarlas en aperturas posteriores. Si el usuario elimina o renombra una Categoría o Subcategoría semilla, el sistema MUST NOT volver a crearla. Si al abrir la app no existe la Categoría "Otros", el sistema MUST crearla.

#### Scenario: Primera apertura
- **WHEN** el usuario abre la app por primera vez
- **THEN** existen exactamente las Categorías Casa, Comida, Compras, Deporte, Otros y Vehículo, cada una con las Subcategorías, el color y los íconos de la tabla
- **AND** "Otros" es gris y no tiene Subcategorías

#### Scenario: Aperturas repetidas
- **WHEN** el usuario cierra y abre la app varias veces sin cambiar nada
- **THEN** siguen existiendo exactamente las 6 Categorías semilla y sus 14 Subcategorías, sin duplicados

#### Scenario: Semilla eliminada no se recrea
- **WHEN** el usuario elimina la Categoría "Deporte", cierra la app y la vuelve a abrir
- **THEN** "Deporte" y sus Subcategorías "Gym" y "Terapia" no existen

#### Scenario: Semilla renombrada no se recrea
- **WHEN** el usuario renombra "Casa" a "Hogar", cierra la app y la vuelve a abrir
- **THEN** existe "Hogar" con sus Subcategorías y no existe una nueva Categoría "Casa"

#### Scenario: Falta "Otros" al abrir la app
- **WHEN** al abrir la app ya se habían creado las Categorías semilla pero no existe "Otros"
- **THEN** el sistema crea solo "Otros", gris, con el ícono ellipsis.circle.fill y sin Subcategorías
- **AND** no vuelve a crear ninguna otra Categoría semilla

### Requirement: Categoría "Otros"
La Categoría "Otros" MUST existir siempre. El usuario MUST NOT poder editar su nombre, su ícono ni su color, MUST NOT poder eliminarla y MUST NOT poder agregarle Subcategorías. En este change "Otros" solo se crea y se muestra.

#### Scenario: Detalle de "Otros" sin acciones
- **WHEN** el usuario abre el detalle de "Otros"
- **THEN** no se ve el botón "Editar" ni el botón "Agregar subcategoría"
- **AND** se ve el texto "Sin subcategorías"

#### Scenario: "Otros" no se puede eliminar
- **WHEN** el usuario desliza a la izquierda sobre "Otros" en la lista de Categorías
- **THEN** no aparece ninguna acción

#### Scenario: Solo queda "Otros"
- **WHEN** el usuario elimina todas las demás Categorías
- **THEN** la lista de Categorías muestra solo "Otros"

### Requirement: Datos de una Categoría y de una Subcategoría
Una Categoría MUST tener nombre, ícono y color. Una Subcategoría MUST tener nombre e ícono y MUST pertenecer a una sola Categoría, la Categoría en la que se creó, que MUST NOT cambiar después. Una Subcategoría MUST NOT tener Subcategorías.

- Nombre: obligatorio, de 1 a 30 caracteres sin contar los espacios al inicio y al final, que el sistema MUST quitar al guardar. El campo MUST NOT permitir escribir más de 30 caracteres. Un nombre vacío o con solo espacios MUST mostrar el error "El nombre es obligatorio".
- Ícono: obligatorio; se elige de una lista fija de íconos de categorías de gasto comunes (hogar, comida, transporte, salud, ocio, compras, mascotas, educación, viajes, entre otros) que incluye todos los íconos de las Categorías semilla. Por defecto, el primero de la lista. El ícono de una Subcategoría puede ser igual o distinto al de su Categoría.
- Color (solo Categorías): obligatorio; se elige de esta paleta fija de 12 colores: Rojo, Naranja, Amarillo, Verde, Menta, Turquesa, Azul, Índigo, Morado, Rosa, Marrón y Gris. Por defecto, Rojo. Varias Categorías pueden tener el mismo color.
- Una Subcategoría MUST mostrarse siempre con el color de su Categoría; el usuario MUST NOT poder elegir el color de una Subcategoría.

#### Scenario: Nombre válido
- **WHEN** el usuario escribe "Mascotas" como nombre
- **THEN** no se muestra ningún error en el nombre

#### Scenario: Nombre vacío
- **WHEN** el usuario deja el nombre vacío o escribe solo espacios
- **THEN** se muestra "El nombre es obligatorio" debajo del campo nombre
- **AND** "Guardar" queda deshabilitado

#### Scenario: Límite de 30 caracteres
- **WHEN** el usuario escribe un nombre de 30 caracteres e intenta escribir uno más
- **THEN** el campo conserva solo los primeros 30 caracteres

#### Scenario: Espacios al inicio y al final
- **WHEN** el usuario guarda una Categoría con el nombre "  Mascotas  "
- **THEN** la Categoría se guarda con el nombre "Mascotas"

#### Scenario: Valores por defecto
- **WHEN** el usuario abre el formulario para crear una Categoría
- **THEN** el ícono seleccionado es el primero de la lista y el color seleccionado es Rojo

### Requirement: Nombres únicos
El sistema MUST comparar los nombres sin distinguir mayúsculas ni tildes y sin contar los espacios al inicio y al final. MUST NOT existir dos Categorías con el mismo nombre; si el usuario escribe el nombre de otra Categoría, el sistema MUST mostrar el error "Ya existe una Categoría con ese nombre". Dentro de una misma Categoría MUST NOT existir dos Subcategorías con el mismo nombre; si el usuario lo intenta, el sistema MUST mostrar el error "Ya existe esa Subcategoría en <Categoría>". El sistema MUST permitir que una Subcategoría se llame igual que una Subcategoría de otra Categoría o igual que una Categoría. Mantener el nombre propio, o cambiarlo solo en mayúsculas o tildes, MUST NOT dar error de duplicado.

#### Scenario: Categoría duplicada
- **WHEN** existen "Casa" y "Otros" y el usuario escribe "casa" u "otros" como nombre de una Categoría nueva
- **THEN** se muestra "Ya existe una Categoría con ese nombre" debajo del campo nombre
- **AND** "Guardar" queda deshabilitado

#### Scenario: Duplicado sin tildes
- **WHEN** existe "Vehículo" y el usuario escribe "vehiculo" como nombre de una Categoría nueva
- **THEN** se muestra "Ya existe una Categoría con ese nombre"

#### Scenario: Renombrar a otra Categoría existente
- **WHEN** el usuario edita "Comida" y escribe "Casa" como nombre
- **THEN** se muestra "Ya existe una Categoría con ese nombre" y "Guardar" queda deshabilitado

#### Scenario: Subcategoría duplicada en la misma Categoría
- **WHEN** "Casa" tiene la Subcategoría "Servicios" y el usuario crea otra Subcategoría "servicios" en "Casa"
- **THEN** se muestra "Ya existe esa Subcategoría en Casa" y "Guardar" queda deshabilitado

#### Scenario: Mismo nombre en otra Categoría
- **WHEN** "Casa" tiene la Subcategoría "Servicios" y el usuario crea la Subcategoría "Servicios" en "Vehículo"
- **THEN** la Subcategoría se guarda sin error

#### Scenario: Subcategoría con el nombre de una Categoría
- **WHEN** el usuario crea la Subcategoría "Compras" en "Casa"
- **THEN** la Subcategoría se guarda sin error

#### Scenario: Mantener el propio nombre
- **WHEN** el usuario edita "Casa" y deja "Casa" o escribe "CASA"
- **THEN** no se muestra error de duplicado y puede guardar

### Requirement: Lista de Categorías
Al tocar "Categorías" en Datos Maestros, el sistema MUST mostrar la pantalla "Categorías" con todas las Categorías, cada una con su ícono dentro de un círculo de su color y su nombre, ordenadas alfabéticamente sin distinguir mayúsculas ni tildes. La lista MUST NOT mostrar las Subcategorías. Tocar una Categoría MUST abrir su detalle. Los cambios hechos en un formulario MUST verse de inmediato en la lista.

#### Scenario: Lista inicial
- **WHEN** el usuario entra por primera vez a Configuración → Datos Maestros → Categorías
- **THEN** ve, en este orden, Casa, Comida, Compras, Deporte, Otros y Vehículo, cada una con su ícono en un círculo de su color

#### Scenario: Orden sin distinguir mayúsculas ni tildes
- **WHEN** existen las Categorías "Ahorro", "árboles" y "Bebé"
- **THEN** la lista las muestra en el orden "Ahorro", "árboles", "Bebé"

#### Scenario: Abrir el detalle
- **WHEN** el usuario toca "Casa" en la lista
- **THEN** se abre el detalle de "Casa"

### Requirement: Detalle de una Categoría
El detalle de una Categoría MUST mostrar su ícono en un círculo de su color, su nombre, y la lista de sus Subcategorías, cada una con su ícono en el color de la Categoría y su nombre, ordenadas alfabéticamente sin distinguir mayúsculas ni tildes. El detalle MUST NOT mostrar el nombre del color. Si la Categoría no tiene Subcategorías, el sistema MUST mostrar el texto "Sin subcategorías". El detalle de cualquier Categoría excepto "Otros" MUST mostrar el botón "Editar" y el botón "Agregar subcategoría".

#### Scenario: Detalle con Subcategorías
- **WHEN** el usuario abre el detalle de "Vehículo" en la primera apertura
- **THEN** ve el ícono car.fill en un círculo morado y el nombre "Vehículo", sin el texto del color
- **AND** ve, en este orden, Gasolina, Mantenimiento, Parqueo y Seguro, con sus íconos en morado

#### Scenario: Detalle sin Subcategorías
- **WHEN** el usuario abre el detalle de una Categoría que no tiene Subcategorías
- **THEN** se muestra el texto "Sin subcategorías"

#### Scenario: Acciones del detalle
- **WHEN** el usuario abre el detalle de "Casa"
- **THEN** se ven los botones "Editar" y "Agregar subcategoría"

### Requirement: Crear una Categoría
La pantalla "Categorías" MUST tener un botón "+" en su barra. Al tocarlo, el sistema MUST abrir un formulario modal "Nueva categoría" con nombre, ícono y color, una vista previa del ícono en el color elegido y los botones "Cancelar" y "Guardar". "Guardar" MUST estar habilitado solo cuando el nombre es válido. Al guardar, el formulario MUST cerrarse y la nueva Categoría MUST aparecer en la lista en su posición alfabética, sin Subcategorías. Si no se puede guardar, el sistema MUST mostrar una alerta "No se pudo guardar la Categoría. Intenta de nuevo." y mantener el formulario abierto con lo escrito.

#### Scenario: Crear una Categoría
- **WHEN** el usuario toca "+", escribe "Mascotas", elige el ícono pawprint.fill y el color Naranja, y toca "Guardar"
- **THEN** el formulario se cierra y "Mascotas" aparece en la lista entre "Deporte" y "Otros", con el ícono en un círculo naranja

#### Scenario: Vista previa
- **WHEN** el usuario cambia el ícono o el color en el formulario
- **THEN** la vista previa muestra de inmediato el ícono elegido en el color elegido

#### Scenario: Guardar deshabilitado al abrir
- **WHEN** el usuario abre el formulario "Nueva categoría" y aún no escribe un nombre
- **THEN** "Guardar" está deshabilitado

#### Scenario: Error al guardar
- **WHEN** el usuario toca "Guardar" y el sistema no puede guardar la Categoría
- **THEN** se muestra la alerta "No se pudo guardar la Categoría. Intenta de nuevo."
- **AND** el formulario sigue abierto con los datos escritos

### Requirement: Crear una Subcategoría
Al tocar "Agregar subcategoría" en el detalle de una Categoría, el sistema MUST abrir un formulario modal "Nueva subcategoría" con nombre e ícono, una vista previa del ícono en el color de la Categoría y los botones "Cancelar" y "Guardar"; el formulario MUST NOT permitir elegir color. "Guardar" MUST estar habilitado solo cuando el nombre es válido. Al guardar, el formulario MUST cerrarse y el detalle MUST mostrar la nueva Subcategoría en su posición alfabética, con el color de la Categoría. Las Subcategorías MUST NOT tener la opción "Agregar subcategoría". Si no se puede guardar, el sistema MUST mostrar una alerta "No se pudo guardar la Subcategoría. Intenta de nuevo." y mantener el formulario abierto con lo escrito.

#### Scenario: Agregar una Subcategoría
- **WHEN** el usuario abre el detalle de "Casa", toca "Agregar subcategoría", escribe "Internet", elige un ícono y toca "Guardar"
- **THEN** el formulario se cierra y el detalle de "Casa" muestra "Internet" entre "Alquiler" y "Reparación", con su ícono en amarillo

#### Scenario: Sin selector de color
- **WHEN** se muestra el formulario "Nueva subcategoría" de "Casa"
- **THEN** no hay selector de color y la vista previa muestra el ícono en amarillo

#### Scenario: Las Subcategorías no admiten Subcategorías
- **WHEN** el usuario toca una Subcategoría en el detalle de su Categoría
- **THEN** se abre el formulario de esa Subcategoría y en ningún lugar aparece "Agregar subcategoría" para ella

### Requirement: Editar una Categoría
Al tocar "Editar" en el detalle de una Categoría, el sistema MUST abrir un formulario modal "Editar categoría" con su nombre, ícono y color actuales. Al guardar, el formulario MUST cerrarse y los cambios MUST verse de inmediato en el detalle y en la lista, que MUST reordenarse si cambió el nombre. Si cambia el color, todas sus Subcategorías MUST mostrarse de inmediato con el nuevo color. "Guardar" MUST estar habilitado solo cuando el nombre es válido. Si no se puede guardar, el sistema MUST mostrar la alerta "No se pudo guardar la Categoría. Intenta de nuevo." y mantener el formulario abierto.

#### Scenario: Renombrar y cambiar ícono y color
- **WHEN** el usuario edita "Casa", escribe "Hogar", elige otro ícono y el color Verde, y toca "Guardar"
- **THEN** el detalle muestra "Hogar" con el nuevo ícono en un círculo verde
- **AND** "Alquiler", "Servicios" y "Reparación" se ven en verde
- **AND** en la lista, "Hogar" aparece entre "Deporte" y "Otros" y ya no existe "Casa"

#### Scenario: Formulario con valores actuales
- **WHEN** el usuario toca "Editar" en el detalle de "Comida"
- **THEN** el formulario muestra el nombre "Comida", el ícono fork.knife y el color Rojo seleccionados

### Requirement: Editar una Subcategoría
Al tocar una Subcategoría en el detalle de su Categoría, el sistema MUST abrir un formulario modal "Editar subcategoría" con su nombre e ícono actuales y la vista previa en el color de su Categoría, sin selector de color. Al guardar, el formulario MUST cerrarse y el detalle MUST mostrar los cambios de inmediato, reordenado si cambió el nombre. "Guardar" MUST estar habilitado solo cuando el nombre es válido. Si no se puede guardar, el sistema MUST mostrar la alerta "No se pudo guardar la Subcategoría. Intenta de nuevo." y mantener el formulario abierto.

#### Scenario: Renombrar una Subcategoría
- **WHEN** el usuario toca "Gym" en el detalle de "Deporte", escribe "Gimnasio", elige otro ícono y toca "Guardar"
- **THEN** el detalle de "Deporte" muestra "Gimnasio" con el nuevo ícono en verde, antes de "Terapia"

#### Scenario: No se puede cambiar el color
- **WHEN** se muestra el formulario "Editar subcategoría" de "Gym"
- **THEN** no hay selector de color

### Requirement: Eliminar Categorías y Subcategorías
Al deslizar a la izquierda sobre una Categoría (excepto "Otros") en la lista, o sobre una Subcategoría en el detalle de su Categoría, el sistema MUST mostrar la acción "Eliminar". Al tocarla, el sistema MUST pedir confirmación antes de eliminar. Si la Categoría tiene Subcategorías, el mensaje de confirmación MUST advertir que también se eliminan sus N Subcategorías. Al confirmar, el sistema MUST eliminar de forma definitiva la Categoría con todas sus Subcategorías, o solo la Subcategoría. Al cancelar, nada MUST cambiar. Si no se puede eliminar, el sistema MUST mostrar la alerta "No se pudo eliminar. Intenta de nuevo." y nada MUST cambiar.

#### Scenario: Eliminar una Categoría con Subcategorías
- **WHEN** el usuario desliza a la izquierda sobre "Deporte" y toca "Eliminar"
- **THEN** se pide confirmación con un mensaje que advierte que también se eliminan sus 2 Subcategorías
- **AND** al confirmar, "Deporte", "Gym" y "Terapia" dejan de existir y "Deporte" desaparece de la lista

#### Scenario: Eliminar una Categoría sin Subcategorías
- **WHEN** el usuario elimina una Categoría que no tiene Subcategorías
- **THEN** el mensaje de confirmación no menciona Subcategorías

#### Scenario: Eliminar una Subcategoría
- **WHEN** el usuario desliza a la izquierda sobre "Bar" en el detalle de "Comida", toca "Eliminar" y confirma
- **THEN** "Bar" desaparece del detalle y "Comida" conserva "Restaurante" y "Salidas"

#### Scenario: Eliminar la última Subcategoría
- **WHEN** el usuario elimina "Ropa" y "Tecnología" del detalle de "Compras"
- **THEN** el detalle de "Compras" muestra "Sin subcategorías"

#### Scenario: Cancelar la eliminación
- **WHEN** el usuario toca "Eliminar" sobre "Casa" y luego cancela la confirmación
- **THEN** "Casa" y sus Subcategorías siguen existiendo

### Requirement: Descartar cambios en los formularios
Al tocar "Cancelar" en un formulario de Categoría o Subcategoría con cambios sin guardar, el sistema MUST pedir confirmación para descartarlos, con las opciones "Descartar cambios" y "Seguir editando". Con cambios sin guardar, el formulario MUST NOT cerrarse al deslizarlo hacia abajo. Sin cambios, el formulario MUST cerrarse directamente, con "Cancelar" o deslizándolo hacia abajo.

#### Scenario: Cancelar con cambios
- **WHEN** el usuario escribe un nombre en "Nueva categoría" y toca "Cancelar"
- **THEN** se pide confirmación para descartar los cambios
- **AND** con "Descartar cambios" el formulario se cierra sin guardar nada, y con "Seguir editando" sigue abierto con lo escrito

#### Scenario: Cancelar sin cambios
- **WHEN** el usuario abre "Editar categoría" de "Casa" y toca "Cancelar" sin cambiar nada
- **THEN** el formulario se cierra directamente, sin confirmación

#### Scenario: Deslizar hacia abajo con cambios
- **WHEN** el usuario cambia el color en "Editar categoría" e intenta cerrar el formulario deslizando hacia abajo
- **THEN** el formulario no se cierra y sigue mostrando los cambios
- **AND** el usuario puede descartarlos con "Cancelar" y la confirmación

### Requirement: Accesibilidad de Categorías
Con VoiceOver, cada fila de Categoría MUST leerse con su nombre, y cada fila de Subcategoría MUST leerse como "<nombre>, subcategoría de <Categoría>"; los íconos MUST NOT anunciarse por separado. En los formularios, cada ícono y cada color de los selectores MUST anunciar un nombre en español y su estado seleccionado. Con tamaños de texto de accesibilidad grandes, las filas MUST mostrar el nombre completo sin cortarlo. Los íconos y colores MUST ser legibles en modo claro y en modo oscuro.

#### Scenario: VoiceOver en una Subcategoría
- **WHEN** VoiceOver enfoca la fila "Alquiler" en el detalle de "Casa"
- **THEN** VoiceOver lee "Alquiler, subcategoría de Casa"

#### Scenario: VoiceOver en una Categoría
- **WHEN** VoiceOver enfoca la fila "Casa" en la lista de Categorías
- **THEN** VoiceOver lee "Casa" sin anunciar el ícono por separado

#### Scenario: VoiceOver en el selector de color
- **WHEN** VoiceOver enfoca el color Rojo seleccionado en el formulario de Categoría
- **THEN** VoiceOver lee "Rojo" y que está seleccionado

#### Scenario: Texto grande
- **WHEN** el usuario tiene un tamaño de texto de accesibilidad grande y abre la lista o un detalle
- **THEN** los nombres de Categorías y Subcategorías se ven completos

#### Scenario: Modo oscuro
- **WHEN** la app se ve en modo oscuro
- **THEN** los íconos, sus círculos de color y los nombres de la lista y del detalle son legibles
