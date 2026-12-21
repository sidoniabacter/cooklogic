import 'package:material_ui/material_ui.dart';

import '../models/ingredient.dart';
import '../utils/app_localization.dart';
import '../utils/content_localization.dart';

/// Bonul de cumpărături: lista ingredientelor lipsă, cu cantitățile lor,
/// afișată ca un bon de casă în ecranul de detaliu al rețetei.
///
/// Decorație pentru secțiunea Shopping List — nu schimbă datele, doar le
/// arată altfel decât chip-urile.
class ShoppingReceipt extends StatelessWidget {
  /// Titlul rețetei, gata de afișare (localizat de apelant); afișat sub
  /// antetul bonului, fără o a doua traducere.
  final String recipeTitle;

  /// Ingredientele lipsă, în ordinea din rețetă
  final List<Ingredient> missingIngredients;

  /// Cantitățile per ingredient (id -> text), cele fără cantitate rămân „—”
  final Map<String, String> quantities;

  const ShoppingReceipt({
    super.key,
    required this.recipeTitle,
    required this.missingIngredients,
    required this.quantities,
  });

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateLabel =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEF7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Zimțatura de sus: rând de cercuri mici
          _buildPerforation(),

          const SizedBox(height: 12),

          Text(
            'COOKLOGIC',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
              color: Colors.grey.shade800,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            recipeTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            dateLabel,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            '-' * 32,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'monospace', color: Colors.grey.shade500),
          ),

          const SizedBox(height: 8),

          // Lista de ingrediente, centrată ca un bloc îngust, ca textul
          // unui bon de casă real; numele rămân la stânga și cantitățile
          // la dreapta în interiorul blocului.
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  for (var i = 0; i < missingIngredients.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              '${i + 1}. ${trIngredientName(missingIngredients[i])}',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 13,
                                color: Colors.grey.shade900,
                              ),
                            ),
                          ),
                          Text(
                            // Cantitatea stocată rămâne neschimbată; doar
                            // șirul afișat e localizat (cantitate cunoscută
                            // sau unitate). Placeholder-ul '—' trece ca atare.
                            trQuantity(quantities[missingIngredients[i].id] ?? '—'),
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '-' * 32,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'monospace', color: Colors.grey.shade500),
          ),

          const SizedBox(height: 12),

          // Zimțatura de jos
          _buildPerforation(),

          const SizedBox(height: 10),

          Text(
            tr('{count} items · Thank you, come again!', {
              'count': missingIngredients.length,
            }),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  /// Un rând de cercuri mici care imită perforația bonului de casă
  Widget _buildPerforation() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        14,
        (index) => Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
