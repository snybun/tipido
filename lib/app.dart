import 'package:flutter/material.dart';

class TipidoApp extends StatelessWidget {
  const TipidoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Tipido',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Text('Tipido'),
        ),
      ),
    );
  }
}
