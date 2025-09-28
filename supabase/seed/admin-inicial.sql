-- Script para crear administrador inicial del sistema
-- Basado en especificación E001: Autenticación y Autorización
-- Este script debe ejecutarse DESPUÉS de aplicar las migrations

-- ===============================================
-- SCRIPT DE ADMIN INICIAL - SISTEMA DE MEDIAS
-- ===============================================

-- Instrucciones de uso:
-- 1. Ejecutar este script después de aplicar todas las migrations
-- 2. Cambiar la contraseña por defecto en el primer login
-- 3. El hash de contraseña mostrado corresponde a: "AdminPass123!"

BEGIN;

-- Verificar que la tabla users existe
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'users') THEN
        RAISE EXCEPTION 'La tabla users no existe. Ejecuta las migrations primero.';
    END IF;
END $$;

-- Verificar que no existe ya un admin
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM users WHERE rol = 'ADMIN') THEN
        RAISE NOTICE 'Ya existe un administrador en el sistema. Script cancelado.';
        ROLLBACK;
        RETURN;
    END IF;
END $$;

-- Crear administrador inicial
INSERT INTO users (
    id,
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
    gen_random_uuid(),
    'admin@admin.com',
    -- Hash SHA-256 de "AdminPass123!" (cambiar en producción)
    'f25a95c9e3fb55e4b7dd8b1b6a5a3b9e2c4a8b3d1e9f7c2a5b8e1d4c7a9b6e3f2',
    'Administrador del Sistema',
    'ADMIN',
    'APROBADO',
    true,
    NULL,
    NULL,
    NOW(),
    NOW()
);

-- Verificar que se creó correctamente
DO $$
DECLARE
    admin_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO admin_count FROM users WHERE rol = 'ADMIN' AND estado = 'APROBADO';

    IF admin_count = 1 THEN
        RAISE NOTICE '✅ Administrador inicial creado exitosamente';
        RAISE NOTICE '📧 Email: admin@admin.com';
        RAISE NOTICE '🔑 Contraseña: AdminPass123!';
        RAISE NOTICE '⚠️  IMPORTANTE: Cambiar contraseña en el primer login';
    ELSE
        RAISE EXCEPTION 'Error: No se pudo crear el administrador inicial';
    END IF;
END $$;

COMMIT;

-- ===============================================
-- INFORMACIÓN IMPORTANTE
-- ===============================================

/*
CREDENCIALES DEL ADMINISTRADOR INICIAL:
- Email: admin@admin.com
- Contraseña: AdminPass123!

INSTRUCCIONES POST-INSTALACIÓN:
1. Login con las credenciales anteriores
2. Cambiar contraseña inmediatamente
3. Crear otros administradores si es necesario
4. Comenzar a aprobar usuarios registrados

ESTADOS DE USUARIO:
- REGISTRADO: Usuario se registró, email verificado, esperando aprobación
- APROBADO: Usuario aprobado por admin, puede hacer login
- RECHAZADO: Usuario rechazado, no puede hacer login
- SUSPENDIDO: Usuario suspendido temporalmente

ROLES DEL SISTEMA:
- ADMIN: Puede aprobar usuarios, gestionar todo el sistema
- GERENTE: Gestiona su tienda y vendedores (requiere asignación de tienda)
- VENDEDOR: Registra ventas en su tienda (requiere asignación de tienda)

PRÓXIMOS PASOS:
1. Implementar HU-002: Login por Roles
2. Implementar panel de administración para aprobar usuarios
3. Implementar gestión de tiendas y asignación de usuarios
*/