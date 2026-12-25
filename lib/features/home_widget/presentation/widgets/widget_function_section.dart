import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/home_widget_config.dart';

class WidgetFunctionSection extends StatefulWidget {
  const WidgetFunctionSection({
    super.key,
    required this.config,
    required this.onChanged,
  });

  final HomeWidgetConfig config;
  final ValueChanged<HomeWidgetConfig> onChanged;

  @override
  State<WidgetFunctionSection> createState() => _WidgetFunctionSectionState();
}

class _WidgetFunctionSectionState extends State<WidgetFunctionSection> {
  late final TextEditingController _label1Ctrl;
  late final TextEditingController _amount1Ctrl;
  late final TextEditingController _label2Ctrl;
  late final TextEditingController _amount2Ctrl;

  @override
  void initState() {
    super.initState();
    _label1Ctrl = TextEditingController(text: widget.config.quickPreset1Label);
    _amount1Ctrl = TextEditingController(
      text: widget.config.quickPreset1Amount.toString(),
    );
    _label2Ctrl = TextEditingController(text: widget.config.quickPreset2Label);
    _amount2Ctrl = TextEditingController(
      text: widget.config.quickPreset2Amount.toString(),
    );
  }

  @override
  void dispose() {
    _label1Ctrl.dispose();
    _amount1Ctrl.dispose();
    _label2Ctrl.dispose();
    _amount2Ctrl.dispose();
    super.dispose();
  }

  int _parseAmount(String raw, int fallback) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    final parsed = int.tryParse(digits);
    if (parsed == null || parsed < 100) return fallback;
    return parsed;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final cfg = widget.config;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mode Widget',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        ...HomeWidgetMode.values.map((mode) {
          final selected = cfg.mode == mode;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => widget.onChanged(cfg.copyWith(mode: mode)),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ds.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? theme.colorScheme.primary : ds.cardBorder,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mode.displayName,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            mode.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        mode.interactiveBadge,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
        MihuuSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tombol Utama',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: HomeWidgetAction.values.map((action) {
                  return MihuuChip(
                    label: action.displayName,
                    selected: cfg.primaryAction == action,
                    onTap: () => widget.onChanged(
                      cfg.copyWith(primaryAction: action),
                    ),
                  );
                }).toList(growable: false),
              ),
              const SizedBox(height: 14),
              Text(
                'Tombol Kedua',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: HomeWidgetAction.values.map((action) {
                  return MihuuChip(
                    label: action.displayName,
                    selected: cfg.secondaryAction == action,
                    onTap: () => widget.onChanged(
                      cfg.copyWith(secondaryAction: action),
                    ),
                  );
                }).toList(growable: false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        MihuuSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Preset Catat Cepat (Tanpa Buka App)',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: MihuuTextField(
                      controller: _label1Ctrl,
                      label: 'Label #1',
                      hint: 'Misal: Kopi',
                      onChanged: (v) => widget.onChanged(
                        cfg.copyWith(quickPreset1Label: v),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: MihuuTextField(
                      controller: _amount1Ctrl,
                      label: 'Nominal #1',
                      hint: '15.000',
                      keyboardType: TextInputType.number,
                      inputFormatters: [RupiahInputFormatter()],
                      onChanged: (v) => widget.onChanged(
                        cfg.copyWith(
                          quickPreset1Amount:
                              _parseAmount(v, cfg.quickPreset1Amount),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: MihuuTextField(
                      controller: _label2Ctrl,
                      label: 'Label #2',
                      hint: 'Misal: Makan',
                      onChanged: (v) => widget.onChanged(
                        cfg.copyWith(quickPreset2Label: v),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: MihuuTextField(
                      controller: _amount2Ctrl,
                      label: 'Nominal #2',
                      hint: '25.000',
                      keyboardType: TextInputType.number,
                      inputFormatters: [RupiahInputFormatter()],
                      onChanged: (v) => widget.onChanged(
                        cfg.copyWith(
                          quickPreset2Amount:
                              _parseAmount(v, cfg.quickPreset2Amount),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tampilkan Baris Masuk & Keluar',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: cfg.showIncomeExpenseRow,
                    onChanged: (v) => widget.onChanged(
                      cfg.copyWith(showIncomeExpenseRow: v),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
