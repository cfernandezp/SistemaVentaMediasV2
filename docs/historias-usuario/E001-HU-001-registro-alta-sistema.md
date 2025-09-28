# E001-HU-001: Registro de Alta al Sistema Web

## 📋 INFORMACIÓN DE LA HISTORIA
- **Código**: E001-HU-001
- **Épica**: E001 - Autenticación y Autorización
- **Título**: Registro de Alta al Sistema Web
- **Story Points**: 8 pts
- **Estado**: ✅ Completado (27/09/2024)

## 🎯 HISTORIA DE USUARIO
**Como** usuario nuevo del sistema de medias
**Quiero** registrarme con email, contraseña y nombre completo
**Para** solicitar acceso al sistema y esperar aprobación del administrador

## ✅ CRITERIOS DE ACEPTACIÓN

### CA-001: Formulario de Registro Exitoso
- [ ] **DADO** que soy un nuevo usuario sin cuenta
- [ ] **CUANDO** accedo a la página de registro
- [ ] **ENTONCES** debo ver un formulario con:
  - [ ] Campo Email (obligatorio)
  - [ ] Campo Contraseña (obligatorio)
  - [ ] Campo Confirmar Contraseña (obligatorio)
  - [ ] Campo Nombre Completo (obligatorio)
  - [ ] Botón "Registrarse"
  - [ ] Enlace "¿Ya tienes cuenta? Inicia sesión"

### CA-002: Validaciones de Campos
- [ ] **DADO** que estoy en el formulario de registro
- [ ] **CUANDO** dejo el email vacío
- [ ] **ENTONCES** debo ver "Email es requerido"
- [ ] **CUANDO** ingreso email con formato inválido
- [ ] **ENTONCES** debo ver "Formato de email inválido"
- [ ] **CUANDO** dejo la contraseña vacía
- [ ] **ENTONCES** debo ver "Contraseña es requerida"
- [ ] **CUANDO** la contraseña tiene menos de 8 caracteres
- [ ] **ENTONCES** debo ver "Contraseña debe tener al menos 8 caracteres"
- [ ] **CUANDO** las contraseñas no coinciden
- [ ] **ENTONCES** debo ver "Las contraseñas no coinciden"
- [ ] **CUANDO** dejo el nombre completo vacío
- [ ] **ENTONCES** debo ver "Nombre completo es requerido"

### CA-003: Registro Exitoso
- [ ] **DADO** que completo todos los campos correctamente
- [ ] **CUANDO** presiono "Registrarse"
- [ ] **ENTONCES** el sistema debe:
  - [ ] Crear usuario en BD con estado "REGISTRADO"
  - [ ] Marcar email_verificado como false
  - [ ] Enviar email de confirmación
  - [ ] Mostrar mensaje "Registro exitoso. Revisa tu email para confirmar tu cuenta"
  - [ ] Redirigir a página de "Confirma tu email"

### CA-004: Email Duplicado
- [ ] **DADO** que ingreso un email ya registrado
- [ ] **CUANDO** presiono "Registrarse"
- [ ] **ENTONCES** debo ver "Este email ya está registrado"
- [ ] **Y** debo permanecer en el formulario de registro

### CA-005: Confirmación de Email
- [ ] **DADO** que me registré exitosamente
- [ ] **CUANDO** hago clic en el enlace del email de confirmación
- [ ] **ENTONCES** el sistema debe:
  - [ ] Marcar email_verificado como true
  - [ ] Mostrar mensaje "Email confirmado exitosamente"
  - [ ] Mostrar "Tu cuenta está esperando aprobación del administrador"
  - [ ] Ofrecer botón para ir al login

### CA-006: Enlace de Confirmación Inválido
- [ ] **DADO** que tengo un enlace de confirmación
- [ ] **CUANDO** el enlace es inválido o expirado
- [ ] **ENTONCES** debo ver "Enlace de confirmación inválido o expirado"
- [ ] **Y** debo ver opción "Reenviar email de confirmación"

### CA-007: Reenvío de Email de Confirmación
- [ ] **DADO** que mi enlace de confirmación expiró
- [ ] **CUANDO** presiono "Reenviar email de confirmación"
- [ ] **ENTONCES** el sistema debe:
  - [ ] Generar nuevo enlace de confirmación
  - [ ] Enviar nuevo email
  - [ ] Mostrar "Email de confirmación reenviado"

### CA-008: Intentar Login sin Aprobación
- [ ] **DADO** que confirmé mi email pero admin no me aprobó
- [ ] **CUANDO** intento hacer login
- [ ] **ENTONCES** debo ver "Tu cuenta está esperando aprobación del administrador"
- [ ] **Y** no debo poder acceder al sistema

## 📋 ESTADOS DE IMPLEMENTACIÓN

### Backend (Supabase)
- [x] **COMPLETADO** - Tabla `users` con campos:
  - [x] id (UUID, PRIMARY KEY)
  - [x] email (TEXT, UNIQUE, NOT NULL)
  - [x] password_hash (TEXT, NOT NULL)
  - [x] nombre_completo (TEXT, NOT NULL)
  - [x] rol (ENUM: 'ADMIN', 'GERENTE', 'VENDEDOR', NULL)
  - [x] estado (ENUM: 'REGISTRADO', 'APROBADO', 'RECHAZADO', 'SUSPENDIDO')
  - [x] email_verificado (BOOLEAN, DEFAULT false)
  - [x] token_confirmacion (TEXT, NULLABLE)
  - [x] token_expiracion (TIMESTAMP, NULLABLE)
  - [x] created_at (TIMESTAMP)
  - [x] updated_at (TIMESTAMP)

- [x] **COMPLETADO** - Edge Function `auth/register`:
  - [x] Validar formato de email
  - [x] Verificar email no duplicado
  - [x] Hash de contraseña seguro
  - [x] Generar token de confirmación
  - [x] Enviar email de confirmación
  - [x] Crear registro en BD

- [x] **COMPLETADO** - Edge Function `auth/confirm-email`:
  - [x] Validar token de confirmación
  - [x] Verificar expiración
  - [x] Actualizar email_verificado
  - [x] Limpiar token usado

- [x] **COMPLETADO** - Edge Function `auth/resend-confirmation`:
  - [x] Verificar usuario existe
  - [x] Generar nuevo token
  - [x] Enviar nuevo email

### Frontend (Flutter)
- [x] **COMPLETADO** - RegisterPage:
  - [x] Formulario con validaciones en tiempo real
  - [x] Manejo de estados (loading, success, error)
  - [x] Integración con AuthBloc

- [x] **COMPLETADO** - ConfirmEmailPage:
  - [x] Página de espera de confirmación
  - [x] Manejo de enlaces de confirmación
  - [x] Opción de reenvío

- [x] **COMPLETADO** - AuthBloc:
  - [x] Estados para registro
  - [x] Eventos para cada acción
  - [x] Integración con API de Supabase

### UX/UI
- [x] **COMPLETADO** - RegisterForm component:
  - [x] Diseño responsive
  - [x] Validaciones visuales
  - [x] Estados de loading/error
  - [x] Mensajes de feedback claros

- [x] **COMPLETADO** - EmailConfirmation components:
  - [x] Página de confirmación exitosa
  - [x] Página de enlace inválido
  - [x] Opción de reenvío

### QA
- [x] **COMPLETADO** - Tests todos los criterios de aceptación:
  - [x] Casos felices de registro
  - [x] Validaciones de campos
  - [x] Flujo de confirmación de email
  - [x] Casos de error y edge cases

## ✅ DEFINICIÓN DE TERMINADO (DoD)
- [x] Todos los criterios de aceptación cumplidos
- [x] Backend implementado con Supabase según especificación
- [x] Frontend consume APIs correctamente
- [x] UX/UI sigue Design System
- [x] QA valida todos los flujos
- [x] Script de admin inicial creado
- [x] Documentación actualizada

## 🔗 DEPENDENCIAS
- **Ninguna** - Esta es la primera HU del sistema

## 📧 CONFIGURACIÓN DE EMAIL
- **Proveedor**: Supabase Auth (configurar SMTP)
- **Template**: Email de confirmación con enlace seguro
- **Expiración**: Enlaces válidos por 24 horas
- **Reenvío**: Máximo 3 reenvíos por hora por usuario