import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/utils/reality_check.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';

Future<void> showRealityCheckSheet(
  BuildContext context,
  WidgetRef ref,
  UserProfileState profile,
) {
  final labelCtrl = TextEditingController(text: profile.realityCheckLabel);
  final priceCtrl =
      TextEditingController(text: profile.realityCheckUnitPrice.toString());
  var enabled = profile.realityCheckEnabled;
  final isEn = profile.language.isEnglish;

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final ds = MihuuDesignSystem.of(sheetContext);
          final bottom = MediaQuery.viewInsetsOf(sheetContext).bottom;
          return Container(
            decoration: BoxDecoration(
              color: ds.cardBackground,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Reality Check',
                          style: Theme.of(sheetContext)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      MihuuChip(
                        label: enabled
                            ? (isEn ? 'On' : 'Aktif')
                            : (isEn ? 'Off' : 'Mati'),
                        selected: enabled,
                        onTap: () => setSheetState(() => enabled = !enabled),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: RealityCheckHelper.presets.map((p) {
                      return MihuuChip(
                        label: p.label,
                        selected: labelCtrl.text == p.label,
                        onTap: () => setSheetState(() {
                          labelCtrl.text = p.label;
                          priceCtrl.text = p.price.toString();
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  MihuuTextField(
                    controller: labelCtrl,
                    label: isEn ? 'Favorite unit' : 'Satuan favorit',
                    hint: isEn ? 'e.g. iced coffee cup' : 'Mis. gelas es kopi',
                  ),
                  const SizedBox(height: 10),
                  MihuuTextField(
                    controller: priceCtrl,
                    label: isEn
                        ? 'Price per 1 unit (Rp)'
                        : 'Harga 1 satuan (Rp)',
                    hint: '20000',
                    textCapitalization: TextCapitalization.none,
                  ),
                  const SizedBox(height: 16),
                  MihuuButton(
                    label: isEn ? 'Save Settings' : 'Simpan Pengaturan',
                    icon: LucideIcons.check,
                    expand: true,
                    onPressed: () async {
                      final price = int.tryParse(
                        priceCtrl.text.replaceAll(RegExp(r'\D'), ''),
                      );
                      await ref
                          .read(userProfileProvider.notifier)
                          .setRealityCheck(
                            enabled: enabled,
                            label: labelCtrl.text,
                            unitPrice: price,
                          );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
