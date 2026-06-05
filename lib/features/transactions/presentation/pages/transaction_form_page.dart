import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction.dart';
import '../providers/transaction_provider.dart';
import '../widgets/save_transaction_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../categories/presentation/providers/category_provider.dart';

class TransactionFormPage extends StatefulWidget {
  final Transaction? transaction;

  const TransactionFormPage({super.key, this.transaction});

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final _descController = TextEditingController();
  final _amountController = TextEditingController();
  final _dateController = TextEditingController();
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _descController.text = widget.transaction!.description;
      _amountController.text = widget.transaction!.amount.toString();
      _dateController.text = widget.transaction!.date;
    } else {
      _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().currentUser;
      if (user != null && user.id != null) {
        context.read<CategoryProvider>().fetchCategories(user.id!);
      }
    });
  }

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final isEditing = widget.transaction != null;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Transacción' : 'Nueva Transacción'),
        backgroundColor: const Color(0xFF0F172A),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () => _delete(context),
            )
        ],
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Hero(
            tag: isEditing ? 'tx_${widget.transaction!.id}' : 'new_tx',
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _descController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Descripción', prefixIcon: Icon(Icons.description)),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Monto (usa negativo para gastos)', prefixIcon: Icon(Icons.attach_money)),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dateController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Fecha (yyyy-MM-dd)', prefixIcon: Icon(Icons.date_range)),
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: _selectedCategoryId,
                      items: context.watch<CategoryProvider>().categories.map((c) {
                        return DropdownMenuItem(value: c.id, child: Text(c.name));
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedCategoryId = val;
                        });
                      },
                      style: const TextStyle(color: Colors.white),
                      dropdownColor: const Color(0xFF1E293B),
                      decoration: const InputDecoration(labelText: 'Categoría', prefixIcon: Icon(Icons.category)),
                    ),
                    const SizedBox(height: 32),
                    switch (provider.status) {
                      TransactionStatus.loading => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      TransactionStatus.error => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            provider.errorMessage ?? 'Error de guardado',
                            style: TextStyle(color: colorScheme.error),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          SaveTransactionButton(isEditing: isEditing, onPressed: () => _save(context)),
                        ],
                      ),
                      _ => SaveTransactionButton(isEditing: isEditing, onPressed: () => _save(context)),
                    },
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _save(BuildContext context) async {
    final user = context.read<AuthProvider>().currentUser;
    final provider = context.read<TransactionProvider>();

    await provider.validateAndSaveTransaction(
      id: widget.transaction?.id,
      userId: user?.id,
      categoryId: _selectedCategoryId,
      description: _descController.text.trim(),
      amountText: _amountController.text,
      date: _dateController.text.trim(),
    );

    if (context.mounted && provider.status == TransactionStatus.success) {
      Navigator.pop(context);
    }
  }

  void _delete(BuildContext context) async {
    final provider = context.read<TransactionProvider>();
    await provider.validateAndDeleteTransaction(widget.transaction?.id);

    if (context.mounted && provider.status == TransactionStatus.success) {
      Navigator.pop(context);
    }
  }


}
