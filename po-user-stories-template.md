# Plantilla de Historias de Usuario - Product Owner

## Formato Estándar de Historia de Usuario

```
Como [tipo de usuario],
Quiero [funcionalidad/objetivo],
Para que [beneficio/valor].
```

## Criterios de Aceptación

### Formato Given-When-Then
```
Dado que [contexto inicial],
Cuando [acción del usuario],
Entonces [resultado esperado].
```

## Plantilla Completa

### Historia de Usuario #[ID]
**Título:** [Título descriptivo de la historia]

**Como** [rol del usuario]
**Quiero** [descripción de la funcionalidad]
**Para que** [beneficio o valor que aporta]

#### Criterios de Aceptación
1. **Dado que** [condición inicial]
   **Cuando** [acción del usuario]
   **Entonces** [resultado esperado]

2. **Dado que** [condición inicial]
   **Cuando** [acción del usuario]
   **Entonces** [resultado esperado]

3. **Dado que** [condición inicial]
   **Cuando** [acción del usuario]
   **Entonces** [resultado esperado]

#### Notas Adicionales
- [Cualquier información adicional relevante]
- [Dependencias con otras historias]
- [Consideraciones técnicas]

#### Definición de Hecho (Definition of Done)
- [ ] Código desarrollado y revisado
- [ ] Pruebas unitarias implementadas
- [ ] Pruebas de integración pasando
- [ ] Documentación actualizada
- [ ] Revisión de UX/UI completada
- [ ] Pruebas de aceptación del usuario exitosas

---

## Ejemplos de Historias de Usuario

### Historia de Usuario #001
**Título:** Login de usuario en el sistema

**Como** usuario registrado
**Quiero** iniciar sesión en el sistema
**Para que** pueda acceder a mi cuenta personal y realizar operaciones

#### Criterios de Aceptación
1. **Dado que** soy un usuario registrado
   **Cuando** ingreso mi email y contraseña correctos
   **Entonces** el sistema me permite acceder al dashboard principal

2. **Dado que** ingreso credenciales incorrectas
   **Cuando** intento iniciar sesión
   **Entonces** el sistema muestra un mensaje de error claro

3. **Dado que** mi cuenta está bloqueada
   **Cuando** intento iniciar sesión
   **Entonces** el sistema me informa sobre el bloqueo y las opciones disponibles

### Historia de Usuario #002
**Título:** Gestión de productos en inventario

**Como** administrador del sistema
**Quiero** agregar, editar y eliminar productos del inventario
**Para que** pueda mantener actualizada la información de productos disponibles

#### Criterios de Aceptación
1. **Dado que** soy un administrador autenticado
   **Cuando** accedo al módulo de inventario
   **Entonces** puedo ver la lista completa de productos

2. **Dado que** quiero agregar un nuevo producto
   **Cuando** completo el formulario con la información requerida
   **Entonces** el producto se guarda y aparece en la lista

3. **Dado que** quiero eliminar un producto
   **Cuando** selecciono la opción de eliminar
   **Entonces** el sistema solicita confirmación antes de proceder

## Consejos para Escribir Buenas Historias de Usuario

### Características INVEST
- **I**ndependiente: Cada historia debe ser independiente de otras
- **N**egociable: Los detalles pueden ser discutidos y refinados
- **V**aliosa: Debe aportar valor al usuario final
- **E**stimable: Debe ser posible estimar el esfuerzo requerido
- **S**mall (Pequeña): Debe ser completable en un sprint
- **T**esteable: Debe ser posible probar que está terminada

### Errores Comunes a Evitar
- Historias demasiado técnicas
- Falta de criterios de aceptación claros
- Historias demasiado grandes (épicas sin dividir)
- No especificar el valor para el usuario
- Criterios de aceptación ambiguos

### Técnicas de Refinamiento
1. **User Story Mapping:** Mapear el viaje del usuario
2. **Story Splitting:** Dividir historias grandes en más pequeñas
3. **Three C's:** Card, Conversation, Confirmation
4. **Definition of Ready:** Criterios que debe cumplir antes del desarrollo

## Roles de Usuario Comunes

- **Usuario final/Cliente:** Persona que usa el producto
- **Administrador:** Gestiona el sistema y usuarios
- **Operador:** Realiza operaciones específicas del negocio
- **Supervisor:** Supervisa y aprueba procesos
- **Invitado:** Usuario no registrado con acceso limitado

## Plantilla para Épicas

### Épica: [Nombre de la Épica]
**Descripción:** [Descripción general de la funcionalidad]

**Objetivo de Negocio:** [Qué problema resuelve o qué oportunidad aprovecha]

**Historias de Usuario Relacionadas:**
- Historia #001: [Título]
- Historia #002: [Título]
- Historia #003: [Título]

**Criterios de Aceptación de la Épica:**
- [Criterio global 1]
- [Criterio global 2]
- [Criterio global 3]