// Edge Function: auth/confirm-email
// Descripción: Confirma email de usuario usando token seguro y marca email como verificado
// Especificación: Según HU-001 criterios CA-005 y CA-006

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import {
  corsHeaders,
  createSuccessResponse,
  createErrorResponse,
  handleError,
  getRequiredEnvVar,
  handleDatabaseResult,
  isExpired
} from '../../shared/utils.ts';
import {
  validateRequest,
  validateConfirmEmailRequest,
  validateTokenExpiration
} from '../../shared/validators.ts';
import {
  ConfirmEmailRequest,
  ConfirmEmailResponse,
  ERROR_MESSAGES,
  ValidationError,
  DatabaseError,
  User
} from '../../shared/types.ts';

// ===============================================
// CONFIGURACIÓN
// ===============================================

const supabaseUrl = getRequiredEnvVar('SUPABASE_URL');
const supabaseServiceKey = getRequiredEnvVar('SUPABASE_SERVICE_ROLE_KEY');

// ===============================================
// FUNCIÓN PRINCIPAL
// ===============================================

export default async function handler(req: Request): Promise<Response> {
  // Manejar preflight CORS
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  // Solo permitir POST
  if (req.method !== 'POST') {
    return createErrorResponse('Método no permitido', 405);
  }

  try {
    // 1. Validar request
    const requestData = await validateRequest(req, validateConfirmEmailRequest);

    // 2. Buscar usuario por token
    const user = await findUserByToken(requestData.token);

    // 3. Validar token y expiración
    validateTokenAndExpiration(user);

    // 4. Confirmar email en BD
    const updatedUser = await confirmUserEmail(user.id);

    // 5. Respuesta exitosa
    const response: ConfirmEmailResponse = {
      user_id: updatedUser.id,
      email: updatedUser.email,
      message: ERROR_MESSAGES.EMAIL_CONFIRMED
    };

    return createSuccessResponse(response, ERROR_MESSAGES.EMAIL_CONFIRMED);

  } catch (error) {
    return handleError(error);
  }
}

// ===============================================
// FUNCIONES AUXILIARES
// ===============================================

async function findUserByToken(token: string): Promise<User> {
  const supabase = createClient(supabaseUrl, supabaseServiceKey);

  const { data, error } = await supabase
    .from('users')
    .select('*')
    .eq('token_confirmacion', token)
    .single();

  if (error) {
    if (error.code === 'PGRST116') { // No rows found
      throw new ValidationError(ERROR_MESSAGES.TOKEN_INVALID);
    }
    throw new DatabaseError('Error al buscar usuario por token', error);
  }

  return handleDatabaseResult({ data, error: null }, 'Error al buscar usuario');
}

function validateTokenAndExpiration(user: User): void {
  // Verificar que el usuario no haya confirmado ya su email
  if (user.email_verificado) {
    throw new ValidationError(ERROR_MESSAGES.EMAIL_ALREADY_VERIFIED);
  }

  // Verificar que el token no haya expirado
  if (!user.token_expiracion || isExpired(user.token_expiracion)) {
    throw new ValidationError(ERROR_MESSAGES.TOKEN_INVALID);
  }

  // Verificar que el token exista (doble verificación)
  if (!user.token_confirmacion) {
    throw new ValidationError(ERROR_MESSAGES.TOKEN_INVALID);
  }
}

async function confirmUserEmail(userId: string): Promise<User> {
  const supabase = createClient(supabaseUrl, supabaseServiceKey);

  const { data, error } = await supabase
    .from('users')
    .update({
      email_verificado: true,
      token_confirmacion: null,
      token_expiracion: null,
      updated_at: new Date().toISOString()
    })
    .eq('id', userId)
    .select()
    .single();

  if (error) {
    console.error('Error updating user email confirmation:', error);
    throw new DatabaseError('Error al confirmar email', error);
  }

  return handleDatabaseResult({ data, error: null }, 'Error al actualizar usuario');
}

// ===============================================
// CONFIGURACIÓN PARA DEPLOY
// ===============================================

Deno.serve(handler);