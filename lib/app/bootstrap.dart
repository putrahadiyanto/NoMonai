import 'package:flutter/services.dart';

import 'theme/app_colors.dart';

Future<void> bootstrap() async {
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.canvas,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.surface,
      systemNavigationBarDividerColor: AppColors.mist,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
}
