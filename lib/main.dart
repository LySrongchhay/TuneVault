import 'package:flutter/material.dart';
import 'package:tune_vault/ui/screens/home_shell.dart';

void main() {
  runApp(const TuneVaultApp());
}

class TuneVaultApp extends StatelessWidget {
  const TuneVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeShell(),
    );
  }
}
