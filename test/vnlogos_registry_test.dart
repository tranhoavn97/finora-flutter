import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:finora/core/constants/vnlogos_registry.dart';
import 'package:finora/core/utils/formatters.dart';
import 'package:finora/core/widgets/bank_icon.dart';

void main() {
  group('vnlogos integration across FINORA Flutter', () {
    test('maps all 38 vnlogos banks to existing PNG assets', () {
      expect(VnLogosRegistry.bankAssetPaths.length, 38);
      for (final entry in VnLogosRegistry.bankAssetPaths.entries) {
        final resolved = BankIconRegistry.resolve(entry.key);
        expect(resolved.assetPath, entry.value,
            reason: 'Bank ${entry.key} should use icon-only vnlogos asset');
        expect(File(entry.value).existsSync(), isTrue,
            reason: 'Missing icon asset ${entry.value}');
        final wm = resolved.wordmarkAssetPath;
        expect(wm, isNotNull,
            reason: 'Bank ${entry.key} should expose a horizontal wordmark');
        expect(File(wm!).existsSync(), isTrue,
            reason: 'Missing wordmark asset $wm');
      }
      // E-wallets not in vnlogos retain valid assets
      expect(BankIconRegistry.resolve('momo').assetPath, 'assets/banks/momo.jpg');
    });

    test('ships all 179 vnlogos brands and 36 dishes with existing assets', () {
      expect(VnLogosRegistry.brands.length, 179);
      expect(VnLogosRegistry.dishes.length, 36);
      for (final b in VnLogosRegistry.brands) {
        expect(File(b.assetPath).existsSync(), isTrue,
            reason: 'Missing brand asset ${b.assetPath}');
      }
      for (final d in VnLogosRegistry.dishes) {
        expect(File(d.assetPath).existsSync(), isTrue,
            reason: 'Missing dish asset ${d.assetPath}');
      }
    });

    test('resolves brands, dishes, statements, and Web /vnlogos/ interop paths', () {
      expect(
        CategoryIconHelper.getAssetPath('brand-highlands'),
        'assets/vnlogos/brands/highlands.png',
      );
      expect(
        CategoryIconHelper.getAssetPath('brand-tiktok'),
        'assets/vnlogos/brands/tiktok-shop.png',
      );
      expect(
        CategoryIconHelper.getAssetPath('dish-pho-bo'),
        'assets/vnlogos/dishes/pho-bo.png',
      );
      expect(
        CategoryIconHelper.getAssetPath('/vnlogos/brands/winmart.png'),
        'assets/vnlogos/brands/winmart.png',
      );
      expect(
        VnLogosRegistry.matchBrandInText('POS GS25 HCM')?.vnId,
        'gs25',
      );
      expect(
        TransactionVisuals.iconFor('expense', 'utensils',
            merchantName: 'Highlands Coffee Q1'),
        'assets/vnlogos/brands/highlands.png',
      );
    });
  });
}
