// Validadores para Edge Functions - Sistema de Medias
// Este archivo contiene todas las validaciones de entrada para las APIs

import {
  ValidationError,
  RegisterRequest,
  ConfirmEmailRequest,
  ResendConfirmationRequest,
  LoginRequest,
  VALIDATION_RULES,
  ERROR_MESSAGES
} from './types.ts';

// ===============================================
// VALIDADORES DE CAMPOS INDIVIDUALES
// ===============================================

export function validateEmail(email: string): void {
  if (!email) {
    throw new ValidationError(ERROR_MESSAGES.EMAIL_REQUIRED, 'email');
  }

  if (!VALIDATION_RULES.EMAIL_REGEX.test(email)) {
    throw new ValidationError(ERROR_MESSAGES.EMAIL_INVALID, 'email');
  }
}

export function validatePassword(password: string): void {
  if (!password) {
    throw new ValidationError(ERROR_MESSAGES.PASSWORD_REQUIRED, 'password');
  }

  if (password.length < VALIDATION_RULES.PASSWORD_MIN_LENGTH) {
    throw new ValidationError(ERROR_MESSAGES.PASSWORD_TOO_SHORT, 'password');
  }
}

export function validatePasswordConfirmation(password: string, confirmPassword: string): void {
  if (password !== confirmPassword) {
    throw new ValidationError(ERROR_MESSAGES.PASSWORDS_NO_MATCH, 'confirmPassword');
  }
}

export function validateNombreCompleto(nombre_completo: string): void {
  if (!nombre_completo) {
    throw new ValidationError(ERROR_MESSAGES.NOMBRE_REQUIRED, 'nombre_completo');
  }

  const trimmedName = nombre_completo.trim();
  if (trimmedName.length < VALIDATION_RULES.NOMBRE_MIN_LENGTH) {
    throw new ValidationError(ERROR_MESSAGES.NOMBRE_TOO_SHORT, 'nombre_completo');
  }
}

export function validateToken(token: string): void {
  if (!token || token.trim().length === 0) {
    throw new ValidationError(ERROR_MESSAGES.TOKEN_REQUIRED, 'token');
  }
}

// ===============================================
// VALIDADORES DE REQUEST COMPLETOS
// ===============================================

export function validateRegisterRequest(data: any): RegisterRequest {
  // Verificar que todos los campos requeridos estén presentes
  const { email, password, confirmPassword, nombre_completo } = data;

  // Validar cada campo
  validateEmail(email);
  validatePassword(password);
  validatePasswordConfirmation(password, confirmPassword);
  validateNombreCompleto(nombre_completo);

  return {
    email: email.toLowerCase().trim(),
    password,
    confirmPassword,
    nombre_completo: nombre_completo.trim()
  };
}

export function validateConfirmEmailRequest(data: any): ConfirmEmailRequest {
  const { token } = data;

  validateToken(token);

  return {
    token: token.trim()
  };
}

export function validateResendConfirmationRequest(data: any): ResendConfirmationRequest {
  const { email } = data;

  validateEmail(email);

  return {
    email: email.toLowerCase().trim()
  };
}

export function validateLoginRequest(data: any): LoginRequest {
  const { email, password } = data;

  validateEmail(email);

  if (!password) {
    throw new ValidationError(ERROR_MESSAGES.PASSWORD_REQUIRED, 'password');
  }

  return {
    email: email.toLowerCase().trim(),
    password
  };
}

// ===============================================
// VALIDADOR GENÉRICO DE REQUEST
// ===============================================

export async function validateRequest<T>(
  req: Request,
  validator: (data: any) => T
): Promise<T> {
  try {
    const contentType = req.headers.get('content-type');

    if (!contentType || !contentType.includes('application/json')) {
      throw new ValidationError('Content-Type debe ser application/json');
    }

    const body = await req.json();

    if (!body || typeof body !== 'object') {
      throw new ValidationError('Body del request debe ser un objeto JSON válido');
    }

    return validator(body);
  } catch (error) {
    if (error instanceof ValidationError) {
      throw error;
    }

    // Si es error de JSON parsing
    if (error instanceof SyntaxError) {
      throw new ValidationError('JSON inválido en el body del request');
    }

    throw new ValidationError('Error al procesar el request');
  }
}

// ===============================================
// SANITIZADORES
// ===============================================

export function sanitizeString(value: string): string {
  return value.trim().replace(/\s+/g, ' ');
}

export function sanitizeEmail(email: string): string {
  return email.toLowerCase().trim();
}

// ===============================================
// VALIDADORES DE LÓGICA DE NEGOCIO
// ===============================================

export function validateTokenExpiration(token_expiracion: string | null): void {
  if (!token_expiracion) {
    throw new ValidationError(ERROR_MESSAGES.TOKEN_INVALID);
  }

  const expirationDate = new Date(token_expiracion);
  const now = new Date();

  if (expirationDate <= now) {
    throw new ValidationError(ERROR_MESSAGES.TOKEN_INVALID);
  }
}

export function validateUserCanResendConfirmation(
  email_verificado: boolean,
  lastResendTime: Date | null,
  resendCount: number
): void {
  if (email_verificado) {
    throw new ValidationError(ERROR_MESSAGES.EMAIL_ALREADY_VERIFIED);
  }

  // Verificar cooldown entre reenvíos
  if (lastResendTime) {
    const cooldownMs = VALIDATION_RULES.RESEND_COOLDOWN_MINUTES * 60 * 1000;
    const timeSinceLastResend = Date.now() - lastResendTime.getTime();

    if (timeSinceLastResend < cooldownMs) {
      const minutesRemaining = Math.ceil((cooldownMs - timeSinceLastResend) / (60 * 1000));
      throw new ValidationError(
        `Debes esperar ${minutesRemaining} minutos antes de reenviar el email`
      );
    }
  }

  // Verificar límite de reenvíos
  if (resendCount >= VALIDATION_RULES.MAX_RESEND_ATTEMPTS) {
    throw new ValidationError(
      'Has excedido el límite de reenvíos. Contacta al administrador'
    );
  }
}