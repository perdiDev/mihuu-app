enum HomeWidgetMode {
  balanceSummary(
    displayName: 'Ringkasan Saldo',
    subtitle: 'Saldo bulan ini, pemasukan, dan pengeluaran',
    interactiveBadge: 'Intip & Ganti Mode',
  ),
  quickExpense(
    displayName: 'Catat Cepat',
    subtitle: 'Catat kopi/makan sekali ketuk tanpa buka app',
    interactiveBadge: 'Langsung Tercatat',
  ),
  dailyTracker(
    displayName: 'Pantau Harian',
    subtitle: 'Pengeluaran hari ini dengan bilah progres',
    interactiveBadge: 'Progres Real-time',
  ),
  quickCounter(
    displayName: 'Penghitung Nominal',
    subtitle: 'Atur nominal dengan tombol -5rb / +5rb / +10rb',
    interactiveBadge: 'Input Tanpa App',
  );

  const HomeWidgetMode({
    required this.displayName,
    required this.subtitle,
    required this.interactiveBadge,
  });

  final String displayName;
  final String subtitle;
  final String interactiveBadge;

  static HomeWidgetMode fromName(String? value) {
    for (final mode in HomeWidgetMode.values) {
      if (mode.name == value) return mode;
    }
    return HomeWidgetMode.balanceSummary;
  }
}

enum HomeWidgetCharacter {
  pastelCat(displayName: 'Kucing Pastel'),
  moonCat(displayName: 'Kucing Malam'),
  strawberryCat(displayName: 'Kucing Stroberi'),
  bear(displayName: 'Beruang Madu');

  const HomeWidgetCharacter({required this.displayName});

  final String displayName;

  static HomeWidgetCharacter fromName(String? value) {
    for (final character in HomeWidgetCharacter.values) {
      if (character.name == value) return character;
    }
    return HomeWidgetCharacter.pastelCat;
  }
}

enum HomeWidgetCharacterPosition {
  topLeft(displayName: 'Kiri Atas'),
  topRight(displayName: 'Kanan Atas'),
  bottomLeft(displayName: 'Kiri Bawah'),
  bottomRight(displayName: 'Kanan Bawah'),
  centerRight(displayName: 'Kanan Tengah');

  const HomeWidgetCharacterPosition({required this.displayName});

  final String displayName;

  static HomeWidgetCharacterPosition fromName(String? value) {
    for (final position in HomeWidgetCharacterPosition.values) {
      if (position.name == value) return position;
    }
    return HomeWidgetCharacterPosition.topRight;
  }
}

enum HomeWidgetAction {
  togglePrivacy(displayName: 'Intip / Sembunyi'),
  quickLog1(displayName: 'Catat Preset #1'),
  quickLog2(displayName: 'Catat Preset #2'),
  cycleMode(displayName: 'Ganti Mode Widget'),
  petCharacter(displayName: 'Elus Karakter'),
  openAddTransaction(displayName: 'Buka Form Catat'),
  openScanReceipt(displayName: 'Buka Scan Struk'),
  openApp(displayName: 'Buka Mihuu');

  const HomeWidgetAction({required this.displayName});

  final String displayName;

  bool get isNoAppInteraction => switch (this) {
        HomeWidgetAction.togglePrivacy ||
        HomeWidgetAction.quickLog1 ||
        HomeWidgetAction.quickLog2 ||
        HomeWidgetAction.cycleMode ||
        HomeWidgetAction.petCharacter =>
          true,
        HomeWidgetAction.openAddTransaction ||
        HomeWidgetAction.openScanReceipt ||
        HomeWidgetAction.openApp =>
          false,
      };

  static HomeWidgetAction fromName(
    String? value, {
    HomeWidgetAction fallback = HomeWidgetAction.quickLog1,
  }) {
    for (final action in HomeWidgetAction.values) {
      if (action.name == value) return action;
    }
    return fallback;
  }
}

enum HomeWidgetSizeVariant {
  full(displayName: '4×2 Lengkap'),
  compact(displayName: '2×2 Mini');

  const HomeWidgetSizeVariant({required this.displayName});

  final String displayName;
}

class HomeWidgetConfig {
  const HomeWidgetConfig({
    this.characterEnabled = true,
    this.character = HomeWidgetCharacter.pastelCat,
    this.characterPosition = HomeWidgetCharacterPosition.topRight,
    this.characterAnimated = true,
    this.characterOpacity = 1.0,
    this.widgetOpacity = 0.95,
    this.cornerRadius = 22.0,
    this.fontFamilyName = 'PlusJakartaSans',
    this.backgroundColorValue = 0xFFFFFDFB,
    this.textColorValue = 0xFF2A2426,
    this.accentColorValue = 0xFFB84B68,
    this.mode = HomeWidgetMode.balanceSummary,
    this.primaryAction = HomeWidgetAction.quickLog1,
    this.secondaryAction = HomeWidgetAction.togglePrivacy,
    this.quickPreset1Label = 'Kopi',
    this.quickPreset1Amount = 15000,
    this.quickPreset2Label = 'Makan',
    this.quickPreset2Amount = 25000,
    this.showIncomeExpenseRow = true,
    this.showBorder = true,
  });

  final bool characterEnabled;
  final HomeWidgetCharacter character;
  final HomeWidgetCharacterPosition characterPosition;
  final bool characterAnimated;
  final double characterOpacity;
  final double widgetOpacity;
  final double cornerRadius;
  final String fontFamilyName;
  final int backgroundColorValue;
  final int textColorValue;
  final int accentColorValue;
  final HomeWidgetMode mode;
  final HomeWidgetAction primaryAction;
  final HomeWidgetAction secondaryAction;
  final String quickPreset1Label;
  final int quickPreset1Amount;
  final String quickPreset2Label;
  final int quickPreset2Amount;
  final bool showIncomeExpenseRow;
  final bool showBorder;

  HomeWidgetConfig copyWith({
    bool? characterEnabled,
    HomeWidgetCharacter? character,
    HomeWidgetCharacterPosition? characterPosition,
    bool? characterAnimated,
    double? characterOpacity,
    double? widgetOpacity,
    double? cornerRadius,
    String? fontFamilyName,
    int? backgroundColorValue,
    int? textColorValue,
    int? accentColorValue,
    HomeWidgetMode? mode,
    HomeWidgetAction? primaryAction,
    HomeWidgetAction? secondaryAction,
    String? quickPreset1Label,
    int? quickPreset1Amount,
    String? quickPreset2Label,
    int? quickPreset2Amount,
    bool? showIncomeExpenseRow,
    bool? showBorder,
  }) {
    final nextPreset1Amount = (quickPreset1Amount ?? this.quickPreset1Amount);
    final nextPreset2Amount = (quickPreset2Amount ?? this.quickPreset2Amount);
    return HomeWidgetConfig(
      characterEnabled: characterEnabled ?? this.characterEnabled,
      character: character ?? this.character,
      characterPosition: characterPosition ?? this.characterPosition,
      characterAnimated: characterAnimated ?? this.characterAnimated,
      characterOpacity:
          (characterOpacity ?? this.characterOpacity).clamp(0.2, 1.0),
      widgetOpacity: (widgetOpacity ?? this.widgetOpacity).clamp(0.15, 1.0),
      cornerRadius: (cornerRadius ?? this.cornerRadius).clamp(0.0, 36.0),
      fontFamilyName: fontFamilyName ?? this.fontFamilyName,
      backgroundColorValue: backgroundColorValue ?? this.backgroundColorValue,
      textColorValue: textColorValue ?? this.textColorValue,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      mode: mode ?? this.mode,
      primaryAction: primaryAction ?? this.primaryAction,
      secondaryAction: secondaryAction ?? this.secondaryAction,
      quickPreset1Label: quickPreset1Label ?? this.quickPreset1Label,
      quickPreset1Amount: nextPreset1Amount < 100 ? 100 : nextPreset1Amount,
      quickPreset2Label: quickPreset2Label ?? this.quickPreset2Label,
      quickPreset2Amount: nextPreset2Amount < 100 ? 100 : nextPreset2Amount,
      showIncomeExpenseRow: showIncomeExpenseRow ?? this.showIncomeExpenseRow,
      showBorder: showBorder ?? this.showBorder,
    );
  }

  Map<String, dynamic> toJson() => {
        'characterEnabled': characterEnabled,
        'character': character.name,
        'characterPosition': characterPosition.name,
        'characterAnimated': characterAnimated,
        'characterOpacity': characterOpacity.clamp(0.2, 1.0),
        'widgetOpacity': widgetOpacity.clamp(0.15, 1.0),
        'cornerRadius': cornerRadius.clamp(0.0, 36.0),
        'fontFamilyName': fontFamilyName,
        'backgroundColorValue': backgroundColorValue,
        'textColorValue': textColorValue,
        'accentColorValue': accentColorValue,
        'mode': mode.name,
        'primaryAction': primaryAction.name,
        'secondaryAction': secondaryAction.name,
        'quickPreset1Label': quickPreset1Label,
        'quickPreset1Amount': quickPreset1Amount < 100 ? 100 : quickPreset1Amount,
        'quickPreset2Label': quickPreset2Label,
        'quickPreset2Amount': quickPreset2Amount < 100 ? 100 : quickPreset2Amount,
        'showIncomeExpenseRow': showIncomeExpenseRow,
        'showBorder': showBorder,
      };

  static HomeWidgetConfig fromJson(Map<String, dynamic> json) {
    final p1Amount = (json['quickPreset1Amount'] as num?)?.toInt() ?? 15000;
    final p2Amount = (json['quickPreset2Amount'] as num?)?.toInt() ?? 25000;
    return HomeWidgetConfig(
      characterEnabled: json['characterEnabled'] as bool? ?? true,
      character: HomeWidgetCharacter.fromName(json['character'] as String?),
      characterPosition: HomeWidgetCharacterPosition.fromName(
        json['characterPosition'] as String?,
      ),
      characterAnimated: json['characterAnimated'] as bool? ?? true,
      characterOpacity:
          ((json['characterOpacity'] as num?)?.toDouble() ?? 1.0).clamp(0.2, 1.0),
      widgetOpacity:
          ((json['widgetOpacity'] as num?)?.toDouble() ?? 0.95).clamp(0.15, 1.0),
      cornerRadius:
          ((json['cornerRadius'] as num?)?.toDouble() ?? 22.0).clamp(0.0, 36.0),
      fontFamilyName: json['fontFamilyName'] as String? ?? 'PlusJakartaSans',
      backgroundColorValue:
          (json['backgroundColorValue'] as num?)?.toInt() ?? 0xFFFFFDFB,
      textColorValue: (json['textColorValue'] as num?)?.toInt() ?? 0xFF2A2426,
      accentColorValue:
          (json['accentColorValue'] as num?)?.toInt() ?? 0xFFB84B68,
      mode: HomeWidgetMode.fromName(json['mode'] as String?),
      primaryAction: HomeWidgetAction.fromName(
        json['primaryAction'] as String?,
        fallback: HomeWidgetAction.quickLog1,
      ),
      secondaryAction: HomeWidgetAction.fromName(
        json['secondaryAction'] as String?,
        fallback: HomeWidgetAction.togglePrivacy,
      ),
      quickPreset1Label:
          (json['quickPreset1Label'] as String?)?.trim().isNotEmpty == true
              ? (json['quickPreset1Label'] as String).trim()
              : 'Kopi',
      quickPreset1Amount: p1Amount < 100 ? 100 : p1Amount,
      quickPreset2Label:
          (json['quickPreset2Label'] as String?)?.trim().isNotEmpty == true
              ? (json['quickPreset2Label'] as String).trim()
              : 'Makan',
      quickPreset2Amount: p2Amount < 100 ? 100 : p2Amount,
      showIncomeExpenseRow: json['showIncomeExpenseRow'] as bool? ?? true,
      showBorder: json['showBorder'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeWidgetConfig &&
        other.characterEnabled == characterEnabled &&
        other.character == character &&
        other.characterPosition == characterPosition &&
        other.characterAnimated == characterAnimated &&
        other.characterOpacity == characterOpacity &&
        other.widgetOpacity == widgetOpacity &&
        other.cornerRadius == cornerRadius &&
        other.fontFamilyName == fontFamilyName &&
        other.backgroundColorValue == backgroundColorValue &&
        other.textColorValue == textColorValue &&
        other.accentColorValue == accentColorValue &&
        other.mode == mode &&
        other.primaryAction == primaryAction &&
        other.secondaryAction == secondaryAction &&
        other.quickPreset1Label == quickPreset1Label &&
        other.quickPreset1Amount == quickPreset1Amount &&
        other.quickPreset2Label == quickPreset2Label &&
        other.quickPreset2Amount == quickPreset2Amount &&
        other.showIncomeExpenseRow == showIncomeExpenseRow &&
        other.showBorder == showBorder;
  }

  @override
  int get hashCode => Object.hash(
        characterEnabled,
        character,
        characterPosition,
        characterAnimated,
        characterOpacity,
        widgetOpacity,
        cornerRadius,
        fontFamilyName,
        backgroundColorValue,
        textColorValue,
        accentColorValue,
        mode,
        primaryAction,
        secondaryAction,
        quickPreset1Label,
        quickPreset1Amount,
        quickPreset2Label,
        quickPreset2Amount,
        showIncomeExpenseRow,
        showBorder,
      );
}

class HomeWidgetStylePreset {
  const HomeWidgetStylePreset({
    required this.name,
    required this.backgroundColorValue,
    required this.textColorValue,
    required this.accentColorValue,
    required this.widgetOpacity,
    required this.cornerRadius,
    required this.character,
    required this.fontFamilyName,
    required this.showBorder,
  });

  final String name;
  final int backgroundColorValue;
  final int textColorValue;
  final int accentColorValue;
  final double widgetOpacity;
  final double cornerRadius;
  final HomeWidgetCharacter character;
  final String fontFamilyName;
  final bool showBorder;
}

const List<HomeWidgetStylePreset> kHomeWidgetStylePresets = [
  HomeWidgetStylePreset(
    name: 'Pastel Cream',
    backgroundColorValue: 0xFFFFFDFB,
    textColorValue: 0xFF2A2426,
    accentColorValue: 0xFFB84B68,
    widgetOpacity: 0.95,
    cornerRadius: 24.0,
    character: HomeWidgetCharacter.pastelCat,
    fontFamilyName: 'PlusJakartaSans',
    showBorder: true,
  ),
  HomeWidgetStylePreset(
    name: 'Malam Indigo',
    backgroundColorValue: 0xFF1E2238,
    textColorValue: 0xFFF4F1FF,
    accentColorValue: 0xFFEEC968,
    widgetOpacity: 0.92,
    cornerRadius: 22.0,
    character: HomeWidgetCharacter.moonCat,
    fontFamilyName: 'SpaceGrotesk',
    showBorder: true,
  ),
  HomeWidgetStylePreset(
    name: 'Stroberi Susu',
    backgroundColorValue: 0xFFFFF0F4,
    textColorValue: 0xFF421F2A,
    accentColorValue: 0xFFFF5E84,
    widgetOpacity: 0.96,
    cornerRadius: 28.0,
    character: HomeWidgetCharacter.strawberryCat,
    fontFamilyName: 'Nunito',
    showBorder: true,
  ),
  HomeWidgetStylePreset(
    name: 'Beruang Madu',
    backgroundColorValue: 0xFFFDF3E7,
    textColorValue: 0xFF3E2618,
    accentColorValue: 0xFFC9803B,
    widgetOpacity: 0.95,
    cornerRadius: 22.0,
    character: HomeWidgetCharacter.bear,
    fontFamilyName: 'Quicksand',
    showBorder: true,
  ),
  HomeWidgetStylePreset(
    name: 'Kaca Minimal',
    backgroundColorValue: 0xFFFFFFFF,
    textColorValue: 0xFF18181B,
    accentColorValue: 0xFF3F3F46,
    widgetOpacity: 0.42,
    cornerRadius: 20.0,
    character: HomeWidgetCharacter.pastelCat,
    fontFamilyName: 'Inter',
    showBorder: true,
  ),
  HomeWidgetStylePreset(
    name: 'Hutan Sage',
    backgroundColorValue: 0xFFEFF5EE,
    textColorValue: 0xFF1F3323,
    accentColorValue: 0xFF3E7B4E,
    widgetOpacity: 0.94,
    cornerRadius: 20.0,
    character: HomeWidgetCharacter.bear,
    fontFamilyName: 'DMSans',
    showBorder: true,
  ),
  HomeWidgetStylePreset(
    name: 'Monokrom Gelap',
    backgroundColorValue: 0xFF141416,
    textColorValue: 0xFFF5F5F7,
    accentColorValue: 0xFFE4E4E7,
    widgetOpacity: 0.88,
    cornerRadius: 18.0,
    character: HomeWidgetCharacter.moonCat,
    fontFamilyName: 'JetBrainsMono',
    showBorder: false,
  ),
];
