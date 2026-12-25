import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/parsed_receipt.dart';
import '../../domain/repositories/receipt_scanner_repository.dart';
import '../providers/receipt_scanner_providers.dart';

/// Live receipt capture screen with embedded camera preview, hardware torch
/// toggle, paper alignment frame, and on-device OCR.
class ReceiptViewfinderScreen extends ConsumerStatefulWidget {
  const ReceiptViewfinderScreen({super.key});

  @override
  ConsumerState<ReceiptViewfinderScreen> createState() =>
      _ReceiptViewfinderScreenState();
}

class _ReceiptViewfinderScreenState
    extends ConsumerState<ReceiptViewfinderScreen> {
  CameraController? _cameraController;
  bool _initializingCamera = true;
  String? _cameraError;
  bool _flashEnabled = false;
  bool _scanning = false;
  String? _qualityWarning;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    setState(() {
      _initializingCamera = true;
      _cameraError = null;
    });

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() {
          _initializingCamera = false;
          _cameraError = isEn
              ? 'No camera available on this device.'
              : 'Tidak ada kamera yang tersedia di perangkat ini.';
        });
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      await _cameraController?.dispose();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _initializingCamera = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _initializingCamera = false;
        _cameraError = isEn
            ? 'Camera failed to load ($e). Make sure camera permission is enabled and try again.'
            : 'Kamera gagal dimuat ($e). Pastikan izin kamera aktif lalu coba lagi ya.';
      });
    }
  }

  Future<void> _toggleFlash() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;

    HapticFeedback.selectionClick();
    final nextEnabled = !_flashEnabled;
    try {
      await controller.setFlashMode(
        nextEnabled ? FlashMode.torch : FlashMode.off,
      );
      if (!mounted) return;
      setState(() => _flashEnabled = nextEnabled);
    } on Object {
      if (!mounted) return;
      showMihuuToast(
        context,
        isEn
            ? 'Flashlight is not available on this device.'
            : 'Senter tidak tersedia di perangkat ini.',
      );
    }
  }

  Future<void> _startScan() async {
    final controller = _cameraController;
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    if (_scanning || controller == null || !controller.value.isInitialized) {
      if (controller == null && !_initializingCamera) {
        await _initCamera();
      }
      return;
    }

    setState(() {
      _scanning = true;
      _qualityWarning = null;
    });

    try {
      final image = await controller.takePicture();
      if (_flashEnabled) {
        await controller.setFlashMode(FlashMode.off);
        if (mounted) setState(() => _flashEnabled = false);
      }

      final parsed = await ref
          .read(receiptScannerRepositoryProvider)
          .scanImageFile(image.path);
      if (!mounted) return;

      if ((parsed.totalAmount == null || parsed.totalAmount! <= 0) &&
          parsed.items.isEmpty) {
        setState(() {
          _scanning = false;
          _qualityWarning = isEn
              ? 'Receipt text is hard to read — the photo may be too dark or blurry. Try turning on the flashlight and retaking it.'
              : 'Teks struk kurang terbaca — foto mungkin terlalu gelap atau buram. Coba nyalakan Senter lalu foto ulang ya.';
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
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _qualityWarning = isEn
            ? 'Failed to capture receipt photo ($e). Make sure camera permission is enabled and try again.'
            : 'Gagal mengambil foto struk ($e). Pastikan izin kamera aktif lalu coba lagi ya.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isEn = ref.watch(userProfileProvider).language == AppLanguage.en;
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom + 20;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Scan Receipt' : 'Scan Struk',
            subtitle: isEn
                ? 'Align the receipt paper inside the frame'
                : 'Posisikan kertas struk di dalam bingkai',
            showBack: true,
            trailing: MihuuIconButton(
              icon: _flashEnabled ? LucideIcons.zap : LucideIcons.zapOff,
              tooltip: _flashEnabled
                  ? (isEn ? 'Turn off flash' : 'Matikan senter')
                  : (isEn ? 'Turn on flash' : 'Nyalakan senter'),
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
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(ds.cardRadius),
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
                          fit: StackFit.expand,
                          alignment: Alignment.center,
                          children: [
                            if (_cameraController != null &&
                                _cameraController!.value.isInitialized)
                              FittedBox(
                                fit: BoxFit.cover,
                                child: SizedBox(
                                  width: _cameraController!
                                          .value.previewSize?.height ??
                                      1,
                                  height: _cameraController!
                                          .value.previewSize?.width ??
                                      1,
                                  child: CameraPreview(_cameraController!),
                                ),
                              ),
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _ReceiptGuideFramePainter(
                                  frameColor: _flashEnabled
                                      ? const Color(0xFFFFD86B)
                                      : Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ),
                            if (_initializingCamera ||
                                _cameraError != null ||
                                _scanning)
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 42,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _scanning
                                            ? LucideIcons.scanLine
                                            : _cameraError != null
                                                ? LucideIcons.cameraOff
                                                : LucideIcons.camera,
                                        size: 38,
                                        color:
                                            Colors.white.withValues(alpha: 0.9),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        _scanning
                                            ? (isEn
                                                  ? 'Reading receipt text...'
                                                  : 'Membaca teks struk...')
                                            : _cameraError ??
                                                (isEn
                                                    ? 'Preparing camera...'
                                                    : 'Menyiapkan kamera...'),
                                        textAlign: TextAlign.center,
                                        style:
                                            theme.textTheme.bodyMedium?.copyWith(
                                          color: Colors.white
                                              .withValues(alpha: 0.92),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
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
                            isEn
                                ? 'Flatten paper creases so amounts and totals read accurately offline.'
                                : 'Ratakan lipatan kertas agar angka & total terbaca akurat offline.',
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
                        label: _flashEnabled
                            ? (isEn ? 'Flash On' : 'Senter On')
                            : (isEn ? 'Flash' : 'Senter'),
                        icon: _flashEnabled
                            ? LucideIcons.zap
                            : LucideIcons.zapOff,
                        variant: MihuuButtonVariant.secondary,
                        onPressed: _toggleFlash,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: MihuuButton(
                          label: _scanning
                              ? (isEn ? 'Processing...' : 'Memproses...')
                              : (isEn
                                    ? 'Capture Receipt'
                                    : 'Ambil Foto Struk'),
                          icon: LucideIcons.camera,
                          expand: true,
                          onPressed: _scanning ? null : _startScan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  MihuuButton(
                    label: isEn
                        ? 'Review Multiple Receipts (3–5 photos)'
                        : 'Tinjau Banyak Struk (3–5 foto)',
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
