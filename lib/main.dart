import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/product_provider.dart';
import 'providers/cart_provider.dart';
import 'screens/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Definisi Warna Pastel
    const primaryPastel = Color(0xFF80DEEA); // Soft Teal
    const textDark = Color(0xFF455A64); // Blue Grey
    const bgPastel = Color(0xFFF7F9FC); // Creamy White

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Kasa',
        theme: ThemeData(
          useMaterial3: true, // Ini akan membuat Dialog otomatis rounded
          brightness: Brightness.light,
          scaffoldBackgroundColor: bgPastel,
          primaryColor: primaryPastel,

          // 1. Font Global (Poppins)
          textTheme: GoogleFonts.poppinsTextTheme(
            Theme.of(context).textTheme,
          ).apply(bodyColor: textDark, displayColor: textDark),

          // 2. AppBar Theme
          appBarTheme: AppBarTheme(
            backgroundColor: bgPastel,
            elevation: 0,
            centerTitle: false,
            iconTheme: const IconThemeData(color: textDark),
            titleTextStyle: GoogleFonts.poppins(
              color: textDark,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          // 3. Tombol Theme
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryPastel,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),

          // 4. Input Text Theme
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: primaryPastel, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),
        ),
        home: const HomePage(),
      ),
    );
  }
}
