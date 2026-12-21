import 'package:material_ui/material_ui.dart';

import '../utils/app_localization.dart';

/// Selector compact RO/EN pentru app bar-uri și alte controale de antet.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLocalization.localeNotifier,
      builder: (context, locale, _) {
        return Tooltip(
          message: tr('Select language'),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              key: const Key('language-selector'),
              value: locale,
              items: const <DropdownMenuItem<String>>[
                DropdownMenuItem<String>(
                  value: englishLocale,
                  child: Text('EN'),
                ),
                DropdownMenuItem<String>(
                  value: romanianLocale,
                  child: Text('RO'),
                ),
              ],
              onChanged: (String? value) {
                if (value != null) {
                  AppLocalization.setLocale(value);
                }
              },
            ),
          ),
        );
      },
    );
  }
}
