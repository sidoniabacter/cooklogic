import 'package:flutter/widgets.dart';

import 'app_localization.dart';
import 'my_memory_translation.dart';

/// Rebuilds a screen when the language or a cached translation changes.
///
/// Add this mixin to a screen's State. Screens that derive display state from
/// localized content can override [onLocalizationChanged] to recompute it.
mixin LocalizationRefreshMixin<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    AppLocalization.localeNotifier.addListener(_handleLocalizationChanged);
    MyMemoryTranslation.notifier.addListener(_handleLocalizationChanged);
  }

  @override
  void dispose() {
    AppLocalization.localeNotifier.removeListener(_handleLocalizationChanged);
    MyMemoryTranslation.notifier.removeListener(_handleLocalizationChanged);
    super.dispose();
  }

  void _handleLocalizationChanged() {
    if (!mounted) return;
    onLocalizationChanged();
    setState(() {});
  }

  /// Recomputes derived display state before the screen rebuilds.
  void onLocalizationChanged() {}
}
