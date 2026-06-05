import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

const List<Map<String, dynamic>> predefinedColors = [
  {'name': 'Rojo', 'code': '#E53935', 'color': Color(0xFFE53935)},
  {'name': 'Rosa', 'code': '#D81B60', 'color': Color(0xFFD81B60)},
  {'name': 'Morado', 'code': '#8E24AA', 'color': Color(0xFF8E24AA)},
  {'name': 'Azul', 'code': '#1E88E5', 'color': Color(0xFF1E88E5)},
  {'name': 'Cyan', 'code': '#00ACC1', 'color': Color(0xFF00ACC1)},
  {'name': 'Verde', 'code': '#43A047', 'color': Color(0xFF43A047)},
  {'name': 'Lima', 'code': '#7CB342', 'color': Color(0xFF7CB342)},
  {'name': 'Amarillo', 'code': '#FDD835', 'color': Color(0xFFFDD835)},
  {'name': 'Naranja', 'code': '#FB8C00', 'color': Color(0xFFFB8C00)},
  {'name': 'Café', 'code': '#6D4C41', 'color': Color(0xFF6D4C41)},
  {'name': 'Gris', 'code': '#757575', 'color': Color(0xFF757575)},
  {'name': 'Azul Gris', 'code': '#546E7A', 'color': Color(0xFF546E7A)},
];

void showCreateCategoryDialog(BuildContext context) {
  final nameController = TextEditingController();
  int selectedColorIndex = 0;

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Nueva Categoría',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Nombre de la categoría',
                      labelStyle: TextStyle(color: Colors.white70),
                      prefixIcon: Icon(
                        Icons.label_outline,
                        color: Colors.white54,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white24),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white54),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Elige un color:',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(predefinedColors.length, (index) {
                      final c = predefinedColors[index];
                      final isSelected = selectedColorIndex == index;
                      return GestureDetector(
                        onTap: () {
                          setDialogState(() {
                            selectedColorIndex = index;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: c['color'] as Color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 3,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: (c['color'] as Color).withValues(
                                        alpha: 0.5,
                                      ),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : [],
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : null,
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'Cancelar',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
              FilledButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  if (name.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Ingresa un nombre para la categoría'),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                    return;
                  }
                  final user = context.read<AuthProvider>().currentUser;
                  if (user != null && user.id != null) {
                    final colorCode =
                        predefinedColors[selectedColorIndex]['code'] as String;
                    context.read<CategoryProvider>().saveCategory(
                      userId: user.id!,
                      name: name,
                      colorCode: colorCode,
                    );
                  }
                  Navigator.pop(dialogContext);
                },
                child: const Text('Crear'),
              ),
            ],
          );
        },
      );
    },
  );
}
