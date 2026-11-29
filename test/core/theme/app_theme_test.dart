import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucstgo_showcase_flutter_app/core/config/showcase_config.dart';
import 'package:ucstgo_showcase_flutter_app/core/theme/app_colors.dart';
import 'package:ucstgo_showcase_flutter_app/core/theme/app_theme.dart';

void main() {
  test(
    'AppTheme.dark configures daylight bento scaffold and studio accents',
    () {
      final theme = AppTheme.dark;
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, AppColors.canvas);
      expect(theme.colorScheme.primary, AppColors.royalCobalt);
      expect(theme.colorScheme.secondary, AppColors.emeraldPop);
    },
  );

  test('ShowcaseConfig defines valid default university image URL', () {
    expect(ShowcaseConfig.universityImageUrl, startsWith('https://'));
    expect(ShowcaseConfig.hasRemoteWebhook, isFalse);
  });
}
