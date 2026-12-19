import 'package:code_store_biometrics/code_store_biometrics.dart';
import 'package:code_store_core/code_store_core.dart';
import 'package:code_store_theme/code_store_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/config/app_constants.dart';
import 'core/di/injection.dart';
import 'core/theme/storm_desk_theme.dart';
import 'features/storm/cubit/storm_desk_cubit.dart';
import 'features/storm/data/storm_desk_api_service.dart';
import 'features/storm/screens/storm_desk_home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('Info: .env not loaded ($e); using default Cloud Run URL.');
  }
  await setupDI();

  runApp(
    ThemeWrapper(
      availableThemes: StormDeskTheme.themes,
      initialThemeId: StormDeskTheme.light.id,
      child: BlocProvider(
        create: (_) =>
            StormDeskCubit(getIt<StormDeskApiService>())..initialize(),
        child: const StormDeskApp(),
      ),
    ),
  );
}

class StormDeskApp extends StatelessWidget {
  const StormDeskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        return MaterialApp(
          title: AppConstants.appTitle,
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: scaffoldMessengerKey,
          theme: themeState.themeData,
          darkTheme: StormDeskTheme.dark.themeData,
          themeMode: themeState.themeMode,
          themeAnimationCurve: Curves.easeInOut,
          themeAnimationDuration: const Duration(milliseconds: 300),
          home: const BiometricLockGate(
            promptReason:
                'Authenticate with Face ID or Fingerprint to access Storm Desk',
            child: StormDeskHomeScreen(),
          ),
        );
      },
    );
  }
}
