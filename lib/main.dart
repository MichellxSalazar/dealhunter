import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:dealhunter/app/dealhunter_app.dart';
import 'package:dealhunter/core/storage/secure_local_storage.dart';
import 'package:dealhunter/core/theme/theme_view_model.dart';
import 'package:dealhunter/features/auth/data/auth_remote_service.dart';
import 'package:dealhunter/features/auth/data/auth_repository_impl.dart';
import 'package:dealhunter/features/auth/domain/auth_repository.dart';
import 'package:dealhunter/features/auth/presentation/auth_view_model.dart';
import 'package:dealhunter/features/categories/data/categories_remote_service.dart';
import 'package:dealhunter/features/categories/data/categories_repository_impl.dart';
import 'package:dealhunter/features/categories/domain/categories_repository.dart';
import 'package:dealhunter/features/categories/presentation/categories_view_model.dart';
import 'package:dealhunter/features/deals/data/deals_remote_service.dart';
import 'package:dealhunter/features/deals/data/deals_repository_impl.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';
import 'package:dealhunter/features/deals/domain/get_active_deals_use_case.dart';
import 'package:dealhunter/features/deals/domain/publish_deal_use_case.dart';
import 'package:dealhunter/features/deals/presentation/deal_detail_view_model.dart';
import 'package:dealhunter/features/deals/presentation/deal_manage_view_model.dart';
import 'package:dealhunter/features/deals/presentation/deals_view_model.dart';
import 'package:dealhunter/features/deals/presentation/my_deals_view_model.dart';
import 'package:dealhunter/features/stores/data/stores_remote_service.dart';
import 'package:dealhunter/features/stores/data/stores_repository_impl.dart';
import 'package:dealhunter/features/stores/domain/stores_repository.dart';
import 'package:dealhunter/features/stores/presentation/stores_view_model.dart';

// Se pasan al ejecutar: flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (_supabaseUrl.isEmpty || _supabaseAnonKey.isEmpty) {
    runApp(const _MissingConfigApp());
    return;
  }

  await Supabase.initialize(
    url: _supabaseUrl,
    publishableKey: _supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(
      localStorage: SecureLocalStorage(),
      pkceAsyncStorage: SecurePkceStorage(),
    ),
  );
  final client = Supabase.instance.client;

  // Repositorios (la capa de presentacion solo conoce las clases abstractas).
  final AuthRepository authRepository = AuthRepositoryImpl(
    AuthRemoteService(client),
  );
  final StoresRepository storesRepository = StoresRepositoryImpl(
    StoresRemoteService(client),
  );
  final CategoriesRepository categoriesRepository = CategoriesRepositoryImpl(
    CategoriesRemoteService(client),
  );
  final DealsRepository dealsRepository = DealsRepositoryImpl(
    DealsRemoteService(client),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>(
          create: (_) => ThemeViewModel()..load(),
        ),
        ChangeNotifierProvider<AuthViewModel>(
          create: (_) => AuthViewModel(authRepository),
        ),
        ChangeNotifierProvider<StoresViewModel>(
          create: (_) => StoresViewModel(storesRepository),
        ),
        ChangeNotifierProvider<CategoriesViewModel>(
          create: (_) => CategoriesViewModel(categoriesRepository),
        ),
        ChangeNotifierProvider<DealsViewModel>(
          create: (_) => DealsViewModel(GetActiveDealsUseCase(dealsRepository)),
        ),
        ChangeNotifierProvider<DealDetailViewModel>(
          create: (_) => DealDetailViewModel(dealsRepository),
        ),
        ChangeNotifierProvider<DealManageViewModel>(
          create: (_) =>
              DealManageViewModel(dealsRepository, const PublishDealUseCase()),
        ),
        ChangeNotifierProvider<MyDealsViewModel>(
          create: (_) => MyDealsViewModel(dealsRepository),
        ),
      ],
      child: const DealHunterApp(),
    ),
  );
}

class _MissingConfigApp extends StatelessWidget {
  const _MissingConfigApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Faltan SUPABASE_URL y SUPABASE_ANON_KEY.\n'
              'Ejecuta con --dart-define (ver README).',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
