import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.nombreCompleto,
    super.rol,
    required super.estado,
    required super.emailVerificado,
    super.tokenConfirmacion,
    super.tokenExpiracion,
    required super.createdAt,
    required super.updatedAt,
    super.tiendaId,
  });

  /// Factory constructor desde JSON de Supabase
  /// Mapeo EXACTO snake_case (BD) → camelCase (Dart)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      // Mapeo exacto según esquema HU-001
      id: json['id'] as String,
      email: json['email'] as String,
      nombreCompleto: json['nombre_completo'] as String, // snake_case → camelCase
      rol: UserRole.fromStringNullable(json['rol'] as String?),
      estado: UserStatus.fromString(json['estado'] as String),
      emailVerificado: json['email_verificado'] as bool, // snake_case → camelCase
      tokenConfirmacion: json['token_confirmacion'] as String?, // snake_case → camelCase
      tokenExpiracion: json['token_expiracion'] != null
          ? DateTime.parse(json['token_expiracion'] as String) // snake_case → camelCase
          : null,
      createdAt: DateTime.parse(json['created_at'] as String), // snake_case → camelCase
      updatedAt: DateTime.parse(json['updated_at'] as String), // snake_case → camelCase
      tiendaId: json['tienda_id'] as String?, // snake_case → camelCase (futura implementación)
    );
  }

  /// Convertir a JSON para Supabase
  /// Mapeo EXACTO camelCase (Dart) → snake_case (BD)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'nombre_completo': nombreCompleto, // camelCase → snake_case
      'rol': rol?.value,
      'estado': estado.value,
      'email_verificado': emailVerificado, // camelCase → snake_case
      'token_confirmacion': tokenConfirmacion, // camelCase → snake_case
      'token_expiracion': tokenExpiracion?.toIso8601String(), // camelCase → snake_case
      'created_at': createdAt.toIso8601String(), // camelCase → snake_case
      'updated_at': updatedAt.toIso8601String(), // camelCase → snake_case
      'tienda_id': tiendaId, // camelCase → snake_case
    };
  }

  /// Factory constructor para registro (sin campos generados por BD)
  factory UserModel.forRegistration({
    required String email,
    required String nombreCompleto,
    required String passwordHash,
    required String tokenConfirmacion,
    required DateTime tokenExpiracion,
  }) {
    final now = DateTime.now();
    return UserModel(
      id: '', // Será generado por Supabase
      email: email,
      nombreCompleto: nombreCompleto,
      rol: null, // Será asignado por admin después de aprobación
      estado: UserStatus.registrado,
      emailVerificado: false,
      tokenConfirmacion: tokenConfirmacion,
      tokenExpiracion: tokenExpiracion,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Factory constructor desde response de autenticación
  factory UserModel.fromAuthResponse(Map<String, dynamic> authData) {
    final userData = authData['user'] as Map<String, dynamic>;
    return UserModel.fromJson(userData);
  }

  /// Convertir a JSON para request de registro (solo campos necesarios)
  Map<String, dynamic> toRegistrationJson({required String passwordHash}) {
    return {
      'email': email,
      'password_hash': passwordHash, // Campo específico para registro
      'nombre_completo': nombreCompleto,
      'token_confirmacion': tokenConfirmacion,
      'token_expiracion': tokenExpiracion?.toIso8601String(),
      // Los demás campos tienen valores por defecto en BD:
      // - id: generado automáticamente (UUID)
      // - rol: NULL (será asignado por admin)
      // - estado: 'REGISTRADO' (default en BD)
      // - email_verificado: false (default en BD)
      // - created_at: NOW() (default en BD)
      // - updated_at: NOW() (default en BD)
    };
  }

  /// JSON para confirmación de email
  Map<String, dynamic> toEmailConfirmationJson() {
    return {
      'token_confirmacion': tokenConfirmacion,
    };
  }

  /// JSON para reenvío de confirmación
  Map<String, dynamic> toResendConfirmationJson() {
    return {
      'email': email,
    };
  }

  /// JSON para login
  Map<String, dynamic> toLoginJson({required String password}) {
    return {
      'email': email,
      'password': password,
    };
  }

  /// Crea una copia del UserModel con campos actualizados
  @override
  UserModel copyWith({
    String? id,
    String? email,
    String? nombreCompleto,
    UserRole? rol,
    UserStatus? estado,
    bool? emailVerificado,
    String? tokenConfirmacion,
    DateTime? tokenExpiracion,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? tiendaId,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      rol: rol ?? this.rol,
      estado: estado ?? this.estado,
      emailVerificado: emailVerificado ?? this.emailVerificado,
      tokenConfirmacion: tokenConfirmacion ?? this.tokenConfirmacion,
      tokenExpiracion: tokenExpiracion ?? this.tokenExpiracion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tiendaId: tiendaId ?? this.tiendaId,
    );
  }

  /// Crear UserModel vacío para testing
  factory UserModel.empty() {
    final now = DateTime.now();
    return UserModel(
      id: '',
      email: '',
      nombreCompleto: '',
      estado: UserStatus.registrado,
      emailVerificado: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Crear UserModel mock para testing
  factory UserModel.mock({
    String? id,
    String? email,
    String? nombreCompleto,
    UserRole? rol,
    UserStatus? estado,
    bool? emailVerificado,
  }) {
    final now = DateTime.now();
    return UserModel(
      id: id ?? 'mock-user-id',
      email: email ?? 'test@example.com',
      nombreCompleto: nombreCompleto ?? 'Usuario Mock',
      rol: rol,
      estado: estado ?? UserStatus.registrado,
      emailVerificado: emailVerificado ?? false,
      createdAt: now,
      updatedAt: now,
    );
  }
}