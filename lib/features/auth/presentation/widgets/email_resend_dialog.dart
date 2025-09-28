import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

/// Diálogo para reenviar confirmación de email (CA-006)
class EmailResendDialog extends StatelessWidget {
  const EmailResendDialog({
    super.key,
    required this.email,
    required this.onResend,
  });

  final String email;
  final Function(String email) onResend;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthConfirmationResent) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
        } else if (state is AuthResendConfirmationError) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: AlertDialog(
        title: const Text('Confirmar Email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Debes confirmar tu email antes de iniciar sesión.',
            ),
            const SizedBox(height: 12),
            Text(
              'Email: $email',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text(
              '¿Deseas reenviar el email de confirmación?',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              final isLoading = state is AuthResendConfirmationLoading;

              return ElevatedButton(
                onPressed: isLoading ? null : () => onResend(email),
                child: isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Reenviar'),
              );
            },
          ),
        ],
      ),
    );
  }
}