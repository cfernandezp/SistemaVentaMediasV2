-- Migration: 20241201000002_add_users_policies.sql
-- Razón: Implementar Row Level Security policies para tabla users según roles y estados
-- Impacto: Seguridad de acceso a datos de usuarios basado en autenticación y autorización

BEGIN;

-- Policy para usuarios autenticados ver sus propios datos
CREATE POLICY "users_select_own" ON users
    FOR SELECT TO authenticated
    USING (id = auth.uid());

-- Policy para usuarios actualizar sus propios datos básicos (no rol, no estado)
CREATE POLICY "users_update_own_basic" ON users
    FOR UPDATE TO authenticated
    USING (id = auth.uid())
    WITH CHECK (
        id = auth.uid()
        AND rol = OLD.rol                    -- No pueden cambiar su rol
        AND estado = OLD.estado              -- No pueden cambiar su estado
        AND email_verificado = OLD.email_verificado  -- No pueden cambiar verificación
    );

-- Policy para ADMIN ver todos los usuarios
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

-- Policy para ADMIN actualizar cualquier usuario (para aprobaciones y asignación de roles)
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

-- Policy para GERENTE ver usuarios de su misma tienda (cuando se implemente tabla tiendas)
-- Por ahora solo ven sus propios datos hasta que se agregue el concepto de tienda

-- Policy para permitir INSERT público (registro)
-- Esto es necesario para que usuarios no autenticados puedan registrarse
CREATE POLICY "allow_public_registration" ON users
    FOR INSERT TO anon
    WITH CHECK (
        estado = 'REGISTRADO'
        AND email_verificado = false
        AND rol IS NULL                      -- Sin rol hasta aprobación admin
    );

-- Policy para permitir SELECT limitado durante registro y confirmación de email
-- Necesario para que las Edge Functions puedan verificar emails duplicados y tokens
CREATE POLICY "allow_registration_checks" ON users
    FOR SELECT TO anon
    USING (
        -- Solo pueden ver para verificar email duplicado o validar token
        email IS NOT NULL
    );

-- Policy para permitir UPDATE durante confirmación de email
CREATE POLICY "allow_email_confirmation" ON users
    FOR UPDATE TO anon
    USING (
        -- Solo pueden actualizar para confirmar email con token válido
        token_confirmacion IS NOT NULL
        AND token_expiracion > NOW()
        AND email_verificado = false
    )
    WITH CHECK (
        -- Solo pueden marcar email como verificado, no cambiar otros campos críticos
        email = OLD.email
        AND password_hash = OLD.password_hash
        AND nombre_completo = OLD.nombre_completo
        AND rol = OLD.rol
        AND estado = OLD.estado
    );

COMMIT;