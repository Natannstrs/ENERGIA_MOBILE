import 'package:flutter/material.dart';
import 'app/app.dart';
import 'services/storage_service.dart';

/// Entry point utama aplikasi ENERGIA
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi local storage SharedPreferences
  await StorageService.init();

  runApp(const EnergiaApp());
}
