import 'package:code_store_biometrics/code_store_biometrics.dart';
import 'package:code_store_core/code_store_core.dart';

import '../config/app_constants.dart';
import '../../features/storm/data/storm_desk_api_service.dart';

Future<void> setupDI() async {
  setupCoreDI(defaultBaseUrl: AppConstants.apiBaseUrl);
  setupBiometricsDI();

  if (!getIt.isRegistered<StormDeskApiService>()) {
    getIt.registerLazySingleton<StormDeskApiService>(
      () => StormDeskApiService(getIt<HttpServices>()),
    );
  }
}
