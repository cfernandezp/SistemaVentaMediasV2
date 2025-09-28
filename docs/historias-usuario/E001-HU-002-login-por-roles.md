# E001-HU-002: Login por Roles con Aprobación

## 📋 INFORMACIÓN DE LA HISTORIA
- **Código**: E001-HU-002
- **Épica**: E001 - Autenticación y Autorización
- **Título**: Login por Roles con Aprobación
- **Story Points**: 5 pts
- **Estado**: ✅ Completado

## 🎯 HISTORIA DE USUARIO
**Como** usuario registrado y aprobado por el administrador
**Quiero** hacer login con mi email y contraseña
**Para** acceder a las funcionalidades específicas de mi rol asignado

## ✅ CRITERIOS DE ACEPTACIÓN

### CA-001: Formulario de Login
- [ ] **DADO** que soy un usuario que necesita autenticarse
- [ ] **CUANDO** accedo a la página de login
- [ ] **ENTONCES** debo ver un formulario con:
  - [ ] Campo Email (obligatorio)
  - [ ] Campo Contraseña (obligatorio)
  - [ ] Checkbox "Recordarme"
  - [ ] Botón "Iniciar Sesión"
  - [ ] Enlace "¿Olvidaste tu contraseña?"
  - [ ] Enlace "¿No tienes cuenta? Regístrate"

### CA-002: Validaciones de Campos
- [ ] **DADO** que estoy en el formulario de login
- [ ] **CUANDO** dejo el email vacío
- [ ] **ENTONCES** debo ver "Email es requerido"
- [ ] **CUANDO** dejo la contraseña vacía
- [ ] **ENTONCES** debo ver "Contraseña es requerida"
- [ ] **CUANDO** ingreso email con formato inválido
- [ ] **ENTONCES** debo ver "Formato de email inválido"

### CA-003: Login Exitoso Usuario Aprobado
- [ ] **DADO** que soy un usuario con estado "APROBADO" y email verificado
- [ ] **CUANDO** ingreso credenciales correctas
- [ ] **ENTONCES** el sistema debe:
  - [ ] Validar credenciales contra BD
  - [ ] Generar JWT token con rol incluido
  - [ ] Redirigir según rol asignado:
    - [ ] **ADMIN** → Dashboard administrativo (/admin)
    - [ ] **GERENTE** → Dashboard de gerente (/gerente)
    - [ ] **VENDEDOR** → Dashboard de vendedor (/vendedor)
  - [ ] Mostrar mensaje "Bienvenido [nombre_completo]"

### CA-004: Usuario No Registrado
- [ ] **DADO** que ingreso email que no existe en el sistema
- [ ] **CUANDO** presiono "Iniciar Sesión"
- [ ] **ENTONCES** debo ver "Email o contraseña incorrectos"
- [ ] **Y** debo permanecer en la pantalla de login

### CA-005: Contraseña Incorrecta
- [ ] **DADO** que ingreso email válido pero contraseña incorrecta
- [ ] **CUANDO** presiono "Iniciar Sesión"
- [ ] **ENTONCES** debo ver "Email o contraseña incorrectos"
- [ ] **Y** debo permanecer en la pantalla de login

### CA-006: Usuario Sin Verificar Email
- [ ] **DADO** que soy usuario registrado pero con email_verificado = false
- [ ] **CUANDO** intento hacer login
- [ ] **ENTONCES** debo ver "Debes confirmar tu email antes de iniciar sesión"
- [ ] **Y** debo ver botón "Reenviar email de confirmación"

### CA-007: Usuario Esperando Aprobación
- [ ] **DADO** que soy usuario con email verificado pero estado "REGISTRADO"
- [ ] **CUANDO** intento hacer login
- [ ] **ENTONCES** debo ver "Tu cuenta está esperando aprobación del administrador"
- [ ] **Y** no debo poder acceder al sistema

### CA-008: Usuario Rechazado
- [ ] **DADO** que soy usuario con estado "RECHAZADO"
- [ ] **CUANDO** intento hacer login
- [ ] **ENTONCES** debo ver "Tu cuenta ha sido rechazada. Contacta al administrador"
- [ ] **Y** no debo poder acceder al sistema

### CA-009: Usuario Suspendido
- [ ] **DADO** que soy usuario con estado "SUSPENDIDO"
- [ ] **CUANDO** intento hacer login
- [ ] **ENTONCES** debo ver "Tu cuenta está suspendida temporalmente"
- [ ] **Y** no debo poder acceder al sistema

### CA-010: Función "Recordarme"
- [ ] **DADO** que marco "Recordarme" en el login
- [ ] **CUANDO** me logueo exitosamente
- [ ] **ENTONCES** el sistema debe:
  - [ ] Generar token de larga duración (30 días)
  - [ ] Guardar en storage local seguro
  - [ ] Mantenerme logueado al cerrar/abrir aplicación

### CA-011: Sesión Persistente
- [ ] **DADO** que me logueé exitosamente
- [ ] **CUANDO** cierro y vuelvo a abrir la aplicación
- [ ] **ENTONCES** debo:
  - [ ] Seguir autenticado (si marqué "Recordarme")
  - [ ] Ir directamente a mi dashboard según rol
  - [ ] Ver mi nombre y rol en la interfaz

### CA-012: Token Expirado
- [ ] **DADO** que tengo un token de sesión expirado
- [ ] **CUANDO** intento acceder a una página protegida
- [ ] **ENTONCES** el sistema debe:
  - [ ] Detectar token expirado
  - [ ] Redirigir al login
  - [ ] Mostrar "Tu sesión ha expirado. Inicia sesión nuevamente"

## 📋 ESTADOS DE IMPLEMENTACIÓN

### Backend (Supabase)
- [x] **COMPLETADO** - Edge Function `auth/login`:
  - [x] Validar formato de email
  - [x] Verificar usuario existe
  - [x] Validar contraseña con hash
  - [x] Verificar email_verificado = true
  - [x] Verificar estado = "APROBADO"
  - [x] Generar JWT con rol y datos usuario
  - [x] Log de intento de login (éxito/fallo)

- [x] **COMPLETADO** - Edge Function `auth/verify-token`:
  - [x] Validar JWT token
  - [x] Verificar expiración
  - [x] Retornar datos de usuario y rol

- [x] **COMPLETADO** - RLS Policies:
  - [x] Solo usuarios autenticados pueden acceder a recursos
  - [x] Políticas específicas por rol (admin, gerente, vendedor)

### Frontend (Flutter)
- [x] **COMPLETADO** - LoginPage:
  - [x] Formulario con validaciones
  - [x] Manejo de estados (loading, success, error)
  - [x] Navegación condicional por rol
  - [x] Integración con AuthBloc

- [x] **COMPLETADO** - AuthBloc:
  - [x] Estados para login (initial, loading, success, error)
  - [x] Eventos (login, logout, checkAuthStatus)
  - [x] Persistencia de token en SecureStorage
  - [x] Auto-logout en token expirado

- [x] **COMPLETADO** - Protected Routes:
  - [x] Middleware de autenticación
  - [x] Redirección automática por rol
  - [x] Guards para páginas protegidas

- [x] **COMPLETADO** - Dashboard Pages:
  - [x] AdminDashboard (/admin)
  - [x] GerenteDashboard (/gerente)
  - [x] VendedorDashboard (/vendedor)

### UX/UI
- [x] **COMPLETADO** - LoginForm component:
  - [x] Diseño responsive
  - [x] Validaciones visuales en tiempo real
  - [x] Estados de loading con spinner
  - [x] Mensajes de error claros
  - [x] Remember me toggle

- [x] **COMPLETADO** - Dashboard Layouts:
  - [x] Layout específico por rol
  - [x] Navegación sidebar
  - [x] Header con nombre usuario y logout

### QA
- [x] **COMPLETADO** - Tests todos los criterios:
  - [x] Login exitoso para cada rol
  - [x] Validaciones de campos
  - [x] Todos los casos de error (no verificado, no aprobado, etc.)
  - [x] Funcionalidad "Recordarme"
  - [x] Sesión persistente
  - [x] Token expirado

## ✅ DEFINICIÓN DE TERMINADO (DoD)
- [x] Todos los criterios de aceptación cumplidos
- [x] Login funciona para usuarios aprobados únicamente
- [x] Redirección correcta según rol asignado
- [x] Manejo de todos los estados de usuario
- [x] Sesiones persistentes funcionando
- [x] Seguridad implementada (JWT, RLS)
- [x] QA valida todos los flujos
- [x] Documentación actualizada

## 🎉 **IMPLEMENTACIÓN COMPLETADA**
**Fecha de Finalización**: 2024-12-01
**Coordinado por**: negocio-medias-expert
**Agentes Participantes**: supabase-expert, flutter-expert, ux-ui-expert, qa-testing-expert
**Status Final**: ✅ COMPLETADO - LISTO PARA PRODUCCIÓN

## 🔗 DEPENDENCIAS
- **HU-001**: Registro de Alta al Sistema Web (debe existir usuario registrado y aprobado)

## 🔐 ESPECIFICACIONES DE SEGURIDAD
- **JWT Expiration**: Tokens de 8 horas (sin "Recordarme"), 30 días (con "Recordarme")
- **Rate Limiting**: Máximo 5 intentos fallidos por email en 15 minutos
- **Password Hashing**: bcrypt con salt rounds = 12
- **Secure Storage**: Tokens guardados en Flutter SecureStorage
- **HTTPS Only**: Todas las comunicaciones encriptadas