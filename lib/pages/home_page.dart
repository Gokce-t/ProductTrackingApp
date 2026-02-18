import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Login'den gelen argümanı al (yoksa 'Kullanıcı')
    final username =
        (ModalRoute.of(context)?.settings.arguments as String?) ?? 'Kullanıcı';

    return Scaffold(
      appBar: AppBar(title: const Text('Ana Sayfa')),
      body: Center(
        child: Text(
          'Hoş geldin, $username!',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}