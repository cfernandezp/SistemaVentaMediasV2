# SISTEMA_DOCUMENTACION.md - Sistema de Medias

> **FUENTE ÚNICA DE VERDAD** - Toda implementación debe seguir exactamente esta documentación

## 📋 INFORMACIÓN DEL PROYECTO

- **Nombre**: Sistema de Venta de Medias
- **Arquitectura**: Supabase Backend + Flutter Frontend
- **Estado**: HU-001 Implementada ✅ | HU-002 Implementada ✅
- **Versión de Documentación**: 1.1.0
- **Última Actualización**: 2024-12-01

## 🗄️ SCHEMA DE BASE DE DATOS

### Tabla: users

**Propósito**: Gestión de usuarios del sistema con autenticación y autorización por roles

```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    nombre_completo TEXT NOT NULL,
    rol user_role NULL, -- ENUM: 'ADMIN', 'GERENTE', 'VENDEDOR'
    estado user_estado NOT NULL DEFAULT 'REGISTRADO', -- ENUM: 'REGISTRADO', 'APROBADO', 'RECHAZADO', 'SUSPENDIDO'
    email_verificado BOOLEAN NOT NULL DEFAULT false,
    token_confirmacion TEXT NULL,
    token_expiracion TIMESTAMP WITH TIME ZONE NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- Índices
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_estado ON users(estado);
CREATE INDEX idx_users_email_verificado ON users(email_verificado);
CREATE INDEX idx_users_token_confirmacion ON users(token_confirmacion) WHERE token_confirmacion IS NOT NULL;

-- Constraints
ALTER TABLE users ADD CONSTRAINT check_email_format
    CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');

ALTER TABLE users ADD CONSTRAINT check_nombre_completo_length
    CHECK (length(trim(nombre_completo)) >= 2);
```

### ENUMs del Sistema

```sql
-- Roles de usuario
CREATE TYPE user_role AS ENUM ('ADMIN', 'GERENTE', 'VENDEDOR');

-- Estados de usuario
CREATE TYPE user_estado AS ENUM ('REGISTRADO', 'APROBADO', 'RECHAZADO', 'SUSPENDIDO');
```

## 🔐 ROW LEVEL SECURITY (RLS)

### Políticas Implementadas

```sql
-- Usuarios ven sus propios datos
CREATE POLICY "users_select_own" ON users
    FOR SELECT TO authenticated
    USING (id = auth.uid());

-- Usuarios actualizan sus datos básicos (no rol, no estado)
CREATE POLICY "users_update_own_basic" ON users
    FOR UPDATE TO authenticated
    USING (id = auth.uid())
    WITH CHECK (
        id = auth.uid()
        AND rol = OLD.rol
        AND estado = OLD.estado
        AND email_verificado = OLD.email_verificado
    );

-- ADMIN ve todos los usuarios
CREATE POLICY "admin_select_all_users" ON users
    FOR SELECT TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM users admin_user
            WHERE admin_user.id = auth.uid()
            AND admin_user.rol = 'ADMIN'
            AND admin_user.estado = 'APROBADO'
        )
    );

-- ADMIN actualiza cualquier usuario
CREATE POLICY "admin_update_all_users" ON users
    FOR UPDATE TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM users admin_user
            WHERE admin_user.id = auth.uid()
            AND admin_user.rol = 'ADMIN'
            AND admin_user.estado = 'APROBADO'
        )
    );

-- Permitir registro público
CREATE POLICY "allow_public_registration" ON users
    FOR INSERT TO anon
    WITH CHECK (
        estado = 'REGISTRADO'
        AND email_verificado = false
        AND rol IS NULL
    );

-- Verificación de email para usuarios anónimos
CREATE POLICY "allow_registration_checks" ON users
    FOR SELECT TO anon
    USING (email IS NOT NULL);

-- Confirmación de email
CREATE POLICY "allow_email_confirmation" ON users
    FOR UPDATE TO anon
    USING (
        token_confirmacion IS NOT NULL
        AND token_expiracion > NOW()
        AND email_verificado = false
    )
    WITH CHECK (
        email = OLD.email
        AND password_hash = OLD.password_hash
        AND nombre_completo = OLD.nombre_completo
        AND rol = OLD.rol
        AND estado = OLD.estado
    );
```

## 📡 APIs REST - EDGE FUNCTIONS

### POST /auth/login (HU-002)

**Descripción**: Autenticación de usuarios con validación de estado y redirección por rol

**Request**:
```json
{
  "email": "usuario@ejemplo.com",
  "password": "contraseña123",
  "recordarme": true
}
```

**Response Exitoso (200)**:
```json
{
  "data": {
    "user": {
      "id": "uuid",
      "email": "usuario@ejemplo.com",
      "nombre_completo": "Juan Pérez",
      "rol": "VENDEDOR"
    },
    "token": "jwt_token_here",
    "expires_at": "2024-12-08T10:30:00Z",
    "redirect_to": "/vendedor"
  },
  "error": null,
  "message": "Bienvenido Juan Pérez"
}
```

**Response Error - Credenciales Incorrectas (401)**:
```json
{
  "data": null,
  "error": "Email o contraseña incorrectos",
  "code": "INVALID_CREDENTIALS"
}
```

**Response Error - Email No Verificado (403)**:
```json
{
  "data": null,
  "error": "Debes confirmar tu email antes de iniciar sesión",
  "code": "EMAIL_NOT_VERIFIED",
  "actions": ["resend_confirmation"]
}
```

**Response Error - Usuario No Aprobado (403)**:
```json
{
  "data": null,
  "error": "Tu cuenta está esperando aprobación del administrador",
  "code": "USER_PENDING_APPROVAL"
}
```

**Response Error - Usuario Rechazado (403)**:
```json
{
  "data": null,
  "error": "Tu cuenta ha sido rechazada. Contacta al administrador",
  "code": "USER_REJECTED"
}
```

**Response Error - Usuario Suspendido (403)**:
```json
{
  "data": null,
  "error": "Tu cuenta está suspendida temporalmente",
  "code": "USER_SUSPENDED"
}
```

**Validaciones**:
- Email: formato válido, usuario existe
- Contraseña: hash bcrypt verificación
- Estado: debe ser 'APROBADO'
- Email verificado: debe ser true
- Rate limiting: máximo 5 intentos en 15 minutos

### POST /auth/verify-token (HU-002)

**Descripción**: Verificación de JWT token y obtención de datos de usuario

**Request**:
```json
{
  "token": "jwt_token_here"
}
```

**Response Exitoso (200)**:
```json
{
  "data": {
    "user": {
      "id": "uuid",
      "email": "usuario@ejemplo.com",
      "nombre_completo": "Juan Pérez",
      "rol": "VENDEDOR"
    },
    "valid": true,
    "expires_at": "2024-12-08T10:30:00Z"
  },
  "error": null,
  "message": "Token válido"
}
```

**Response Error - Token Expirado (401)**:
```json
{
  "data": null,
  "error": "Tu sesión ha expirado. Inicia sesión nuevamente",
  "code": "TOKEN_EXPIRED"
}
```

### POST /auth/logout (HU-002)

**Descripción**: Cierre de sesión seguro con invalidación de token

**Request**:
```json
{
  "token": "jwt_token_here"
}
```

**Response Exitoso (200)**:
```json
{
  "data": {
    "message": "Sesión cerrada exitosamente"
  },
  "error": null,
  "message": "Sesión cerrada exitosamente"
}
```

### POST /auth/register

**Descripción**: Registro de nuevos usuarios con validación de email y envío de confirmación

**Request**:
```json
{
  "email": "usuario@ejemplo.com",
  "password": "contraseña123",
  "confirmPassword": "contraseña123",
  "nombre_completo": "Juan Pérez"
}
```

**Response Exitoso (201)**:
```json
{
  "data": {
    "user_id": "uuid",
    "email": "usuario@ejemplo.com",
    "message": "Registro exitoso. Revisa tu email para confirmar tu cuenta"
  },
  "error": null,
  "message": "Registro exitoso. Revisa tu email para confirmar tu cuenta"
}
```

**Response Error (400)**:
```json
{
  "data": null,
  "error": "Este email ya está registrado",
  "field": "email"
}
```

**Validaciones**:
- Email: formato válido, no duplicado
- Contraseña: mínimo 8 caracteres
- Confirmación: debe coincidir con contraseña
- Nombre: mínimo 2 caracteres

### POST /auth/confirm-email

**Descripción**: Confirma email de usuario usando token de confirmación

**Request**:
```json
{
  "token": "token_de_confirmacion_seguro"
}
```

**Response Exitoso (200)**:
```json
{
  "data": {
    "user_id": "uuid",
    "email": "usuario@ejemplo.com",
    "message": "Email confirmado exitosamente"
  },
  "error": null,
  "message": "Email confirmado exitosamente"
}
```

**Response Error (400)**:
```json
{
  "data": null,
  "error": "Enlace de confirmación inválido o expirado"
}
```

**Validaciones**:
- Token debe existir y no estar expirado
- Usuario no debe tener email ya verificado
- Token se invalida después del uso

### POST /auth/resend-confirmation

**Descripción**: Reenvía email de confirmación con nuevo token

**Request**:
```json
{
  "email": "usuario@ejemplo.com"
}
```

**Response Exitoso (200)**:
```json
{
  "data": {
    "user_id": "uuid",
    "email": "usuario@ejemplo.com",
    "message": "Email de confirmación reenviado"
  },
  "error": null,
  "message": "Email de confirmación reenviado"
}
```

**Response Error (400)**:
```json
{
  "data": null,
  "error": "Este email ya ha sido verificado"
}
```

**Validaciones**:
- Email debe existir en el sistema
- Email no debe estar ya verificado
- Usuario debe estar en estado 'REGISTRADO'

## 👤 MODELOS DART (FLUTTER)

### User Model

```dart
class User {
  final String id;
  final String email;
  final String nombreCompleto;
  final UserRole? rol;
  final UserEstado estado;
  final bool emailVerificado;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.email,
    required this.nombreCompleto,
    this.rol,
    required this.estado,
    required this.emailVerificado,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      nombreCompleto: json['nombre_completo'],
      rol: json['rol'] != null ? UserRole.values.byName(json['rol']) : null,
      estado: UserEstado.values.byName(json['estado']),
      emailVerificado: json['email_verificado'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'nombre_completo': nombreCompleto,
    'rol': rol?.name,
    'estado': estado.name,
    'email_verificado': emailVerificado,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  String get dashboardRoute {
    switch (rol) {
      case UserRole.ADMIN:
        return '/admin';
      case UserRole.GERENTE:
        return '/gerente';
      case UserRole.VENDEDOR:
        return '/vendedor';
      default:
        return '/';
    }
  }

  bool get canLogin => estado == UserEstado.APROBADO && emailVerificado;
}

enum UserRole { ADMIN, GERENTE, VENDEDOR }

enum UserEstado { REGISTRADO, APROBADO, RECHAZADO, SUSPENDIDO }
```

### API Request Models

```dart
class RegisterRequest {
  final String email;
  final String password;
  final String confirmPassword;
  final String nombreCompleto;

  RegisterRequest({
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.nombreCompleto,
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'confirmPassword': confirmPassword,
    'nombre_completo': nombreCompleto,
  };
}

class ConfirmEmailRequest {
  final String token;

  ConfirmEmailRequest({required this.token});

  Map<String, dynamic> toJson() => {'token': token};
}

class ResendConfirmationRequest {
  final String email;

  ResendConfirmationRequest({required this.email});

  Map<String, dynamic> toJson() => {'email': email};
}

// HU-002 Login Models
class LoginRequest {
  final String email;
  final String password;
  final bool recordarme;

  LoginRequest({
    required this.email,
    required this.password,
    this.recordarme = false,
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'recordarme': recordarme,
  };
}

class LoginResponse {
  final User user;
  final String token;
  final DateTime expiresAt;
  final String redirectTo;

  LoginResponse({
    required this.user,
    required this.token,
    required this.expiresAt,
    required this.redirectTo,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      user: User.fromJson(json['user']),
      token: json['token'],
      expiresAt: DateTime.parse(json['expires_at']),
      redirectTo: json['redirect_to'],
    );
  }
}

class VerifyTokenRequest {
  final String token;

  VerifyTokenRequest({required this.token});

  Map<String, dynamic> toJson() => {'token': token};
}

class AuthState {
  final User? user;
  final String? token;
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;

  AuthState({
    this.user,
    this.token,
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    User? user,
    String? token,
    bool? isAuthenticated,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      token: token ?? this.token,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}
```

## 🔧 REGLAS DE NEGOCIO

### Estados de Usuario y Transiciones

```mermaid
stateDiagram-v2
    [*] --> REGISTRADO: Usuario se registra
    REGISTRADO --> REGISTRADO: Confirma email
    REGISTRADO --> APROBADO: Admin aprueba
    REGISTRADO --> RECHAZADO: Admin rechaza
    APROBADO --> SUSPENDIDO: Admin suspende
    SUSPENDIDO --> APROBADO: Admin reactiva
    RECHAZADO --> APROBADO: Admin reconsiera
```

### Reglas de Autenticación

1. **Registro**:
   - Email único en el sistema
   - Contraseña mínimo 8 caracteres
   - Estado inicial: REGISTRADO
   - Email verificado: false
   - Rol: null (hasta aprobación admin)

2. **Confirmación de Email**:
   - Token válido por 24 horas
   - Solo usuarios con email_verificado = false
   - Token se invalida tras uso exitoso

3. **Aprobación Admin**:
   - Solo usuarios con email_verificado = true
   - Admin asigna rol y cambia estado a APROBADO
   - Usuario puede hacer login solo después de aprobación

4. **Login** (HU-002):
   - Solo usuarios estado = APROBADO
   - Solo usuarios email_verificado = true
   - Acceso según rol asignado
   - JWT token con expiración diferencial
   - Rate limiting por IP y email
   - Redirección automática según rol

5. **Autenticación JWT**:
   - Token de corta duración: 8 horas (sin "Recordarme")
   - Token de larga duración: 30 días (con "Recordarme")
   - Incluye datos de usuario y rol en payload
   - Verificación automática en cada request protegido
   - Invalidación en logout manual

6. **Rate Limiting**:
   - Máximo 5 intentos fallidos por email en 15 minutos
   - Máximo 10 requests por IP por minuto
   - Bloqueo temporal progresivo por abusos

### Validaciones de Campo

```typescript
VALIDATION_RULES = {
  PASSWORD_MIN_LENGTH: 8,
  EMAIL_REGEX: /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/,
  NOMBRE_MIN_LENGTH: 2,
  TOKEN_EXPIRATION_HOURS: 24,
  MAX_RESEND_ATTEMPTS: 3,
  RESEND_COOLDOWN_MINUTES: 5,

  // HU-002 Login Rules
  JWT_SHORT_DURATION_HOURS: 8,
  JWT_LONG_DURATION_DAYS: 30,
  MAX_LOGIN_ATTEMPTS: 5,
  LOGIN_RATE_LIMIT_MINUTES: 15,
  MAX_REQUESTS_PER_IP_MINUTE: 10
}
```

## 📧 CONFIGURACIÓN DE EMAIL

### Variables de Entorno Requeridas

```env
SUPABASE_URL=https://tu-proyecto.supabase.co
SUPABASE_SERVICE_ROLE_KEY=tu_service_key
FRONTEND_URL=https://tu-frontend.com

# Configuración SMTP (para producción)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=tu-email@gmail.com
SMTP_PASSWORD=tu-app-password
```

### Templates de Email

- **Asunto**: "Confirma tu cuenta - Sistema de Medias"
- **Enlace de confirmación**: `${FRONTEND_URL}/confirm-email?token=${token}`
- **Expiración**: 24 horas
- **Formato**: HTML + texto plano

## 🛡️ SEGURIDAD

### Hash de Contraseñas

- **Algoritmo**: SHA-256 (Web Crypto API)
- **Almacenamiento**: Solo hash, nunca contraseña en texto plano
- **Verificación**: Hash de entrada vs hash almacenado

### Tokens de Confirmación

- **Generación**: 48 caracteres hexadecimales seguros
- **Entropía**: 24 bytes de crypto.getRandomValues()
- **Almacenamiento**: Texto plano en BD (se invalida tras uso)
- **Expiración**: 24 horas desde generación

## 👨‍💼 ADMINISTRADOR INICIAL

### Credenciales por Defecto

```sql
-- Email: admin@admin.com
-- Contraseña: AdminPass123!
-- Estado: APROBADO
-- Rol: ADMIN
-- Email verificado: true
```

**⚠️ IMPORTANTE**: Cambiar contraseña en primer login

## 📋 ESTADO DE IMPLEMENTACIÓN HU-001

### ✅ COMPLETADO

- [x] **CA-001**: Formulario de registro (backend listo)
- [x] **CA-002**: Validaciones de campos
- [x] **CA-003**: Registro exitoso con confirmación email
- [x] **CA-004**: Manejo de email duplicado
- [x] **CA-005**: Confirmación de email funcional
- [x] **CA-006**: Manejo de enlace inválido/expirado
- [x] **CA-007**: Reenvío de confirmación implementado
- [x] **CA-008**: Validación estado antes de login (listo para HU-002)

### Backend Implementado:
- [x] Tabla `users` con esquema exacto
- [x] ENUMs para roles y estados
- [x] Índices y constraints de validación
- [x] Trigger de updated_at automático
- [x] RLS policies completas
- [x] Edge Function `auth/register`
- [x] Edge Function `auth/confirm-email`
- [x] Edge Function `auth/resend-confirmation`
- [x] Utilidades compartidas (hash, tokens, email)
- [x] Validadores de entrada
- [x] Manejo centralizado de errores
- [x] Script de admin inicial

### Pendiente (otras HU):
- [ ] Frontend Flutter (HU-001 frontend)
- [ ] **HU-002: Login por roles** - EN COORDINACIÓN 🟡
  - [ ] Edge Functions: auth/login, auth/verify-token, auth/logout
  - [ ] RLS policies para autenticación
  - [ ] Flutter: LoginPage, AuthBloc, protected routes
  - [ ] Dashboard layouts por rol
  - [ ] Tests automatizados CA-001 a CA-012
- [ ] HU-003: Logout seguro
- [ ] HU-004: Recuperación de contraseña
- [ ] Panel admin para aprobar usuarios

## 🔄 PRÓXIMOS PASOS

1. **HU-002 Login**: Implementar autenticación con JWT
2. **Admin Panel**: Interface para aprobar/rechazar usuarios
3. **Gestión de Tiendas**: Tabla tiendas y asignación de usuarios
4. **Productos e Inventario**: Siguiente épica del sistema

## 📝 NOTAS DE ARQUITECTURA

- **Convención Naming**: snake_case en BD, camelCase en Frontend
- **Respuestas API**: Formato estándar con `{data, error, message}`
- **Manejo de Errores**: Centralizado con tipos específicos
- **CORS**: Configurado para desarrollo y producción
- **Migrations**: Incrementales, reversibles, documentadas

---

**Última Verificación**: 2024-12-01
**Validado contra**: HU-001 criterios CA-001 a CA-008 ✅
**Estado**: BACKEND COMPLETO - LISTO PARA FRONTEND