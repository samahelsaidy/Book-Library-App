import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/auth_provider.dart';
import 'router.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Who was logged in when the app was closed? (null = nobody)
  final savedUser = await loadSavedSession();

  runApp(
    ProviderScope(
      overrides: [initialUserProvider.overrideWithValue(savedUser)],
      child: const BookLibraryApp(),
    ),
  );
}

class BookLibraryApp extends ConsumerWidget {
  const BookLibraryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Book Library App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
