import 'package:android_app/pages/login_page.dart';
import 'package:android_app/providers/auth_provider.dart';
import 'package:android_app/providers/category_provider.dart';
import 'package:android_app/providers/expense_provider.dart';
import 'package:android_app/providers/wallet_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        // Nanti kalau ada WalletProvider atau TransactionProvider, tinggal tambahin di sini
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lolok tracker',
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
    );
  }
}

