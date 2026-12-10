# Spec Delta

## MODIFIED Requirements

### Requirement: Datos Maestros en Configuración
La pantalla de Configuración MUST mostrar el ítem "Datos Maestros" (la lista completa de Configuración la define la capability `app-navigation`). Al tocarlo, el sistema MUST mostrar la pantalla "Datos Maestros" con una lista que tiene exactamente 3 ítems, en este orden: "Tipos de cuenta", "Tipos de movimiento" (ver capability `movement-types`) y "Categorías" (ver capability `categories`).

#### Scenario: Entrar a Datos Maestros
- **WHEN** el usuario está en Configuración y toca "Datos Maestros"
- **THEN** se muestra la pantalla "Datos Maestros" con los ítems "Tipos de cuenta", "Tipos de movimiento" y "Categorías", en ese orden
- **AND** no se ve ningún otro ítem

#### Scenario: Configuración solo tiene Datos Maestros
- **WHEN** se muestra la pantalla de Configuración
- **THEN** "Datos Maestros" es el primer ítem de la lista y el único que abre otra pantalla (el resto de la lista lo define la capability `app-navigation`)

#### Scenario: Entrar a Tipos de movimiento
- **WHEN** el usuario está en Datos Maestros y toca "Tipos de movimiento"
- **THEN** se muestra la pantalla "Tipos de movimiento"

#### Scenario: Entrar a Categorías
- **WHEN** el usuario está en Datos Maestros y toca "Categorías"
- **THEN** se muestra la pantalla "Categorías"
