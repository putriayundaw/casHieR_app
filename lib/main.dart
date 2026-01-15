import 'package:flutter/material.dart';
import 'package:cashier_app/screen/splash_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart'; // Ganti package untuk format tanggal

import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi GetStorage untuk caching
  await GetStorage.init();

  // Inisialisasi format tanggal untuk 'id_ID' (Indonesia)
  await initializeDateFormatting('id_ID', null);

  await Supabase.initialize(
    url: 'https://ijavurhbjsoipdqtwydm.supabase.co',
    anonKey: 'sb_publishable_GW8_Bc8lMfQDpozWNav6zA_ukN8XPC0',
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const GetMaterialApp(
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
