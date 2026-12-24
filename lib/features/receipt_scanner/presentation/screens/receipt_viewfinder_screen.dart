import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/parsed_receipt.dart';
import '../../domain/repositories/receipt_scanner_repository.dart';
import '../providers/receipt_scanner_providers.dart';

/// Smart receipt capture guide screen with one-tap Flash toggle,
/// paper alignment frame, and lighting/sharpness warnings before OCR.
class ReceiptViewfinderScreen extends ConsumerStatefulWidget {
  const ReceiptViewfinderScreen({super.key});

  @override
  ConsumerState<ReceiptViewfinderScreen> createState() =>
      _ReceiptViewfinderScreenState();
}

class _ReceiptViewfinderScreenState
    extends ConsumerState<ReceiptViewfinderScreen> {
  bool _flashEnabled = false;
  bool _scanning = false;
  String? _qualityWarning;

  void _toggleFlash() {
    HapticFeedback.selectionClick();
    setState(() => _flashEnabled = !_flashEnabled);
    showMihuuToast(
      context,
      _flashEnabled
          ? 'Mode Senter aktif — arahkan ke struk di tempat terang.'
          : 'Mode Senter dimatikan.',
    );
  }

  Future<void> _startScan() async {
    if (_scanning) return;
    setState(() {
      _scanning = true;
      _qualityWarning = null;
    });

    try {
      final parsed =
          await ref.read(receiptScannerRepositoryProvider).scanReceipt();
      if (!mounted) return;
      if (parsed == null) {
        setState(() => _scanning = false);
        return;
      }

      if ((parsed.totalAmount == null || parsed.totalAmount! <= 0) &&
          parsed.items.isEmpty) {
        setState(() {
          _scanning = false;
          _qualityWarning =
              'Teks struk kurang terbaca — foto mungkin terlalu gelap atau buram. Coba nyalakan Senter lalu foto ulang ya.';
        });
        return;
      }

      Navigator.of(context).pop<ParsedReceipt>(parsed);
    } on ReceiptScanFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _qualityWarning = e.message;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _qualityWarning =
            'Pemindai belum bisa memproses struk ini. Coba ulangi dengan pencahayaan lebih terang.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom + 20;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: 'Scan Struk',
            subtitle: 'Posisikan kertas struk di dalam bingkai',
            showBack: true,
            trailing: MihuuIconButton(
              icon: _flashEnabled ? LucideIcons.zap : LucideIcons.zapOff,
              tooltip: _flashEnabled ? 'Matikan senter' : 'Nyalakan senter',
              size: 40,
              iconSize: 18,
              color: _flashEnabled
                  ? const Color(0xFFD99A1E)
                  : theme.colorScheme.onSurface,
              onPressed: _toggleFlash,
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPadding),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF141519),
                        borderRadius: BorderRadius.circular(ds.cardRadius),
                        border: Border.all(
                          color: _flashEnabled
                              ? const Color(0xFFD99A1E).withValues(alpha: 0.7)
                              : ds.cardBorder.withValues(alpha: 0.5),
                          width: _flashEnabled ? 1.8 : ds.borderWidth,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _ReceiptGuideFramePainter(
                                frameColor: _flashEnabled
                                    ? const Color(0xFFFFD86B)
                                    : Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 42),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _scanning
                                      ? LucideIcons.scanLine
                                      : LucideIcons.receipt,
                                  size: 38,
                                  color: Colors.white.withValues(alpha: 0.82),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _scanning
                                      ? 'Membaca teks struk...'
                                      : 'Sejajarkan tepi kertas struk\ndalam bingkai ini',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _flashEnabled
                                      ? 'Senter siap membantu di kafe remang'
                                      : 'Ketuk ikon Senter di kanan atas jika cahaya redup',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: _flashEnabled
                                        ? const Color(0xFFFFD86B)
                                        : Colors.white.withValues(alpha: 0.65),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_qualityWarning != null) ...[
                    const SizedBox(height: 12),
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.triangleAlert,
                            size: 18,
                            color: Color(0xFFD9822B),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _qualityWarning!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.lightbulb,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tips: Ratakan lipatan kertas agar angka & total terbaca akurat offline.',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      MihuuButton(
                        label: _flashEnabled ? 'Senter On' : 'Senter',
                        icon: _flashEnabled
                            ? LucideIcons.zap
                            : LucideIcons.zapOff,
                        variant: MihuuButtonVariant.secondary,
                        onPressed: _toggleFlash,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: MihuuButton(
                          label: _scanning ? 'Memproses...' : 'Ambil Foto Struk',
                          icon: LucideIcons.camera,
                          expand: true,
                          onPressed: _scanning ? null : _startScan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  MihuuButton(
                    label: 'Tinjau Banyak Struk (3–5 foto)',
                    icon: LucideIcons.layers,
                    variant: MihuuButtonVariant.ghost,
                    expand: true,
                    onPressed: _scanning
                        ? null
                        : () => context.push('/scan-struk-banyak'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptGuideFramePainter extends CustomPainter {
  const _ReceiptGuideFramePainter({required this.frameColor});

  final Color frameColor;

  @override
  void paint(Canvas canvas, Size size) {
    final insetX = size.width * 0.12;
    final insetY = size.height * 0.1;
    final rect = Rect.fromLTRB(
      insetX,
      insetY,
      size.width - insetX,
      size.height - insetY,
    );

    final borderPaint = Paint()
      ..color = frameColor.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(14)),
      borderPaint,
    );

    final cornerPaint = Paint()
      ..color = frameColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    const len = 28.0;
    // Top-left
    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(len, 0), cornerPaint);
    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(0, len), cornerPaint);
    // Top-right
    canvas.drawLine(rect.topRight, rect.topRight + const Offset(-len, 0), cornerPaint);
    canvas.drawLine(rect.topRight, rect.topRight + const Offset(0, len), cornerPaint);
    // Bottom-left
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + const Offset(len, 0), cornerPaint);
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + const Offset(0, -len), cornerPaint);
    // Bottom-right
    canvas.drawLine(rect.bottomRight, rect.bottomRight + const Offset(-len, 0), cornerPaint);
    canvas.drawLine(rect.bottomRight, rect.bottomRight + const Offset(0, -len), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant _ReceiptGuideFramePainter oldDelegate) {
    return oldDelegate.frameColor != frameColor;
  }
}
