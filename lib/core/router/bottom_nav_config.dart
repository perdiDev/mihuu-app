/// Pure Dart configuration and registry for customizable bottom navigation tabs.
enum BottomNavTabId {
  beranda,
  riwayat,
  budget,
  dashboard,
  pengaturan,
  kartu,
  tabungan,
  langganan,
  belanja,
  antrean;

  static BottomNavTabId? fromStorageKey(String key) {
    for (final value in BottomNavTabId.values) {
      if (value.name == key) return value;
    }
    return null;
  }
}

class BottomNavItemMeta {
  const BottomNavItemMeta({
    required this.id,
    required this.label,
    required this.routePath,
    required this.description,
    this.labelEn,
    this.descriptionEn,
    this.locked = false,
  });

  final BottomNavTabId id;
  final String label;
  final String routePath;
  final String description;
  final String? labelEn;
  final String? descriptionEn;
  final bool locked;

  String localizedLabel({required bool isEn}) => isEn ? (labelEn ?? label) : label;
  String localizedDescription({required bool isEn}) =>
      isEn ? (descriptionEn ?? description) : description;
}

class BottomNavConfig {
  const BottomNavConfig._();

  static const int minItems = 3;
  static const int maxItems = 6;

  /// Canonical branch ordering inside `StatefulShellRoute.indexedStack`.
  /// Never reorder existing entries without checking branch lookups.
  static const List<BottomNavTabId> canonicalOrder = [
    BottomNavTabId.beranda,
    BottomNavTabId.riwayat,
    BottomNavTabId.budget,
    BottomNavTabId.dashboard,
    BottomNavTabId.pengaturan,
    BottomNavTabId.kartu,
    BottomNavTabId.tabungan,
    BottomNavTabId.langganan,
    BottomNavTabId.belanja,
    BottomNavTabId.antrean,
  ];

  static const List<String> defaultIds = [
    'beranda',
    'riwayat',
    'budget',
    'kartu',
    'dashboard',
  ];

  static const List<BottomNavItemMeta> allItems = [
    BottomNavItemMeta(
      id: BottomNavTabId.beranda,
      label: 'Beranda',
      labelEn: 'Home',
      routePath: '/beranda',
      description: 'Ringkasan saldo, pintasan cepat & catatan terbaru',
      descriptionEn: 'Balance summary, quick shortcuts & recent logs',
      locked: true,
    ),
    BottomNavItemMeta(
      id: BottomNavTabId.riwayat,
      label: 'Transaksi',
      labelEn: 'Transactions',
      routePath: '/riwayat',
      description: 'Daftar semua transaksi, filter & edit massal',
      descriptionEn: 'All transactions, filters & bulk edit',
    ),
    BottomNavItemMeta(
      id: BottomNavTabId.budget,
      label: 'Budget',
      labelEn: 'Budget',
      routePath: '/budget',
      description: 'Batas pengeluaran bulanan per kategori',
      descriptionEn: 'Monthly spending limits per category',
    ),
    BottomNavItemMeta(
      id: BottomNavTabId.dashboard,
      label: 'Analitik',
      labelEn: 'Analytics',
      routePath: '/analytics',
      description: 'Grafik arus kas & analitik pengeluaran',
      descriptionEn: 'Cashflow charts & spending analytics',
    ),
    BottomNavItemMeta(
      id: BottomNavTabId.pengaturan,
      label: 'Pengaturan',
      labelEn: 'Settings',
      routePath: '/pengaturan',
      description: 'Tema, backup offline, privasi & kustomisasi',
      descriptionEn: 'Theme, offline backup, privacy & customization',
    ),
    BottomNavItemMeta(
      id: BottomNavTabId.kartu,
      label: 'Kartu',
      labelEn: 'Cards',
      routePath: '/kartu',
      description: 'Saldo dompet tunai, rekening bank & e-wallet',
      descriptionEn: 'Cash, bank accounts & e-wallet balances',
    ),
    BottomNavItemMeta(
      id: BottomNavTabId.tabungan,
      label: 'Tabungan',
      labelEn: 'Savings',
      routePath: '/tabungan',
      description: 'Celengan target & progres menabung',
      descriptionEn: 'Savings goals & progress',
    ),
    BottomNavItemMeta(
      id: BottomNavTabId.langganan,
      label: 'Langganan',
      labelEn: 'Subscriptions',
      routePath: '/langganan',
      description: 'Radar tagihan rutin & pengingat free trial',
      descriptionEn: 'Recurring bills & free trial reminders',
    ),
    BottomNavItemMeta(
      id: BottomNavTabId.belanja,
      label: 'Belanja',
      labelEn: 'Shopping',
      routePath: '/daftar-belanja',
      description: 'Daftar belanja kasir, otomatis jadi 1 transaksi',
      descriptionEn: 'Shopping checklist that converts into 1 transaction',
    ),
    BottomNavItemMeta(
      id: BottomNavTabId.antrean,
      label: 'Antrean',
      labelEn: 'Queue',
      routePath: '/antrean',
      description: 'Draf kilat 2 detik untuk dirapikan nanti',
      descriptionEn: 'Quick 2-second drafts to organize later',
    ),
  ];

  static BottomNavItemMeta metaOf(BottomNavTabId id) {
    return allItems.firstWhere((item) => item.id == id);
  }

  static BottomNavItemMeta? findById(String id) {
    final tabId = BottomNavTabId.fromStorageKey(id);
    if (tabId == null) return null;
    return metaOf(tabId);
  }

  static bool isLocked(String id) {
    final meta = findById(id);
    return meta?.locked ?? false;
  }

  static int branchIndexOf(BottomNavTabId id) => canonicalOrder.indexOf(id);

  /// Sanitizes user-supplied IDs:
  /// - drops unknown & duplicate IDs
  /// - guarantees locked items (`beranda`) are always present
  /// - if `pengaturan` is included, locks it at the very end
  /// - keeps between [minItems] and [maxItems] items
  /// - falls back to [defaultIds] if input produces fewer than [minItems]
  static List<String> normalizeIds(List<String> rawIds) {
    final seen = <String>{};
    final result = <String>[];

    for (final raw in rawIds) {
      final meta = findById(raw);
      if (meta == null) continue;
      if (seen.add(meta.id.name)) {
        result.add(meta.id.name);
      }
    }

    // Ensure locked items are always included without exceeding maxItems.
    final lockedIds = allItems
        .where((item) => item.locked)
        .map((item) => item.id.name)
        .toList(growable: false);

    for (final lockedId in lockedIds) {
      if (!seen.contains(lockedId)) {
        if (result.length >= maxItems) {
          final removableIndex = result.lastIndexWhere((id) => !isLocked(id));
          if (removableIndex != -1) {
            seen.remove(result.removeAt(removableIndex));
          }
        }
        seen.add(lockedId);
        if (lockedId == BottomNavTabId.beranda.name) {
          result.insert(0, lockedId);
        } else {
          result.add(lockedId);
        }
      }
    }

    // Clamp to maxItems while never removing locked items.
    while (result.length > maxItems) {
      final removableIndex = result.lastIndexWhere((id) => !isLocked(id));
      if (removableIndex == -1) break;
      result.removeAt(removableIndex);
    }

    // Ensure at least minItems by filling from defaults.
    if (result.length < minItems) {
      for (final defId in defaultIds) {
        if (result.length >= minItems) break;
        if (!result.contains(defId)) {
          final pengIdx = result.indexOf(BottomNavTabId.pengaturan.name);
          if (pengIdx != -1) {
            result.insert(pengIdx, defId);
          } else {
            result.add(defId);
          }
        }
      }
    }

    // Always pin `pengaturan` at the very end when it is active in the navbar.
    final pengIdx = result.indexOf(BottomNavTabId.pengaturan.name);
    if (pengIdx != -1 && pengIdx != result.length - 1) {
      result.removeAt(pengIdx);
      result.add(BottomNavTabId.pengaturan.name);
    }

    return List.unmodifiable(result);
  }
}
