import 'package:flutter/material.dart';

class SaveTransactionButton extends StatelessWidget {
  final bool isEditing;
  final VoidCallback onPressed;

  const SaveTransactionButton({
    super.key,
    required this.isEditing,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      child: Text(isEditing ? 'Guardar Cambios' : 'Crear Transacción'),
    );
  }
}
