import 'package:flutter/material.dart';

import 'ui/pages/splash_page.dart';
import 'ui/state/incoming_dispatch_store.dart';

void main() {
  IncomingDispatchStore.instance.startSimulation();
  runApp(const B4B4HospitalApp());
}

class B4B4HospitalApp extends StatelessWidget {
  const B4B4HospitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '삐4삐4 Emergency · 응급실 의료진용',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF123C8D),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFE9F0FF),
        useMaterial3: true,
      ),
      home: const SplashPage(),
    );
  }
}
