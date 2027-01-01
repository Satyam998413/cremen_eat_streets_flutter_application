import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'core/config/app_config.dart';
import 'core/services/ad_manager_service.dart';
import 'core/services/firebase_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/presentation/auth_cubit.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/cart/presentation/cart_cubit.dart';
import 'features/catalog/presentation/catalog_cubit.dart';
import 'features/catalog/presentation/home_shell.dart';
import 'features/orders/presentation/orders_cubit.dart';
import 'features/profile/presentation/profile_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await sb.Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey, // ignore: deprecated_member_use
  );

  await FirebaseService.instance.init();
  await AdManagerService.instance.init();

  runApp(const CremenKartApp());
}

class CremenKartApp extends StatelessWidget {
  const CremenKartApp({super.key});

  @override
  Widget build(BuildContext context) {
    final observer = FirebaseService.instance.navigatorObserver;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()..loadTheme()),
        BlocProvider(create: (_) => ProfileCubit()..loadProfile()),
        BlocProvider(create: (_) => AuthCubit()..checkSession()),
        BlocProvider(create: (_) => CatalogCubit()..loadCatalog()),
        BlocProvider(create: (_) => CartCubit()..loadCart()),
        BlocProvider(create: (_) => OrdersCubit()..loadMyOrders()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'CremenKart',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            navigatorObservers: observer != null ? [observer] : const [],
            home: BlocConsumer<AuthCubit, AuthState>(
              listener: (context, state) {
                if (state is AuthAuthenticated && !state.user.isGuest) {
                  context.read<OrdersCubit>().loadMyOrders();
                }
              },
              builder: (context, state) {
                if (state is AuthInitial || state is AuthLoading) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                if (state is AuthAuthenticated) {
                  return const HomeShell();
                }
                return const LoginScreen();
              },
            ),
          );
        },
      ),
    );
  }
}
