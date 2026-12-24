import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/core/widgets/mihuu_error_state.dart';

void main() {
  testWidgets(
    'MihuuErrorState reports error without exposing raw details and retries',
    (tester) async {
      FlutterErrorDetails? reported;
      final originalOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        reported = details;
      };
      addTearDown(() => FlutterError.onError = originalOnError);

      var retryCount = 0;
      final testError = StateError('db_schema_mismatch');

      await tester.pumpWidget(
        MaterialApp(
          theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
          home: Scaffold(
            body: MihuuErrorState(
              message: 'Ringkasan belum bisa dimuat.',
              error: testError,
              contextLabel: 'while loading dashboard summary',
              onRetry: () => retryCount++,
            ),
          ),
        ),
      );

      expect(reported, isNotNull);
      expect(reported!.exception, same(testError));
      expect(find.text('Ringkasan belum bisa dimuat.'), findsOneWidget);
      expect(
        find.text('Detail teknis disimpan otomatis di Pengaturan → Log Error.'),
        findsOneWidget,
      );
      expect(find.textContaining('db_schema_mismatch'), findsNothing);
      expect(find.text('Lihat detail error'), findsNothing);
      expect(find.text('Sembunyikan detail'), findsNothing);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pump();
      expect(retryCount, 1);
    },
  );
}
