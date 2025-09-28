// Utilidades compartidas para Edge Functions - Sistema de Medias
// Este archivo contiene funciones utilitarias usadas en todas las Edge Functions

import {
  ApiResponse,
  ValidationError,
  DatabaseError,
  AuthenticationError,
  EmailError,
  ERROR_MESSAGES
} from './types.ts';

// ===============================================
// CORS HEADERS
// ===============================================

export const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS'
};

// ===============================================
// MANEJADORES DE RESPUESTA
// ===============================================

export function createSuccessResponse<T>(
  data: T,
  message?: string,
  status: number = 200
): Response {
  const response: ApiResponse<T> = {
    data,
    error: null,
    message
  };

  return new Response(JSON.stringify(response), {
    status,
    headers: {
      ...corsHeaders,
      'Content-Type': 'application/json'
    }
  });
}

export function createErrorResponse(
  error: string,
  status: number = 400,
  field?: string
): Response {
  const response: ApiResponse = {
    data: null,
    error,
    ...(field && { field })
  };

  return new Response(JSON.stringify(response), {
    status,
    headers: {
      ...corsHeaders,
      'Content-Type': 'application/json'
    }
  });
}

// ===============================================
// MANEJADOR DE ERRORES CENTRALIZADO
// ===============================================

export function handleError(error: any): Response {
  console.error('Error in Edge Function:', error);

  if (error instanceof ValidationError) {
    return createErrorResponse(error.message, 400, error.field);
  }

  if (error instanceof AuthenticationError) {
    return createErrorResponse(error.message, 401);
  }

  if (error instanceof DatabaseError) {
    console.error('Database error details:', error.originalError);
    return createErrorResponse(ERROR_MESSAGES.DATABASE_ERROR, 500);
  }

  if (error instanceof EmailError) {
    return createErrorResponse(ERROR_MESSAGES.EMAIL_SEND_ERROR, 500);
  }

  // Error genérico
  return createErrorResponse(ERROR_MESSAGES.INTERNAL_ERROR, 500);
}

// ===============================================
// UTILIDADES DE AUTENTICACIÓN
// ===============================================

export function generateSecureToken(): string {
  // Generar token seguro de 32 caracteres
  const array = new Uint8Array(24);
  crypto.getRandomValues(array);
  return Array.from(array, byte => byte.toString(16).padStart(2, '0')).join('');
}

export function generateTokenExpiration(): Date {
  const expiration = new Date();
  expiration.setHours(expiration.getHours() + 24); // 24 horas
  return expiration;
}

export async function hashPassword(password: string): Promise<string> {
  // Usar Web Crypto API para hash seguro
  const encoder = new TextEncoder();
  const data = encoder.encode(password);
  const hashBuffer = await crypto.subtle.digest('SHA-256', data);
  const hashArray = Array.from(new Uint8Array(hashBuffer));
  return hashArray.map(b => b.toString(16).padStart(2, '0')).join('');
}

export async function verifyPassword(password: string, hash: string): Promise<boolean> {
  const passwordHash = await hashPassword(password);
  return passwordHash === hash;
}

// ===============================================
// UTILIDADES DE EMAIL
// ===============================================

export function generateConfirmationEmailHTML(
  nombre_completo: string,
  confirmationUrl: string
): string {
  return `
    <!DOCTYPE html>
    <html>
    <head>
        <meta charset="utf-8">
        <title>Confirma tu cuenta</title>
        <style>
            body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 600px; margin: 0 auto; padding: 20px; }
            .header { background: #007bff; color: white; padding: 20px; text-align: center; }
            .content { padding: 30px 20px; background: #f9f9f9; }
            .button {
                display: inline-block;
                background: #007bff;
                color: white;
                padding: 12px 30px;
                text-decoration: none;
                border-radius: 5px;
                margin: 20px 0;
            }
            .footer { padding: 20px; text-align: center; color: #666; font-size: 14px; }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>Sistema de Medias</h1>
            </div>
            <div class="content">
                <h2>¡Hola ${nombre_completo}!</h2>
                <p>Gracias por registrarte en nuestro sistema. Para completar tu registro, necesitas confirmar tu dirección de email.</p>
                <p>Haz clic en el siguiente botón para confirmar tu cuenta:</p>
                <a href="${confirmationUrl}" class="button">Confirmar Email</a>
                <p>Si no puedes hacer clic en el botón, copia y pega este enlace en tu navegador:</p>
                <p style="word-break: break-all; color: #007bff;">${confirmationUrl}</p>
                <p><strong>Importante:</strong> Este enlace expirará en 24 horas.</p>
                <p>Una vez confirmado tu email, tu cuenta quedará pendiente de aprobación por un administrador.</p>
            </div>
            <div class="footer">
                <p>Si no te registraste en nuestro sistema, puedes ignorar este email.</p>
                <p>© 2024 Sistema de Medias. Todos los derechos reservados.</p>
            </div>
        </div>
    </body>
    </html>
  `;
}

export function generateConfirmationEmailText(
  nombre_completo: string,
  confirmationUrl: string
): string {
  return `
    Hola ${nombre_completo},

    Gracias por registrarte en nuestro Sistema de Medias.

    Para completar tu registro, confirma tu email haciendo clic en este enlace:
    ${confirmationUrl}

    Este enlace expirará en 24 horas.

    Una vez confirmado tu email, tu cuenta quedará pendiente de aprobación por un administrador.

    Si no te registraste en nuestro sistema, puedes ignorar este email.

    Saludos,
    Equipo del Sistema de Medias
  `;
}

// ===============================================
// UTILIDADES DE BASE DE DATOS
// ===============================================

export function createDatabaseError(message: string, originalError?: any): DatabaseError {
  return new DatabaseError(message, originalError);
}

export function handleDatabaseResult<T>(result: any, errorMessage: string): T {
  if (result.error) {
    throw createDatabaseError(errorMessage, result.error);
  }

  return result.data;
}

// ===============================================
// UTILIDADES DE VALIDACIÓN
// ===============================================

export function isValidUUID(uuid: string): boolean {
  const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
  return uuidRegex.test(uuid);
}

export function sanitizeInput(input: string): string {
  return input.trim().replace(/[<>]/g, '');
}

// ===============================================
// UTILIDADES DE CONFIGURACIÓN
// ===============================================

export function getRequiredEnvVar(name: string): string {
  const value = Deno.env.get(name);
  if (!value) {
    throw new Error(`Required environment variable ${name} is not set`);
  }
  return value;
}

export function getOptionalEnvVar(name: string, defaultValue: string): string {
  return Deno.env.get(name) || defaultValue;
}

// ===============================================
// UTILIDADES DE FECHA Y TIEMPO
// ===============================================

export function formatDateForDB(date: Date): string {
  return date.toISOString();
}

export function isExpired(expirationDate: string): boolean {
  return new Date(expirationDate) <= new Date();
}

export function addHours(date: Date, hours: number): Date {
  const result = new Date(date);
  result.setHours(result.getHours() + hours);
  return result;
}