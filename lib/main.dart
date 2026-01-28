import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:insurance_claim_system/providers/claim_provider.dart';
import 'package:insurance_claim_system/screens/dashboard_screen.dart';

void main() {
  runApp(const InsuranceClaimApp());
}

class InsuranceClaimApp extends StatelessWidget {
  const InsuranceClaimApp({super.key});

  @override
  Widget build(BuildContext context) {
    var themeData2 = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0055D4),
        primary: const Color(0xFF0055D4),
        secondary: const Color(0xFF00BFA5),
        surface: Colors.white,
      ),
      textTheme: GoogleFonts.outfitTextTheme(),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Color(0xFF0055D4),
        foregroundColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
    var themeData = themeData2;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ClaimProvider()),
      ],
      child: MaterialApp(
        title: 'Insurance Claim System',
        debugShowCheckedModeBanner: false,
        theme: themeData,
        home: const DashboardScreen(),
      ),
    );
  }
}
