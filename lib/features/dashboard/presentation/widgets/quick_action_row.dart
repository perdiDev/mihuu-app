import 'package:material_ui/material_ui.dart';

class QuickActionRow extends StatelessWidget {
  const QuickActionRow({
    super.key,
    required this.onManualEntry,
    required this.onScanReceipt,
  });

  final VoidCallback onManualEntry;
  final VoidCallback onScanReceipt;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: onManualEntry,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Catat Manual'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onScanReceipt,
              icon: const Icon(Icons.document_scanner_outlined),
              label: const Text('Scan Struk'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
