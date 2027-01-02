import 'dart:io';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'mihuu_ui.dart';

/// Opens a full-screen Hero photo viewer with pinch-to-zoom and double-tap zoom.
Future<void> showReceiptZoomViewer(
  BuildContext context, {
  required String imagePath,
  required String heroTag,
  String? title,
  bool isEn = false,
}) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 210),
      pageBuilder: (_, _, _) => ReceiptZoomViewer(
        imagePath: imagePath,
        heroTag: heroTag,
        title: title,
        isEn: isEn,
      ),
      transitionsBuilder: (_, animation, _, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: child,
        );
      },
    ),
  );
}

class ReceiptZoomViewer extends StatefulWidget {
  const ReceiptZoomViewer({
    super.key,
    required this.imagePath,
    required this.heroTag,
    this.title,
    this.isEn = false,
  });

  final String imagePath;
  final String heroTag;
  final String? title;
  final bool isEn;

  @override
  State<ReceiptZoomViewer> createState() => _ReceiptZoomViewerState();
}

class _ReceiptZoomViewerState extends State<ReceiptZoomViewer>
    with SingleTickerProviderStateMixin {
  final _transformController = TransformationController();
  late final AnimationController _zoomAnimController;
  Animation<Matrix4>? _zoomAnimation;
  TapDownDetails? _doubleTapDetails;

  @override
  void initState() {
    super.initState();
    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        if (_zoomAnimation != null) {
          _transformController.value = _zoomAnimation!.value;
        }
      });
  }

  @override
  void dispose() {
    _zoomAnimController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    final currentScale = _transformController.value.getMaxScaleOnAxis();
    final Matrix4 target;
    if (currentScale > 1.2) {
      target = Matrix4.identity();
    } else {
      final pos = _doubleTapDetails?.localPosition ?? Offset.zero;
      const scale = 2.5;
      final dx = -pos.dx * (scale - 1);
      final dy = -pos.dy * (scale - 1);
      target = Matrix4.identity()
        ..setEntry(0, 3, dx)
        ..setEntry(1, 3, dy)
        ..setEntry(0, 0, scale)
        ..setEntry(1, 1, scale);
    }
    _zoomAnimation = Matrix4Tween(
      begin: _transformController.value,
      end: target,
    ).animate(
      CurvedAnimation(parent: _zoomAnimController, curve: Curves.easeOutCubic),
    );
    _zoomAnimController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.viewPaddingOf(context).top;
    final bottomPad = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onDoubleTapDown: (details) => _doubleTapDetails = details,
              onDoubleTap: _handleDoubleTap,
              child: InteractiveViewer(
                transformationController: _transformController,
                minScale: 1.0,
                maxScale: 5.0,
                child: Center(
                  child: Hero(
                    tag: widget.heroTag,
                    child: Image.file(
                      File(widget.imagePath),
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.imageOff,
                              color: Colors.white54,
                              size: 42,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              widget.isEn
                                  ? 'Receipt photo not found'
                                  : 'Foto struk tidak ditemukan',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: topPad + 10,
            left: 16,
            right: 16,
            child: Row(
              children: [
                if (widget.title != null && widget.title!.isNotEmpty)
                  Expanded(
                    child: Text(
                      widget.title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                MihuuIconButton(
                  icon: LucideIcons.x,
                  tooltip: widget.isEn ? 'Close' : 'Tutup',
                  size: 40,
                  iconSize: 20,
                  color: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  bordered: false,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: bottomPad + 20,
            left: 24,
            right: 24,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  widget.isEn
                      ? 'Pinch or double-tap to zoom'
                      : 'Cubit atau ketuk dua kali untuk memperbesar',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
