import 'home_widget_config.dart';

enum HomeShortcutWidgetKind {
  dailyActions(
    displayName: 'Aksi Harian',
    sizeLabel: '4×1',
    subtitle: 'Dock tipis pintasan catat paling cepat',
    defaultSlotIds: [
      'scan_receipt',
      'quick_inbox',
      'shopping_list',
      'add_transaction',
    ],
  ),
  shoppingTools(
    displayName: 'Teman Belanja',
    sizeLabel: '2×2',
    subtitle: 'Kotak ringkas alat hitung saat belanja',
    defaultSlotIds: [
      'promo_calculator',
      'price_book',
      'shopping_list',
      'cash_counter',
    ],
  ),
  walletGuard(
    displayName: 'Jaga Dompet',
    sizeLabel: '4×2',
    subtitle: 'Kartu lebar kontrol pengeluaran & tabungan',
    defaultSlotIds: [
      'cooling_off',
      'savings',
      'subscriptions',
      'reconcile',
    ],
  ),
  mihuuCorner(
    displayName: 'Sudut Mihuu',
    sizeLabel: '2×3',
    subtitle: 'Panel vertikal insight & fitur spesial',
    defaultSlotIds: [
      'weekly_report',
      'analytics',
      'wrapped',
      'feature_hub',
    ],
  );

  const HomeShortcutWidgetKind({
    required this.displayName,
    required this.sizeLabel,
    required this.subtitle,
    required this.defaultSlotIds,
  });

  final String displayName;
  final String sizeLabel;
  final String subtitle;
  final List<String> defaultSlotIds;

  static HomeShortcutWidgetKind fromName(String? value) {
    for (final kind in HomeShortcutWidgetKind.values) {
      if (kind.name == value) return kind;
    }
    return HomeShortcutWidgetKind.dailyActions;
  }
}

enum ShortcutButtonStyle {
  softPill(displayName: 'Lembut'),
  outline(displayName: 'Garis'),
  transparent(displayName: 'Transparan');

  const ShortcutButtonStyle({required this.displayName});

  final String displayName;

  static ShortcutButtonStyle fromName(String? value) {
    for (final style in ShortcutButtonStyle.values) {
      if (style.name == value) return style;
    }
    return ShortcutButtonStyle.softPill;
  }
}

class HomeShortcutItem {
  const HomeShortcutItem({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.iconKey,
    required this.launchAction,
    required this.categoryLabel,
  });

  final String id;
  final String label;
  final String shortLabel;
  final String iconKey;
  final String launchAction;
  final String categoryLabel;
}

/// Canonical catalog of Mihuu features available as Android widget shortcuts.
/// Every route/action corresponds to an existing screen in `app_router.dart`.
const List<HomeShortcutItem> kHomeShortcutCatalog = [
  HomeShortcutItem(
    id: 'add_transaction',
    label: 'Catat Transaksi',
    shortLabel: 'Catat',
    iconKey: 'plus',
    launchAction: 'add_transaction',
    categoryLabel: 'Harian',
  ),
  HomeShortcutItem(
    id: 'scan_receipt',
    label: 'Scan Struk',
    shortLabel: 'Scan',
    iconKey: 'camera',
    launchAction: 'scan_receipt',
    categoryLabel: 'Harian',
  ),
  HomeShortcutItem(
    id: 'multi_receipt',
    label: 'Scan Struk Banyak',
    shortLabel: 'Multi Scan',
    iconKey: 'layers',
    launchAction: 'route:/scan-struk-banyak',
    categoryLabel: 'Harian',
  ),
  HomeShortcutItem(
    id: 'quick_inbox',
    label: 'Antrean Cepat',
    shortLabel: 'Antrean',
    iconKey: 'inbox',
    launchAction: 'route:/antrean',
    categoryLabel: 'Harian',
  ),
  HomeShortcutItem(
    id: 'templates',
    label: 'Template',
    shortLabel: 'Template',
    iconKey: 'copy',
    launchAction: 'route:/template',
    categoryLabel: 'Harian',
  ),
  HomeShortcutItem(
    id: 'shopping_list',
    label: 'Daftar Belanja',
    shortLabel: 'Belanja',
    iconKey: 'cart',
    launchAction: 'route:/daftar-belanja',
    categoryLabel: 'Belanja',
  ),
  HomeShortcutItem(
    id: 'promo_calculator',
    label: 'Kalkulator Promo',
    shortLabel: 'Promo',
    iconKey: 'percent',
    launchAction: 'route:/kalkulator-promo',
    categoryLabel: 'Belanja',
  ),
  HomeShortcutItem(
    id: 'price_book',
    label: 'Buku Harga',
    shortLabel: 'Harga',
    iconKey: 'tag',
    launchAction: 'route:/buku-harga',
    categoryLabel: 'Belanja',
  ),
  HomeShortcutItem(
    id: 'cash_counter',
    label: 'Hitung Uang',
    shortLabel: 'Hitung',
    iconKey: 'coins',
    launchAction: 'route:/hitung-uang',
    categoryLabel: 'Belanja',
  ),
  HomeShortcutItem(
    id: 'cooling_off',
    label: 'Tahan Beli',
    shortLabel: 'Tahan',
    iconKey: 'clock',
    launchAction: 'route:/tahan-beli',
    categoryLabel: 'Kontrol',
  ),
  HomeShortcutItem(
    id: 'savings',
    label: 'Tabungan',
    shortLabel: 'Tabungan',
    iconKey: 'piggy',
    launchAction: 'route:/tabungan',
    categoryLabel: 'Kontrol',
  ),
  HomeShortcutItem(
    id: 'subscriptions',
    label: 'Langganan',
    shortLabel: 'Langganan',
    iconKey: 'repeat',
    launchAction: 'route:/langganan',
    categoryLabel: 'Kontrol',
  ),
  HomeShortcutItem(
    id: 'recurring',
    label: 'Transaksi Berulang',
    shortLabel: 'Berulang',
    iconKey: 'calendar',
    launchAction: 'route:/berulang',
    categoryLabel: 'Kontrol',
  ),
  HomeShortcutItem(
    id: 'reconcile',
    label: 'Cek Selisih',
    shortLabel: 'Selisih',
    iconKey: 'check_square',
    launchAction: 'route:/cek-selisih',
    categoryLabel: 'Kontrol',
  ),
  HomeShortcutItem(
    id: 'arisan',
    label: 'Arisan',
    shortLabel: 'Arisan',
    iconKey: 'users',
    launchAction: 'route:/arisan',
    categoryLabel: 'Kontrol',
  ),
  HomeShortcutItem(
    id: 'warranty',
    label: 'Garansi',
    shortLabel: 'Garansi',
    iconKey: 'shield',
    launchAction: 'route:/garansi',
    categoryLabel: 'Kontrol',
  ),
  HomeShortcutItem(
    id: 'weekly_report',
    label: 'Rapor Mingguan',
    shortLabel: 'Rapor',
    iconKey: 'chart',
    launchAction: 'route:/rapor-mingguan',
    categoryLabel: 'Insight',
  ),
  HomeShortcutItem(
    id: 'analytics',
    label: 'Analitik',
    shortLabel: 'Analitik',
    iconKey: 'trend',
    launchAction: 'route:/analytics',
    categoryLabel: 'Insight',
  ),
  HomeShortcutItem(
    id: 'wrapped',
    label: 'Mihuu Wrapped',
    shortLabel: 'Wrapped',
    iconKey: 'sparkles',
    launchAction: 'route:/wrapped',
    categoryLabel: 'Insight',
  ),
  HomeShortcutItem(
    id: 'worth_it',
    label: 'Worth It?',
    shortLabel: 'Worth It',
    iconKey: 'scale',
    launchAction: 'route:/worth-it',
    categoryLabel: 'Insight',
  ),
  HomeShortcutItem(
    id: 'coin_flip',
    label: 'Coin Flip',
    shortLabel: 'Putuskan',
    iconKey: 'compass',
    launchAction: 'route:/coin-flip',
    categoryLabel: 'Insight',
  ),
  HomeShortcutItem(
    id: 'feature_hub',
    label: 'Pusat Fitur',
    shortLabel: 'Semua',
    iconKey: 'grid',
    launchAction: 'route:/fitur',
    categoryLabel: 'Insight',
  ),
];

HomeShortcutItem shortcutItemById(String id) {
  for (final item in kHomeShortcutCatalog) {
    if (item.id == id) return item;
  }
  return kHomeShortcutCatalog.first;
}

class ShortcutWidgetConfig {
  const ShortcutWidgetConfig({
    required this.kind,
    this.useGlobalStyle = true,
    required this.slotIds,
    this.showHeader = true,
    this.showLabels = true,
    this.buttonStyle = ShortcutButtonStyle.softPill,
    this.customStyle = const HomeWidgetConfig(),
  });

  factory ShortcutWidgetConfig.defaults(HomeShortcutWidgetKind kind) {
    return ShortcutWidgetConfig(
      kind: kind,
      useGlobalStyle: true,
      slotIds: List<String>.unmodifiable(kind.defaultSlotIds),
      showHeader: kind != HomeShortcutWidgetKind.dailyActions,
      showLabels: true,
      buttonStyle: ShortcutButtonStyle.softPill,
      customStyle: const HomeWidgetConfig(),
    );
  }

  final HomeShortcutWidgetKind kind;
  final bool useGlobalStyle;
  final List<String> slotIds;
  final bool showHeader;
  final bool showLabels;
  final ShortcutButtonStyle buttonStyle;
  final HomeWidgetConfig customStyle;

  /// Returns the effective visual & character config for rendering.
  HomeWidgetConfig resolveStyle(HomeWidgetConfig globalConfig) {
    return useGlobalStyle ? globalConfig : customStyle;
  }

  List<HomeShortcutItem> get resolvedItems {
    return slotIds.map(shortcutItemById).toList(growable: false);
  }

  ShortcutWidgetConfig copyWith({
    bool? useGlobalStyle,
    List<String>? slotIds,
    bool? showHeader,
    bool? showLabels,
    ShortcutButtonStyle? buttonStyle,
    HomeWidgetConfig? customStyle,
  }) {
    final normalizedSlots = slotIds == null
        ? this.slotIds
        : _normalizeSlots(slotIds, kind.defaultSlotIds);
    return ShortcutWidgetConfig(
      kind: kind,
      useGlobalStyle: useGlobalStyle ?? this.useGlobalStyle,
      slotIds: normalizedSlots,
      showHeader: showHeader ?? this.showHeader,
      showLabels: showLabels ?? this.showLabels,
      buttonStyle: buttonStyle ?? this.buttonStyle,
      customStyle: customStyle ?? this.customStyle,
    );
  }

  ShortcutWidgetConfig withSlot(int index, String shortcutId) {
    final next = List<String>.from(slotIds);
    if (index >= 0 && index < next.length) {
      next[index] = shortcutItemById(shortcutId).id;
    }
    return copyWith(slotIds: next);
  }

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'useGlobalStyle': useGlobalStyle,
        'slotIds': slotIds,
        'showHeader': showHeader,
        'showLabels': showLabels,
        'buttonStyle': buttonStyle.name,
        'customStyle': customStyle.toJson(),
      };

  static ShortcutWidgetConfig fromJson(
    HomeShortcutWidgetKind kind,
    Map<String, dynamic> json,
  ) {
    final rawSlots = json['slotIds'];
    final slotList = rawSlots is List
        ? rawSlots.whereType<String>().toList(growable: false)
        : kind.defaultSlotIds;
    final rawStyle = json['customStyle'];
    return ShortcutWidgetConfig(
      kind: kind,
      useGlobalStyle: json['useGlobalStyle'] as bool? ?? true,
      slotIds: _normalizeSlots(slotList, kind.defaultSlotIds),
      showHeader: json['showHeader'] as bool? ??
          (kind != HomeShortcutWidgetKind.dailyActions),
      showLabels: json['showLabels'] as bool? ?? true,
      buttonStyle: ShortcutButtonStyle.fromName(json['buttonStyle'] as String?),
      customStyle: rawStyle is Map<String, dynamic>
          ? HomeWidgetConfig.fromJson(rawStyle)
          : const HomeWidgetConfig(),
    );
  }

  static List<String> _normalizeSlots(List<String> raw, List<String> fallback) {
    final out = <String>[];
    for (var i = 0; i < 4; i++) {
      final candidate = i < raw.length ? raw[i] : fallback[i % fallback.length];
      out.add(shortcutItemById(candidate).id);
    }
    return List<String>.unmodifiable(out);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ShortcutWidgetConfig) return false;
    if (other.kind != kind ||
        other.useGlobalStyle != useGlobalStyle ||
        other.showHeader != showHeader ||
        other.showLabels != showLabels ||
        other.buttonStyle != buttonStyle ||
        other.customStyle != customStyle ||
        other.slotIds.length != slotIds.length) {
      return false;
    }
    for (var i = 0; i < slotIds.length; i++) {
      if (other.slotIds[i] != slotIds[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        kind,
        useGlobalStyle,
        Object.hashAll(slotIds),
        showHeader,
        showLabels,
        buttonStyle,
        customStyle,
      );
}

class AllShortcutWidgetsConfig {
  const AllShortcutWidgetsConfig(this.items);

  factory AllShortcutWidgetsConfig.defaults() {
    return AllShortcutWidgetsConfig({
      for (final kind in HomeShortcutWidgetKind.values)
        kind: ShortcutWidgetConfig.defaults(kind),
    });
  }

  final Map<HomeShortcutWidgetKind, ShortcutWidgetConfig> items;

  ShortcutWidgetConfig forKind(HomeShortcutWidgetKind kind) {
    return items[kind] ?? ShortcutWidgetConfig.defaults(kind);
  }

  AllShortcutWidgetsConfig withUpdated(ShortcutWidgetConfig config) {
    return AllShortcutWidgetsConfig({
      ...items,
      config.kind: config,
    });
  }

  Map<String, dynamic> toJson() => {
        for (final kind in HomeShortcutWidgetKind.values)
          kind.name: forKind(kind).toJson(),
      };

  static AllShortcutWidgetsConfig fromJson(Map<String, dynamic> json) {
    return AllShortcutWidgetsConfig({
      for (final kind in HomeShortcutWidgetKind.values)
        kind: json[kind.name] is Map<String, dynamic>
            ? ShortcutWidgetConfig.fromJson(
                kind,
                json[kind.name] as Map<String, dynamic>,
              )
            : ShortcutWidgetConfig.defaults(kind),
    });
  }
}
