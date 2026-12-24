import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../services/error_log_service.dart';
import '../theme/widgets/mihuu_surface_card.dart';
import 'mihuu_ui.dart';

/// Displays a calm, recoverable error state without exposing raw error details.
///
/// Technical details are reported to Flutter and saved to [ErrorLogService]
/// so users can share them from Settings if needed.
class MihuuErrorState extends StatefulWidget {
  const MihuuErrorState({
    super.key,
    required this.message,
    required this.error,
    this.stackTrace,
    this.contextLabel,
    this.onRetry,
    this.retryLabel = 'Coba Lagi',
  });

  final String message;
  final Object error;
  final StackTrace? stackTrace;
  final String? contextLabel;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  State<MihuuErrorState> createState() => _MihuuErrorStateState();
}

class _MihuuErrorStateState extends State<MihuuErrorState> {
  @override
  void initState() {
    super.initState();
    _reportError();
  }

  @override
  void didUpdateWidget(covariant MihuuErrorState oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.error, widget.error)) {
      _reportError();
    }
  }

  void _reportError() {
    unawaited(
      ErrorLogService.instance.record(
        widget.error,
        widget.stackTrace,
        contextLabel: widget.contextLabel,
      ),
    );
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: widget.error,
        stack: widget.stackTrace,
        library: 'mihuu',
        context: widget.contextLabel == null
            ? null
            : ErrorDescription(widget.contextLabel!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: MihuuSurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.triangleAlert,
                  size: 22,
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Detail teknis disimpan otomatis di Pengaturan → Log Error.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
              if (widget.onRetry != null) ...[
                const SizedBox(height: 18),
                MihuuButton(
                  label: widget.retryLabel,
                  icon: LucideIcons.rotateCw,
                  height: 44,
                  onPressed: widget.onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
