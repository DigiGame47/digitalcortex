import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'pages/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const DigitalCortexCRM());
}

class DigitalCortexCRM extends StatelessWidget {
  const DigitalCortexCRM({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Digital Cortex CRM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2F7BFF),
        fontFamily: 'Roboto',
      ),
      home: const AuthGate(),
    );
  }
}
