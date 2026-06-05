import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../../../categories/domain/entities/category.dart';
import 'transaction_form_page.dart';

class TransactionsPage extends StatefulWidget {
  final int userId;
  final String userName;
  final List<Category> categories;
  final VoidCallback onLogout;
  final VoidCallback onNavigateToCategories;
  final VoidCallback onFetchData;

  const TransactionsPage({
    super.key,
    required this.userId,
    required this.userName,
    required this.categories,
    required this.onLogout,
    required this.onNavigateToCategories,
    required this.onFetchData,
  });

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onFetchData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 220.0,
              floating: false,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                title: Text(
                  'Mis Transacciones',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.4),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 60,
                      left: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hola, ${widget.userName}', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                          const SizedBox(height: 8),
                          const Text('Balance Total', style: TextStyle(color: Colors.white, fontSize: 14)),
                          Text('\$ ${provider.transactions.fold(0.0, (num sum, tx) => sum + tx.amount).toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.category_outlined, color: Colors.white),
                  tooltip: 'Mis Categorías',
                  onPressed: widget.onNavigateToCategories,
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: widget.onLogout,
                )
              ],
            ),
            switch (provider.status) {
              TransactionStatus.loading => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              TransactionStatus.error => SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                      const SizedBox(height: 16),
                      Text(provider.errorMessage ?? 'Error al cargar', style: const TextStyle(color: Colors.white)),
                      ElevatedButton(
                        onPressed: widget.onFetchData,
                        child: const Text('Reintentar'),
                      )
                    ],
                  ),
                ),
              ),
              _ => provider.transactions.isEmpty
                  ? const SliverFillRemaining(
                      child: Center(
                        child: Text('No hay transacciones aún.', style: TextStyle(color: Colors.white70)),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final tx = provider.transactions[index];
                            return Hero(
                              tag: 'tx_${tx.id}',
                              child: Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                  leading: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: tx.amount < 0 ? Colors.redAccent.withValues(alpha: 0.2) : Colors.greenAccent.withValues(alpha: 0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      tx.amount < 0 ? Icons.arrow_downward : Icons.arrow_upward,
                                      color: tx.amount < 0 ? Colors.redAccent : Colors.greenAccent,
                                    ),
                                  ),
                                  title: Text(tx.description, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  subtitle: Text(tx.date, style: const TextStyle(color: Colors.white54)),
                                  trailing: Text(
                                    '\$${tx.amount.abs().toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: tx.amount < 0 ? Colors.redAccent : Colors.greenAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionFormPage(
                                      transaction: tx,
                                      userId: widget.userId,
                                      categories: widget.categories,
                                    )));
                                  },
                                ),
                              ),
                            );
                          },
                          childCount: provider.transactions.length,
                        ),
                      ),
                    )
            }
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionFormPage(
            userId: widget.userId,
            categories: widget.categories,
          )));
        },
      ),
    );
  }
}

