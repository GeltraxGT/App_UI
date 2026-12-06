import 'package:flutter/material.dart';

import 'screens/cart_screen.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

void main() {
  runApp(const UniminuteApp());
}

class UniminuteApp extends StatelessWidget {
  const UniminuteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Uniminute',
      debugShowCheckedModeBanner: false,
      theme: uniminuteTheme(),
      home: Builder(
        builder: (context) => HomeScreen(
          onOpenTab: (tab) {
            if (tab == 'Cart') {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CartScreen(),
                ),
              );
              return;
            }
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ComingSoonScreen(tab: tab),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Temporary stand-in for tabs not built yet (Cart / Saved / Account).
/// Replaced screen by screen, one push at a time — no other placeholder
/// screens exist.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.tab});

  final String tab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tab)),
      body: Center(
        child: Text(
          '$tab arrives in the next push',
          style: AppText.body,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
