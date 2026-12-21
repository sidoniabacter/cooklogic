import 'package:flutter/widgets.dart';

import 'app_localization.dart';
import 'my_memory_translation.dart';

/// Reconstruiește un ecran când limba sau o traducere din cache se schimbă.
///
/// Adaugă acest mixin la State-ul unui ecran. Ecranele care derivă starea de
/// afișare din conținut localizat pot suprascrie [onLocalizationChanged] pentru
/// a o recalcula.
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

  /// Reacționează la schimbarea limbii sau a unei traduceri: apelează
  /// [onLocalizationChanged] și reconstruiește ecranul
  void _handleLocalizationChanged() {
    if (!mounted) return;
    onLocalizationChanged();
    setState(() {});
  }

  /// Recalculează starea de afișare derivată înainte de reconstrucția ecranului.
  void onLocalizationChanged() {}
}
