import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:transactions/app.dart';
import 'package:transactions/core/di/app_container.dart';
import 'package:transactions/features/auth/presentation/providers/auth_provider.dart';
import 'package:transactions/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:transactions/features/categories/presentation/providers/category_provider.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    final container = AppContainer();

    // Build our app and trigger a frame.
    await tester.pumpWidget(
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
        child: App(container: container),
      ),
    );

    expect(find.byType(App), findsOneWidget);
  });
}
