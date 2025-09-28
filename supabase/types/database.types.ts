// Tipos de base de datos auto-generados para Supabase
// Este archivo define los tipos TypeScript exactos del schema de BD

export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

// ===============================================
// ENUMS DE LA BASE DE DATOS
// ===============================================

export type UserRole = 'ADMIN' | 'GERENTE' | 'VENDEDOR';

export type UserEstado = 'REGISTRADO' | 'APROBADO' | 'RECHAZADO' | 'SUSPENDIDO';

// ===============================================
// TIPOS DE TABLAS
// ===============================================

export interface Database {
  public: {
    Tables: {
      users: {
        Row: {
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
        };
        Insert: {
          id?: string;
          email: string;
          password_hash: string;
          nombre_completo: string;
          rol?: UserRole | null;
          estado?: UserEstado;
          email_verificado?: boolean;
          token_confirmacion?: string | null;
          token_expiracion?: string | null;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          id?: string;
          email?: string;
          password_hash?: string;
          nombre_completo?: string;
          rol?: UserRole | null;
          estado?: UserEstado;
          email_verificado?: boolean;
          token_confirmacion?: string | null;
          token_expiracion?: string | null;
          created_at?: string;
          updated_at?: string;
        };
      };
    };
    Views: {
      [_ in never]: never;
    };
    Functions: {
      [_ in never]: never;
    };
    Enums: {
      user_role: UserRole;
      user_estado: UserEstado;
    };
    CompositeTypes: {
      [_ in never]: never;
    };
  };
}

// ===============================================
// TYPES HELPERS
// ===============================================

export type Tables<
  PublicTableNameOrOptions extends
    | keyof (Database["public"]["Tables"])
    | { schema: keyof Database },
  TableName extends PublicTableNameOrOptions extends { schema: keyof Database }
    ? keyof (Database[PublicTableNameOrOptions["schema"]]["Tables"])
    : never = never
> = PublicTableNameOrOptions extends { schema: keyof Database }
  ? (Database[PublicTableNameOrOptions["schema"]]["Tables"])[TableName] extends {
      Row: infer R;
    }
    ? R
    : never
  : PublicTableNameOrOptions extends keyof (Database["public"]["Tables"])
  ? (Database["public"]["Tables"])[PublicTableNameOrOptions] extends {
      Row: infer R;
    }
    ? R
    : never
  : never;

export type TablesInsert<
  PublicTableNameOrOptions extends
    | keyof (Database["public"]["Tables"])
    | { schema: keyof Database },
  TableName extends PublicTableNameOrOptions extends { schema: keyof Database }
    ? keyof (Database[PublicTableNameOrOptions["schema"]]["Tables"])
    : never = never
> = PublicTableNameOrOptions extends { schema: keyof Database }
  ? (Database[PublicTableNameOrOptions["schema"]]["Tables"])[TableName] extends {
      Insert: infer I;
    }
    ? I
    : never
  : PublicTableNameOrOptions extends keyof (Database["public"]["Tables"])
  ? (Database["public"]["Tables"])[PublicTableNameOrOptions] extends {
      Insert: infer I;
    }
    ? I
    : never
  : never;

export type TablesUpdate<
  PublicTableNameOrOptions extends
    | keyof (Database["public"]["Tables"])
    | { schema: keyof Database },
  TableName extends PublicTableNameOrOptions extends { schema: keyof Database }
    ? keyof (Database[PublicTableNameOrOptions["schema"]]["Tables"])
    : never = never
> = PublicTableNameOrOptions extends { schema: keyof Database }
  ? (Database[PublicTableNameOrOptions["schema"]]["Tables"])[TableName] extends {
      Update: infer U;
    }
    ? U
    : never
  : PublicTableNameOrOptions extends keyof (Database["public"]["Tables"])
  ? (Database["public"]["Tables"])[PublicTableNameOrOptions] extends {
      Update: infer U;
    }
    ? U
    : never
  : never;

export type Enums<
  PublicEnumNameOrOptions extends
    | keyof (Database["public"]["Enums"])
    | { schema: keyof Database },
  EnumName extends PublicEnumNameOrOptions extends { schema: keyof Database }
    ? keyof (Database[PublicEnumNameOrOptions["schema"]]["Enums"])
    : never = never
> = PublicEnumNameOrOptions extends { schema: keyof Database }
  ? (Database[PublicEnumNameOrOptions["schema"]]["Enums"])[EnumName]
  : PublicEnumNameOrOptions extends keyof (Database["public"]["Enums"])
  ? (Database["public"]["Enums"])[PublicEnumNameOrOptions]
  : never;

// ===============================================
// SHORTCUTS PARA USO COMÚN
// ===============================================

// Tipo para un usuario completo de la BD
export type User = Tables<'users'>;

// Tipo para insertar un nuevo usuario
export type UserInsert = TablesInsert<'users'>;

// Tipo para actualizar un usuario
export type UserUpdate = TablesUpdate<'users'>;

// Tipo para usuario público (sin datos sensibles)
export type PublicUser = Omit<User, 'password_hash' | 'token_confirmacion' | 'token_expiracion'>;

// ===============================================
// COMMAND TO REGENERATE TYPES
// ===============================================

/*
Para regenerar estos tipos automáticamente desde la BD:

npx supabase gen types typescript --project-id YOUR_PROJECT_ID --schema public > supabase/types/database.types.ts

O usando la CLI local:

npx supabase gen types typescript --local > supabase/types/database.types.ts
*/