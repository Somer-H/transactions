import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:device_preview/device_preview.dart';
import 'shared/theme/theme.dart';
import 'shared/theme/util.dart';
import 'core/di/app_container.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/transactions/presentation/pages/transactions_page.dart';
import 'features/transactions/presentation/providers/transaction_provider.dart';
import 'features/categories/presentation/providers/category_provider.dart';
import 'features/categories/presentation/pages/categories_page.dart';

class App extends StatefulWidget {
  final AppContainer container;
  const App({super.key, required this.container});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().checkAuthStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    TextTheme textTheme = createTextTheme(context, "Roboto", "Roboto");
    MaterialTheme theme = MaterialTheme(textTheme);

    return MaterialApp(
      title: 'Transactions App',
      debugShowCheckedModeBanner: false,
      theme: theme.light(),
      darkTheme: theme.dark(),
      themeMode: ThemeMode.system,
      builder: DevicePreview.appBuilder,
      locale: DevicePreview.locale(context),
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.status == AuthStatus.loading ||
              auth.status == AuthStatus.initial) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (auth.currentUser != null) {
            final user = auth.currentUser!;
            final userName = user.name.isNotEmpty ? user.name : (user.username.isNotEmpty ? user.username : 'Sin Usuario');

            return TransactionsPage(
              userId: user.id!,
              userName: userName,
              categories: context.watch<CategoryProvider>().categories,
              onLogout: () async {
                await context.read<AuthProvider>().logout();
              },
              onNavigateToCategories: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoriesPage()));
              },
              onFetchData: () {
                if (user.id != null) {
                  context.read<TransactionProvider>().fetchTransactions(user.id!);
                  context.read<CategoryProvider>().fetchCategories(user.id!);
                }
              },
            );
          }
          return const LoginPage();
        },
      ),
    );
  }
}
