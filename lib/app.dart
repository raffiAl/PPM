import 'package:flutter/material.dart';

import 'ui/shell/app_shell.dart';

/// Widget akar aplikasi Kebun Rumah.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kebun Rumah',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2E7D32),
      ),
      debugShowCheckedModeBanner: false,
      home: const AppShell(),
    );
  }
}
