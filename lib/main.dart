import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:device_preview/device_preview.dart';
import 'core/di/app_container.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/transactions/presentation/providers/transaction_provider.dart';
import 'features/categories/presentation/providers/category_provider.dart';
import 'app.dart';

void main() {
  final container = AppContainer();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authRepository: container.authModule.authRepository,
            httpClient: container.httpClient,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TransactionProvider(
            repository: container.transactionModule.transactionRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CategoryProvider(
            repository: container.categoryModule.categoryRepository,
          ),
        ),
      ],
      child: DevicePreview(
        enabled: !kReleaseMode,
        builder: (context) => App(container: container),
      ),
    ),
  );
}
