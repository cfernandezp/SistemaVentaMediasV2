// Edge Function: auth/resend-confirmation
// Descripción: Reenvía email de confirmación con nuevo token para usuarios no verificados
// Especificación: Según HU-001 criterio CA-007

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import {
  corsHeaders,
  createSuccessResponse,
  createErrorResponse,
  handleError,
  generateSecureToken,
  generateTokenExpiration,
  generateConfirmationEmailHTML,
  generateConfirmationEmailText,
  getRequiredEnvVar,
  handleDatabaseResult
} from '../../shared/utils.ts';
import {
  validateRequest,
  validateResendConfirmationRequest,
  validateUserCanResendConfirmation
} from '../../shared/validators.ts';
import {
  ResendConfirmationRequest,
  ERROR_MESSAGES,
  ValidationError,
  DatabaseError,
  EmailError,
  User
} from '../../shared/types.ts';

// ===============================================
// CONFIGURACIÓN
// ===============================================

const supabaseUrl = getRequiredEnvVar('SUPABASE_URL');
const supabaseServiceKey = getRequiredEnvVar('SUPABASE_SERVICE_ROLE_KEY');
const frontendUrl = getRequiredEnvVar('FRONTEND_URL');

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
    const requestData = await validateRequest(req, validateResendConfirmationRequest);

    // 2. Buscar usuario por email
    const user = await findUserByEmail(requestData.email);

    // 3. Validar que puede reenviar confirmación
    validateResendEligibility(user);

    // 4. Generar nuevo token y actualizar BD
    const updatedUser = await generateNewConfirmationToken(user.id);

    // 5. Enviar nuevo email de confirmación
    await sendConfirmationEmail(
      updatedUser.email,
      updatedUser.nombre_completo,
      updatedUser.token_confirmacion!
    );

    // 6. Respuesta exitosa
    return createSuccessResponse(
      {
        user_id: updatedUser.id,
        email: updatedUser.email,
        message: ERROR_MESSAGES.CONFIRMATION_RESENT
      },
      ERROR_MESSAGES.CONFIRMATION_RESENT
    );

  } catch (error) {
    return handleError(error);
  }
}

// ===============================================
// FUNCIONES AUXILIARES
// ===============================================

async function findUserByEmail(email: string): Promise<User> {
  const supabase = createClient(supabaseUrl, supabaseServiceKey);

  const { data, error } = await supabase
    .from('users')
    .select('*')
    .eq('email', email)
    .single();

  if (error) {
    if (error.code === 'PGRST116') { // No rows found
      throw new ValidationError(ERROR_MESSAGES.USER_NOT_FOUND);
    }
    throw new DatabaseError('Error al buscar usuario por email', error);
  }

  return handleDatabaseResult({ data, error: null }, 'Error al buscar usuario');
}

function validateResendEligibility(user: User): void {
  // Verificar que el email no esté ya verificado
  if (user.email_verificado) {
    throw new ValidationError(ERROR_MESSAGES.EMAIL_ALREADY_VERIFIED);
  }

  // Verificar que el usuario esté en estado REGISTRADO
  if (user.estado !== 'REGISTRADO') {
    throw new ValidationError('Solo usuarios registrados pueden solicitar reenvío de confirmación');
  }

  // Aquí podrías agregar más validaciones de cooldown/límites si fuera necesario
  // Por ejemplo, verificar timestamp de último reenvío desde una tabla de auditoría
  // validateUserCanResendConfirmation(user.email_verificado, lastResendTime, resendCount);
}

async function generateNewConfirmationToken(userId: string): Promise<User> {
  const supabase = createClient(supabaseUrl, supabaseServiceKey);

  // Generar nuevo token y expiración
  const newToken = generateSecureToken();
  const newExpiration = generateTokenExpiration();

  const { data, error } = await supabase
    .from('users')
    .update({
      token_confirmacion: newToken,
      token_expiracion: newExpiration.toISOString(),
      updated_at: new Date().toISOString()
    })
    .eq('id', userId)
    .select()
    .single();

  if (error) {
    console.error('Error updating user confirmation token:', error);
    throw new DatabaseError('Error al generar nuevo token', error);
  }

  return handleDatabaseResult({ data, error: null }, 'Error al actualizar token');
}

async function sendConfirmationEmail(
  email: string,
  nombre_completo: string,
  token: string
): Promise<void> {
  const confirmationUrl = `${frontendUrl}/confirm-email?token=${token}`;

  try {
    // Aquí se implementaría el envío real del email
    // Por ahora simularemos que se envía correctamente
    console.log('=== REENVÍO EMAIL DE CONFIRMACIÓN ===');
    console.log(`Para: ${email}`);
    console.log(`Asunto: Reenvío - Confirma tu cuenta - Sistema de Medias`);
    console.log(`URL de confirmación: ${confirmationUrl}`);
    console.log('====================================');

    // En producción, aquí iría la integración con el servicio de email:
    /*
    const emailService = new EmailService();
    await emailService.send({
      to: email,
      subject: 'Reenvío - Confirma tu cuenta - Sistema de Medias',
      html: generateConfirmationEmailHTML(nombre_completo, confirmationUrl),
      text: generateConfirmationEmailText(nombre_completo, confirmationUrl)
    });
    */

  } catch (error) {
    console.error('Error sending confirmation email:', error);
    throw new EmailError('Error al reenviar email de confirmación');
  }
}

// ===============================================
// CONFIGURACIÓN PARA DEPLOY
// ===============================================

Deno.serve(handler);