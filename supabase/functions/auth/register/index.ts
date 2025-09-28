// Edge Function: auth/register
// Descripción: Registra nuevos usuarios con validación de email, hash de contraseña y envío de confirmación
// Especificación: Según HU-001 criterios CA-001 a CA-004

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import {
  corsHeaders,
  createSuccessResponse,
  createErrorResponse,
  handleError,
  generateSecureToken,
  generateTokenExpiration,
  hashPassword,
  generateConfirmationEmailHTML,
  generateConfirmationEmailText,
  getRequiredEnvVar,
  handleDatabaseResult
} from '../../shared/utils.ts';
import {
  validateRequest,
  validateRegisterRequest
} from '../../shared/validators.ts';
import {
  RegisterRequest,
  RegisterResponse,
  ERROR_MESSAGES,
  ValidationError,
  DatabaseError,
  EmailError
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
    const requestData = await validateRequest(req, validateRegisterRequest);

    // 2. Verificar email duplicado
    await checkEmailNotDuplicated(requestData.email);

    // 3. Crear usuario en BD
    const user = await createUserInDatabase(requestData);

    // 4. Enviar email de confirmación
    await sendConfirmationEmail(user.email, user.nombre_completo, user.token_confirmacion!);

    // 5. Respuesta exitosa
    const response: RegisterResponse = {
      user_id: user.id,
      email: user.email,
      message: ERROR_MESSAGES.REGISTRATION_SUCCESS
    };

    return createSuccessResponse(response, ERROR_MESSAGES.REGISTRATION_SUCCESS, 201);

  } catch (error) {
    return handleError(error);
  }
}

// ===============================================
// FUNCIONES AUXILIARES
// ===============================================

async function checkEmailNotDuplicated(email: string): Promise<void> {
  const supabase = createClient(supabaseUrl, supabaseServiceKey);

  const { data, error } = await supabase
    .from('users')
    .select('email')
    .eq('email', email)
    .single();

  if (error && error.code !== 'PGRST116') { // PGRST116 = no rows found
    throw new DatabaseError('Error al verificar email duplicado', error);
  }

  if (data) {
    throw new ValidationError(ERROR_MESSAGES.EMAIL_DUPLICATE, 'email');
  }
}

async function createUserInDatabase(requestData: RegisterRequest) {
  const supabase = createClient(supabaseUrl, supabaseServiceKey);

  // Generar datos seguros
  const passwordHash = await hashPassword(requestData.password);
  const confirmationToken = generateSecureToken();
  const tokenExpiration = generateTokenExpiration();

  // Crear usuario
  const { data, error } = await supabase
    .from('users')
    .insert({
      email: requestData.email,
      password_hash: passwordHash,
      nombre_completo: requestData.nombre_completo,
      rol: null, // Sin rol hasta aprobación admin
      estado: 'REGISTRADO',
      email_verificado: false,
      token_confirmacion: confirmationToken,
      token_expiracion: tokenExpiration.toISOString()
    })
    .select()
    .single();

  if (error) {
    console.error('Database error creating user:', error);
    throw new DatabaseError('Error al crear usuario', error);
  }

  return handleDatabaseResult(data ? { data, error: null } : { data: null, error }, 'Error al crear usuario');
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
    console.log('=== EMAIL DE CONFIRMACIÓN ===');
    console.log(`Para: ${email}`);
    console.log(`Asunto: Confirma tu cuenta - Sistema de Medias`);
    console.log(`URL de confirmación: ${confirmationUrl}`);
    console.log('========================');

    // En producción, aquí iría la integración con el servicio de email:
    /*
    const emailService = new EmailService();
    await emailService.send({
      to: email,
      subject: 'Confirma tu cuenta - Sistema de Medias',
      html: generateConfirmationEmailHTML(nombre_completo, confirmationUrl),
      text: generateConfirmationEmailText(nombre_completo, confirmationUrl)
    });
    */

  } catch (error) {
    console.error('Error sending confirmation email:', error);
    throw new EmailError('Error al enviar email de confirmación');
  }
}

// ===============================================
// CONFIGURACIÓN PARA DEPLOY
// ===============================================

// Esto permite que la función sea llamada desde Supabase Edge Functions
Deno.serve(handler);