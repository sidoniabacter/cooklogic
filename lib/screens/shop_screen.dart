import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/game_theme.dart';
import '../utils/app_localization.dart';
import '../utils/localization_refresh.dart';
import '../utils/game_feedback.dart';
import '../utils/game_state.dart';
import '../widgets/arrow_key_scrolling.dart';

/// Magazinul de cosmetice: obiecte cumpărate cu monedele câștigate în joc.
///
/// Doar decorație — skinuri de frigider, pălării și stiluri de magnet;
/// nimic din magazin nu schimbă gameplay-ul sau culorile semantice.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<ShopScreen> createState() => _ShopScreenState();
}

/// Clasa _ShopScreenState ține lista cosmeticelor și reacțiile la cumpărare.
class _ShopScreenState extends State<ShopScreen> with ArrowKeyScrolling<ShopScreen>,
    LocalizationRefreshMixin<ShopScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  /// Inițializează starea widget-ului și resursele necesare.
  void initState() {
    super.initState();

    registerArrowKeyScrolling();

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowDown,
      _scrollController,
    );

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowUp,
      _scrollController,
    );
  }

  @override
  /// Eliberează resursele și ascultătorii folosiți de widget.
  void dispose() {
    unregisterArrowKeyScrolling();

    _scrollController.dispose();

    super.dispose();
  }

  /// Cumpără obiectul sau explică de ce nu se poate
  void _buy(ShopItem item) {
    GameFeedback.tap();
    if (GameState.purchaseItem(item.id)) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('{name} purchased!', {'name': tr(item.name)})),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          GameState.coins < item.price
              ? tr('Not enough coins — you need {count} more', {
                  'count': item.price - GameState.coins,
                })
              : tr('Already owned'),
        ),
        backgroundColor: GameTheme.orange500,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  /// Echipează sau dezechipează obiectul
  void _toggleEquip(ShopItem item) {
    GameFeedback.tap();
    setState(() {
      GameState.equipItem(item.id);
    });
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Cosmetic Shop'))),
      body: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: GameState.shopItems.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildBalanceCard();
          }
          return _buildItemCard(GameState.shopItems[index - 1]);
        },
      ),
    );
  }

  /// Soldul de monede, în capul listei
  Widget _buildBalanceCard() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: GameTheme.buttonGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: GameTheme.orange500.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.monetization_on,
              color: Colors.white,
              size: 28,
            ),

            const SizedBox(width: 10),

            Text(
              tr('Your coins'),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const Spacer(),

            ValueListenableBuilder<int>(
              valueListenable: GameState.coinsNotifier,
              builder: (context, coins, _) => Text(
                '$coins',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Cardul unui obiect: preț sau starea deținut/echipat
  Widget _buildItemCard(ShopItem item) {
    final owned = GameState.isItemPurchased(item.id);

    final isEquipped = switch (item.kind) {
      CosmeticKind.fridgeSkin => GameState.equippedFridgeSkinId == item.id,
      CosmeticKind.hat => GameState.equippedHatId == item.id,
      CosmeticKind.magnetStyle => GameState.equippedMagnetStyleId == item.id,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isEquipped ? GameTheme.orange400 : GameTheme.orange100,
            width: isEquipped ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Previzualizare: emoji pentru pălării, iconă pentru restul
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: GameTheme.orange50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: item.emoji != null
                    ? Text(item.emoji!, style: const TextStyle(fontSize: 24))
                    : Icon(item.icon, color: GameTheme.orange500, size: 26),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(item.name),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr(item.description),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            _buildAction(item, owned: owned, isEquipped: isEquipped),
          ],
        ),
      ),
    );
  }

  /// Butonul acțiunii: cumpărare, echipare sau starea echipat
  Widget _buildAction(ShopItem item, {required bool owned, required bool isEquipped}) {
    if (!owned) {
      return ElevatedButton.icon(
        onPressed: () => _buy(item),
        icon: const Icon(Icons.monetization_on, size: 16),
        label: Text('${item.price}'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      );
    }

    // Skinurile se schimbă între ele, nu se pot dezechipa
    final canUnequip = item.kind != CosmeticKind.fridgeSkin;

    if (isEquipped) {
      return OutlinedButton(
        onPressed: canUnequip ? () => _toggleEquip(item) : null,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        child: Text(tr(canUnequip ? 'Unequip' : 'In use')),
      );
    }

    return OutlinedButton(
      onPressed: () => _toggleEquip(item),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(tr('Equip')),
    );
  }
}
