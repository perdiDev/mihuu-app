import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/home_widget/domain/entities/home_widget_config.dart';
import 'package:mihuu/features/home_widget/domain/entities/pending_widget_transaction.dart';

void main() {
  group('HomeWidgetConfig', () {
    test('serializes and deserializes round-trip accurately', () {
      const original = HomeWidgetConfig(
        characterEnabled: true,
        character: HomeWidgetCharacter.moonCat,
        characterPosition: HomeWidgetCharacterPosition.bottomLeft,
        characterAnimated: false,
        characterOpacity: 0.75,
        widgetOpacity: 0.6,
        cornerRadius: 28.0,
        fontFamilyName: 'SpaceGrotesk',
        backgroundColorValue: 0xFF1E2238,
        textColorValue: 0xFFF4F1FF,
        accentColorValue: 0xFFEEC968,
        mode: HomeWidgetMode.quickExpense,
        primaryAction: HomeWidgetAction.quickLog1,
        secondaryAction: HomeWidgetAction.quickLog2,
        quickPreset1Label: 'Matcha',
        quickPreset1Amount: 22000,
        quickPreset2Label: 'Parkir',
        quickPreset2Amount: 5000,
        showIncomeExpenseRow: false,
        showBorder: false,
      );

      final restored = HomeWidgetConfig.fromJson(original.toJson());
      expect(restored, equals(original));
    });

    test('clamps opacity, corner radius, and minimum IDR amount safely', () {
      final clamped = HomeWidgetConfig.fromJson({
        'characterOpacity': 0.01,
        'widgetOpacity': 2.5,
        'cornerRadius': 99.0,
        'quickPreset1Amount': -500,
        'quickPreset2Amount': 0,
        'mode': 'unknown_mode',
        'character': 'unknown_char',
        'characterPosition': 'unknown_pos',
      });

      expect(clamped.characterOpacity, 0.2);
      expect(clamped.widgetOpacity, 1.0);
      expect(clamped.cornerRadius, 36.0);
      expect(clamped.quickPreset1Amount, 100);
      expect(clamped.quickPreset2Amount, 100);
      expect(clamped.mode, HomeWidgetMode.balanceSummary);
      expect(clamped.character, HomeWidgetCharacter.pastelCat);
      expect(clamped.characterPosition, HomeWidgetCharacterPosition.topRight);
    });
  });

  group('PendingWidgetTransaction', () {
    test('parses valid entry and rejects invalid/non-positive amounts', () {
      final valid = PendingWidgetTransaction.fromJson({
        'id': 'tx-1',
        'title': 'Kopi',
        'amount': 15000,
        'isIncome': false,
        'occurredAtUtc': 1700000000000,
      });
      expect(valid, isNotNull);
      expect(valid!.amount, 15000);
      expect(valid.title, 'Kopi');
      expect(valid.isIncome, false);

      expect(
        PendingWidgetTransaction.fromJson({
          'id': 'tx-2',
          'title': 'Invalid',
          'amount': 0,
        }),
        isNull,
      );
      expect(
        PendingWidgetTransaction.fromJson({
          'id': '',
          'title': 'Empty id',
          'amount': 5000,
        }),
        isNull,
      );
    });
  });
}
