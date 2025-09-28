-- Policies para tabla users - Sistema de Medias
-- Este archivo documenta todas las policies RLS para la gestión de usuarios

-- ===============================================
-- POLICIES PARA SELECT (Lectura de datos)
-- ===============================================

-- users_select_own: Usuarios autenticados pueden ver sus propios datos
CREATE POLICY "users_select_own" ON users
    FOR SELECT TO authenticated
    USING (id = auth.uid());

-- admin_select_all_users: Admin puede ver todos los usuarios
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

-- allow_registration_checks: Permitir verificación de email durante registro
CREATE POLICY "allow_registration_checks" ON users
    FOR SELECT TO anon
    USING (email IS NOT NULL);

-- ===============================================
-- POLICIES PARA INSERT (Creación de registros)
-- ===============================================

-- allow_public_registration: Permitir registro público
CREATE POLICY "allow_public_registration" ON users
    FOR INSERT TO anon
    WITH CHECK (
        estado = 'REGISTRADO'
        AND email_verificado = false
        AND rol IS NULL
    );

-- ===============================================
-- POLICIES PARA UPDATE (Actualización de datos)
-- ===============================================

-- users_update_own_basic: Usuarios pueden actualizar sus datos básicos
CREATE POLICY "users_update_own_basic" ON users
    FOR UPDATE TO authenticated
    USING (id = auth.uid())
    WITH CHECK (
        id = auth.uid()
        AND rol = OLD.rol
        AND estado = OLD.estado
        AND email_verificado = OLD.email_verificado
    );

-- admin_update_all_users: Admin puede actualizar cualquier usuario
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

-- allow_email_confirmation: Permitir confirmación de email con token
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

-- ===============================================
-- POLICIES PARA DELETE (Eliminación - Solo Admin)
-- ===============================================

-- admin_delete_users: Solo admin puede eliminar usuarios (soft delete recomendado)
CREATE POLICY "admin_delete_users" ON users
    FOR DELETE TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM users admin_user
            WHERE admin_user.id = auth.uid()
            AND admin_user.rol = 'ADMIN'
            AND admin_user.estado = 'APROBADO'
        )
    );