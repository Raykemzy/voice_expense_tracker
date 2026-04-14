import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'data/local/hive_data_source.dart';
import 'data/remote/supabase_data_source.dart';
import 'data/repositories/expense_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load Environment Variables
  await dotenv.load(fileName: '.env');

  // 2. Initialize Local DB (Hive)
  final localDataSource = HiveDataSource();
  await localDataSource.init();

  // 3. Initialize Remote DB (Supabase)
  final supabaseUrl = dotenv.env['SUPABASE_URL']!;
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY']!;

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  final supabaseClient = Supabase.instance.client;
  final remoteDataSource = SupabaseDataSource(
    supabase: supabaseClient,
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  // 4. Lock to portrait for mobile-first experience.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // 5. Warm status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0x00000000),
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  runApp(
    ProviderScope(
      overrides: [
        localDataSourceProvider.overrideWithValue(localDataSource),
        remoteDataSourceProvider.overrideWithValue(remoteDataSource),
      ],
      child: const VoiceExpenseApp(),
    ),
  );
}
