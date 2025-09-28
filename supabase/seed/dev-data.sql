-- Datos de desarrollo para testing - Sistema de Medias
-- Este script crea usuarios de prueba para facilitar el desarrollo y testing

-- ===============================================
-- DATOS DE DESARROLLO - NO USAR EN PRODUCCIÓN
-- ===============================================

-- Solo ejecutar en ambiente de desarrollo
DO $$
BEGIN
    IF CURRENT_DATABASE() = 'production' OR CURRENT_DATABASE() LIKE '%prod%' THEN
        RAISE EXCEPTION 'Este script NO debe ejecutarse en producción';
    END IF;
END $$;

BEGIN;

-- Limpiar datos existentes (solo en dev)
DELETE FROM users WHERE email LIKE '%test%' OR email LIKE '%dev%';

-- Usuario ADMIN de desarrollo
INSERT INTO users (
    email,
    password_hash,
    nombre_completo,
    rol,
    estado,
    email_verificado,
    created_at,
    updated_at
) VALUES (
    'admin@test.com',
    'f25a95c9e3fb55e4b7dd8b1b6a5a3b9e2c4a8b3d1e9f7c2a5b8e1d4c7a9b6e3f2', -- AdminPass123!
    'Admin de Desarrollo',
    'ADMIN',
    'APROBADO',
    true,
    NOW(),
    NOW()
);

-- Usuario GERENTE de desarrollo
INSERT INTO users (
    email,
    password_hash,
    nombre_completo,
    rol,
    estado,
    email_verificado,
    created_at,
    updated_at
) VALUES (
    'gerente@test.com',
    '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', -- password123
    'Gerente de Desarrollo',
    'GERENTE',
    'APROBADO',
    true,
    NOW(),
    NOW()
);

-- Usuario VENDEDOR de desarrollo
INSERT INTO users (
    email,
    password_hash,
    nombre_completo,
    rol,
    estado,
    email_verificado,
    created_at,
    updated_at
) VALUES (
    'vendedor@test.com',
    '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', -- password123
    'Vendedor de Desarrollo',
    'VENDEDOR',
    'APROBADO',
    true,
    NOW(),
    NOW()
);

-- Usuario REGISTRADO (pendiente de aprobación)
INSERT INTO users (
    email,
    password_hash,
    nombre_completo,
    rol,
    estado,
    email_verificado,
    created_at,
    updated_at
) VALUES (
    'pendiente@test.com',
    '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', -- password123
    'Usuario Pendiente',
    NULL,
    'REGISTRADO',
    true,
    NOW(),
    NOW()
);

-- Usuario SIN VERIFICAR EMAIL
INSERT INTO users (
    email,
    password_hash,
    nombre_completo,
    rol,
    estado,
    email_verificado,
    token_confirmacion,
    token_expiracion,
    created_at,
    updated_at
) VALUES (
    'sinverificar@test.com',
    '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', -- password123
    'Usuario Sin Verificar',
    NULL,
    'REGISTRADO',
    false,
    'test-token-123456789',
    NOW() + INTERVAL '24 hours',
    NOW(),
    NOW()
);

-- Usuario RECHAZADO
INSERT INTO users (
    email,
    password_hash,
    nombre_completo,
    rol,
    estado,
    email_verificado,
    created_at,
    updated_at
) VALUES (
    'rechazado@test.com',
    '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', -- password123
    'Usuario Rechazado',
    NULL,
    'RECHAZADO',
    true,
    NOW(),
    NOW()
);

-- Usuario SUSPENDIDO
INSERT INTO users (
    email,
    password_hash,
    nombre_completo,
    rol,
    estado,
    email_verificado,
    created_at,
    updated_at
) VALUES (
    'suspendido@test.com',
    '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', -- password123
    'Usuario Suspendido',
    'VENDEDOR',
    'SUSPENDIDO',
    true,
    NOW(),
    NOW()
);

COMMIT;

-- ===============================================
-- RESUMEN DE USUARIOS DE DESARROLLO
-- ===============================================

/*
USUARIOS CREADOS PARA DESARROLLO:

1. ADMIN DE DESARROLLO:
   - Email: admin@test.com
   - Contraseña: AdminPass123!
   - Estado: APROBADO
   - Rol: ADMIN

2. GERENTE DE DESARROLLO:
   - Email: gerente@test.com
   - Contraseña: password123
   - Estado: APROBADO
   - Rol: GERENTE

3. VENDEDOR DE DESARROLLO:
   - Email: vendedor@test.com
   - Contraseña: password123
   - Estado: APROBADO
   - Rol: VENDEDOR

4. USUARIO PENDIENTE:
   - Email: pendiente@test.com
   - Contraseña: password123
   - Estado: REGISTRADO (sin rol asignado)
   - Email verificado: SÍ

5. USUARIO SIN VERIFICAR:
   - Email: sinverificar@test.com
   - Contraseña: password123
   - Estado: REGISTRADO
   - Email verificado: NO
   - Token: test-token-123456789

6. USUARIO RECHAZADO:
   - Email: rechazado@test.com
   - Contraseña: password123
   - Estado: RECHAZADO

7. USUARIO SUSPENDIDO:
   - Email: suspendido@test.com
   - Contraseña: password123
   - Estado: SUSPENDIDO
   - Rol: VENDEDOR

CASOS DE PRUEBA CUBIERTOS:
- Login exitoso con diferentes roles
- Usuario pendiente de aprobación
- Confirmación de email
- Reenvío de confirmación
- Estados de rechazo y suspensión
- Validaciones de acceso por estado
*/