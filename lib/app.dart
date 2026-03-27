import 'package:flutter/material.dart';

import 'features/bilgisayar/presentation/bilgisayar_list_page.dart';
import 'features/bilgisayar/services/bilgisayar_api_service.dart';

class BilgisayarApp extends StatelessWidget {
  const BilgisayarApp({super.key, this.serviceOverride});

  final BilgisayarApiService? serviceOverride;

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF0D5C63);

    return MaterialApp(
      title: 'Bilgisayar Islevleri',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
        scaffoldBackgroundColor: const Color(0xFFF3F7F7),
        cardTheme: const CardThemeData(
          elevation: 0,
          color: Colors.white,
          margin: EdgeInsets.zero,
        ),
      ),
      home: BilgisayarListPage(
        service: serviceOverride ?? BilgisayarApiService(),
      ),
    );
  }
}
