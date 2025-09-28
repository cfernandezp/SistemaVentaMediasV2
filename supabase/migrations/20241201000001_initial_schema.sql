-- Migration: 20241201000001_initial_schema.sql
-- Razón: Crear tabla users según especificación HU-001 para sistema de registro y autenticación
-- Impacto: Tabla principal para gestión de usuarios, base de todo el sistema de auth

BEGIN;

-- Crear ENUM para roles de usuario
CREATE TYPE user_role AS ENUM ('ADMIN', 'GERENTE', 'VENDEDOR');

-- Crear ENUM para estados de usuario
CREATE TYPE user_estado AS ENUM ('REGISTRADO', 'APROBADO', 'RECHAZADO', 'SUSPENDIDO');

-- Crear tabla users con campos exactos según HU-001
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    nombre_completo TEXT NOT NULL,
    rol user_role NULL, -- NULL hasta que admin asigne rol
    estado user_estado NOT NULL DEFAULT 'REGISTRADO',
    email_verificado BOOLEAN NOT NULL DEFAULT false,
    token_confirmacion TEXT NULL,
    token_expiracion TIMESTAMP WITH TIME ZONE NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- Crear índices para performance según especificación
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_estado ON users(estado);
CREATE INDEX idx_users_email_verificado ON users(email_verificado);
CREATE INDEX idx_users_token_confirmacion ON users(token_confirmacion) WHERE token_confirmacion IS NOT NULL;

-- Agregar constraints de validación
ALTER TABLE users ADD CONSTRAINT check_email_format
    CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');

ALTER TABLE users ADD CONSTRAINT check_nombre_completo_length
    CHECK (length(trim(nombre_completo)) >= 2);

-- Trigger para actualizar updated_at automáticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Habilitar RLS en la tabla users
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

COMMIT;