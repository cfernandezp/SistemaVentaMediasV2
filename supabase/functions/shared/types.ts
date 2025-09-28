// Tipos compartidos para Edge Functions - Sistema de Medias
// Este archivo define los tipos TypeScript usados en todas las Edge Functions

// ===============================================
// ENUMS DEL SISTEMA
// ===============================================

export enum UserRole {
  ADMIN = 'ADMIN',
  GERENTE = 'GERENTE',
  VENDEDOR = 'VENDEDOR'
}

export enum UserEstado {
  REGISTRADO = 'REGISTRADO',
  APROBADO = 'APROBADO',
  RECHAZADO = 'RECHAZADO',
  SUSPENDIDO = 'SUSPENDIDO'
}

// ===============================================
// TIPOS DE BASE DE DATOS
// ===============================================

export interface User {
  id: string;
  email: string;
  password_hash: string;
  nombre_completo: string;
  rol: UserRole | null;
  estado: UserEstado;
  email_verificado: boolean;
  token_confirmacion: string | null;
  token_expiracion: string | null;
  created_at: string;
  updated_at: string;
}

// ===============================================
// TIPOS PARA API REQUESTS
// ===============================================

export interface RegisterRequest {
  email: string;
  password: string;
  confirmPassword: string;
  nombre_completo: string;
}

export interface ConfirmEmailRequest {
  token: string;
}

export interface ResendConfirmationRequest {
  email: string;
}

export interface LoginRequest {
  email: string;
  password: string;
}

// ===============================================
// TIPOS PARA API RESPONSES
// ===============================================

export interface ApiResponse<T = any> {
  data: T | null;
  error: string | null;
  message?: string;
}

export interface RegisterResponse {
  user_id: string;
  email: string;
  message: string;
}

export interface ConfirmEmailResponse {
  user_id: string;
  email: string;
  message: string;
}

export interface LoginResponse {
  user: Omit<User, 'password_hash' | 'token_confirmacion' | 'token_expiracion'>;
  access_token: string;
  refresh_token: string;
}

// ===============================================
// TIPOS PARA ERRORES
// ===============================================

export class ValidationError extends Error {
  constructor(message: string, public field?: string) {
    super(message);
    this.name = 'ValidationError';
  }
}

export class DatabaseError extends Error {
  constructor(message: string, public originalError?: any) {
    super(message);
    this.name = 'DatabaseError';
  }
}

export class AuthenticationError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'AuthenticationError';
  }
}

export class EmailError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'EmailError';
  }
}

// ===============================================
// TIPOS PARA CONFIGURACIÓN
// ===============================================

export interface EmailConfig {
  from_email: string;
  smtp_host: string;
  smtp_port: number;
  smtp_user: string;
  smtp_password: string;
}

export interface AppConfig {
  jwt_secret: string;
  jwt_expiration: string;
  frontend_url: string;
  email: EmailConfig;
}

// ===============================================
// CONSTANTES DEL SISTEMA
// ===============================================

export const VALIDATION_RULES = {
  PASSWORD_MIN_LENGTH: 8,
  EMAIL_REGEX: /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/,
  NOMBRE_MIN_LENGTH: 2,
  TOKEN_EXPIRATION_HOURS: 24,
  MAX_RESEND_ATTEMPTS: 3,
  RESEND_COOLDOWN_MINUTES: 5
} as const;

export const ERROR_MESSAGES = {
  // Validación de campos
  EMAIL_REQUIRED: 'Email es requerido',
  EMAIL_INVALID: 'Formato de email inválido',
  EMAIL_DUPLICATE: 'Este email ya está registrado',

  PASSWORD_REQUIRED: 'Contraseña es requerida',
  PASSWORD_TOO_SHORT: 'Contraseña debe tener al menos 8 caracteres',
  PASSWORDS_NO_MATCH: 'Las contraseñas no coinciden',

  NOMBRE_REQUIRED: 'Nombre completo es requerido',
  NOMBRE_TOO_SHORT: 'Nombre debe tener al menos 2 caracteres',

  // Autenticación
  USER_NOT_FOUND: 'Usuario no encontrado',
  INVALID_CREDENTIALS: 'Email o contraseña incorrectos',
  ACCOUNT_NOT_VERIFIED: 'Tu cuenta está esperando verificación de email',
  ACCOUNT_NOT_APPROVED: 'Tu cuenta está esperando aprobación del administrador',
  ACCOUNT_REJECTED: 'Tu cuenta ha sido rechazada',
  ACCOUNT_SUSPENDED: 'Tu cuenta ha sido suspendida',

  // Confirmación de email
  TOKEN_REQUIRED: 'Token de confirmación requerido',
  TOKEN_INVALID: 'Enlace de confirmación inválido o expirado',
  EMAIL_ALREADY_VERIFIED: 'Este email ya ha sido verificado',

  // Sistema
  REGISTRATION_SUCCESS: 'Registro exitoso. Revisa tu email para confirmar tu cuenta',
  EMAIL_CONFIRMED: 'Email confirmado exitosamente',
  CONFIRMATION_RESENT: 'Email de confirmación reenviado',

  // Errores internos
  DATABASE_ERROR: 'Error interno del servidor',
  EMAIL_SEND_ERROR: 'Error al enviar email de confirmación',
  INTERNAL_ERROR: 'Error interno del servidor'
} as const;