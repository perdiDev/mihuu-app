import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/promo_calculator.dart';

class PromoCalculatorScreen extends ConsumerStatefulWidget {
  const PromoCalculatorScreen({super.key});

  @override
  ConsumerState<PromoCalculatorScreen> createState() =>
      _PromoCalculatorScreenState();
}

class _PromoCalculatorScreenState extends ConsumerState<PromoCalculatorScreen> {
  int _tabIndex = 0;

  // Promo fields
  final _priceCtrl = TextEditingController(text: '100000');
  final _p1Ctrl = TextEditingController(text: '20');
  final _p2Ctrl = TextEditingController(text: '10');
  final _flatCtrl = TextEditingController(text: '15000');

  // Unit price fields
  final _priceACtrl = TextEditingController(text: '18000');
  final _sizeACtrl = TextEditingController(text: '250');
  final _priceBCtrl = TextEditingController(text: '32000');
  final _sizeBCtrl = TextEditingController(text: '500');

  @override
  void dispose() {
    _priceCtrl.dispose();
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _flatCtrl.dispose();
    _priceACtrl.dispose();
    _sizeACtrl.dispose();
    _priceBCtrl.dispose();
    _sizeBCtrl.dispose();
    super.dispose();
  }

  int _parseInt(TextEditingController c) =>
      int.tryParse(c.text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn
                ? 'Promo & Unit Price Check'
                : 'Cek Promo & Harga Satuan',
            subtitle: isEn
                ? 'Compare discounts & package sizes before paying'
                : 'Bandingkan diskon & isi kemasan sebelum bayar',
            showBack: true,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: MihuuChip(
                    label: isEn ? 'Compare Promo' : 'Banding Promo',
                    selected: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MihuuChip(
                    label: isEn ? 'Unit Price' : 'Harga Satuan',
                    selected: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
              children: [
                if (_tabIndex == 0)
                  _buildPromoTab(context, isEn)
                else
                  _buildUnitTab(context, isEn),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoTab(BuildContext context, bool isEn) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final price = _parseInt(_priceCtrl);
    final p1 = _parseInt(_p1Ctrl);
    final p2 = _parseInt(_p2Ctrl);
    final flat = _parseInt(_flatCtrl);

    final promoA = PromoCalculator.calculateStacked(
      originalPrice: price,
      firstPercent: p1,
      secondPercent: p2,
    );
    final promoB = PromoCalculator.calculateStacked(
      originalPrice: price,
      flatDiscount: flat,
    );
    final aBetter = promoA.finalPrice < promoB.finalPrice;
    final bBetter = promoB.finalPrice < promoA.finalPrice;
    final diff = (promoA.finalPrice - promoB.finalPrice).abs();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MihuuTextField(
          controller: _priceCtrl,
          label: isEn ? 'Original price (Rp)' : 'Harga awal barang (Rp)',
          textCapitalization: TextCapitalization.none,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: MihuuTextField(
                controller: _p1Ctrl,
                label: isEn ? 'Promo A: Discount 1 (%)' : 'Promo A: Diskon 1 (%)',
                textCapitalization: TextCapitalization.none,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MihuuTextField(
                controller: _p2Ctrl,
                label: isEn ? 'Discount 2 (%)' : 'Diskon 2 (%)',
                textCapitalization: TextCapitalization.none,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        MihuuTextField(
          controller: _flatCtrl,
          label: isEn
              ? 'Promo B: Flat discount (Rp)'
              : 'Promo B: Potongan langsung (Rp)',
          textCapitalization: TextCapitalization.none,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 18),
        MihuuSurfaceCard(
          padding: const EdgeInsets.all(16),
          borderColor: aBetter ? ds.incomeColor.withValues(alpha: 0.6) : null,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Promo A ($p1% + $p2%)',
                      style: theme.textTheme.labelMedium,
                    ),
                    Text(
                      CurrencyFormatter.format(promoA.finalPrice),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      isEn
                          ? 'Save ${CurrencyFormatter.format(promoA.totalDiscount)}'
                          : 'Hemat ${CurrencyFormatter.format(promoA.totalDiscount)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (aBetter)
                Icon(LucideIcons.trophy, color: ds.incomeColor, size: 22),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MihuuSurfaceCard(
          padding: const EdgeInsets.all(16),
          borderColor: bBetter ? ds.incomeColor.withValues(alpha: 0.6) : null,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn
                          ? 'Promo B (Off ${CurrencyFormatter.format(flat)})'
                          : 'Promo B (Potongan ${CurrencyFormatter.format(flat)})',
                      style: theme.textTheme.labelMedium,
                    ),
                    Text(
                      CurrencyFormatter.format(promoB.finalPrice),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      isEn
                          ? 'Save ${CurrencyFormatter.format(promoB.totalDiscount)}'
                          : 'Hemat ${CurrencyFormatter.format(promoB.totalDiscount)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (bBetter)
                Icon(LucideIcons.trophy, color: ds.incomeColor, size: 22),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          isEn
              ? (aBetter
                  ? 'Promo A saves ${CurrencyFormatter.format(diff)} more!'
                  : bBetter
                      ? 'Promo B saves ${CurrencyFormatter.format(diff)} more!'
                      : 'Both give the same final price.')
              : (aBetter
                  ? 'Promo A lebih hemat ${CurrencyFormatter.format(diff)}!'
                  : bBetter
                      ? 'Promo B lebih hemat ${CurrencyFormatter.format(diff)}!'
                      : 'Keduanya menghasilkan harga akhir yang sama.'),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildUnitTab(BuildContext context, bool isEn) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final result = PromoCalculator.compareUnitPrice(
      priceA: _parseInt(_priceACtrl),
      sizeA: _parseInt(_sizeACtrl),
      priceB: _parseInt(_priceBCtrl),
      sizeB: _parseInt(_sizeBCtrl),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: MihuuTextField(
                controller: _priceACtrl,
                label: isEn ? 'Pack A Price (Rp)' : 'Harga Kemasan A (Rp)',
                textCapitalization: TextCapitalization.none,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MihuuTextField(
                controller: _sizeACtrl,
                label: isEn ? 'Size A (g/ml/pcs)' : 'Isi A (g/ml/pcs)',
                textCapitalization: TextCapitalization.none,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: MihuuTextField(
                controller: _priceBCtrl,
                label: isEn ? 'Pack B Price (Rp)' : 'Harga Kemasan B (Rp)',
                textCapitalization: TextCapitalization.none,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MihuuTextField(
                controller: _sizeBCtrl,
                label: isEn ? 'Size B (g/ml/pcs)' : 'Isi B (g/ml/pcs)',
                textCapitalization: TextCapitalization.none,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        MihuuSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEn
                    ? 'Pack A: ${CurrencyFormatter.format(result.pricePerUnitA)} / 100 units'
                    : 'Kemasan A: ${CurrencyFormatter.format(result.pricePerUnitA)} / 100 satuan',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: result.cheaperOption == 'A' ? ds.incomeColor : null,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isEn
                    ? 'Pack B: ${CurrencyFormatter.format(result.pricePerUnitB)} / 100 units'
                    : 'Kemasan B: ${CurrencyFormatter.format(result.pricePerUnitB)} / 100 satuan',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: result.cheaperOption == 'B' ? ds.incomeColor : null,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                result.cheaperOption == 'equal'
                    ? (isEn
                        ? 'Both have the same unit price.'
                        : 'Harga per satuan keduanya sama.')
                    : (isEn
                        ? 'Pack ${result.cheaperOption} is about ${result.savingsPercent}% cheaper!'
                        : 'Kemasan ${result.cheaperOption} lebih hemat sekitar ${result.savingsPercent}%!'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
