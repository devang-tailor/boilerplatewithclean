import 'package:flutter/material.dart';

import 'core/di/injection_container.dart';
import 'features/products/presentation/pages/products_page.dart';

/// [setupInjection] must run before [runApp] — every widget below the root
/// resolves its dependencies from the service locator (`sl`) it populates,
/// starting with `ProductsPage`'s `BlocProvider`.
void main() {
  setupInjection();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seedColor = Colors.indigo;
    return MaterialApp(
      title: 'Products',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: seedColor, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const ProductsPage(),
    );
  }
}
