import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum FeedbackComponent {
  button('button', 'Tombol Utama & Aksi'),
  iconButton('iconButton', 'Tombol Ikon'),
  chip('chip', 'Chip & Filter'),
  navTab('navTab', 'Tab Navigasi Bawah'),
  fab('fab', 'Tombol Tambah (FAB)'),
  toggle('toggle', 'Switch & Toggle'),
  transaction('transaction', 'Simpan Transaksi'),
  goal('goal', 'Target & Celengan');

  const FeedbackComponent(this.id, this.label);

  final String id;
  final String label;

  String localizedLabel({required bool isEn}) {
    if (!isEn) return label;
    return switch (this) {
      FeedbackComponent.button => 'Primary & Action Buttons',
      FeedbackComponent.iconButton => 'Icon Buttons',
      FeedbackComponent.chip => 'Chips & Filters',
      FeedbackComponent.navTab => 'Bottom Nav Tabs',
      FeedbackComponent.fab => 'Add Button (FAB)',
      FeedbackComponent.toggle => 'Switches & Toggles',
      FeedbackComponent.transaction => 'Save Transaction',
      FeedbackComponent.goal => 'Goals & Savings',
    };
  }
}

enum HapticStrength {
  off('off', 'Mati'),
  selection('selection', 'Klik Halus'),
  light('light', 'Ringan'),
  medium('medium', 'Sedang'),
  heavy('heavy', 'Kuat');

  const HapticStrength(this.id, this.label);

  final String id;
  final String label;

  String localizedLabel({required bool isEn}) {
    if (!isEn) return label;
    return switch (this) {
      HapticStrength.off => 'Off',
      HapticStrength.selection => 'Subtle Click',
      HapticStrength.light => 'Light',
      HapticStrength.medium => 'Medium',
      HapticStrength.heavy => 'Strong',
    };
  }

  static HapticStrength fromId(String? id) {
    return HapticStrength.values.firstWhere(
      (e) => e.id == id,
      orElse: () => HapticStrength.light,
    );
  }
}

enum FeedbackSound {
  off('off', 'Mati'),
  softTick('softTick', 'Tick Lembut'),
  pop('pop', 'Pop'),
  chime('chime', 'Chime'),
  woodTap('woodTap', 'Ketuk Kayu'),
  coin('coin', 'Koin'),
  meow('meow', 'Meong'),
  celebration('celebration', 'Perayaan'),
  whoosh('whoosh', 'Whoosh');

  const FeedbackSound(this.id, this.label);

  final String id;
  final String label;

  String localizedLabel({required bool isEn}) {
    if (!isEn) return label;
    return switch (this) {
      FeedbackSound.off => 'Off',
      FeedbackSound.softTick => 'Soft Tick',
      FeedbackSound.pop => 'Pop',
      FeedbackSound.chime => 'Chime',
      FeedbackSound.woodTap => 'Wood Tap',
      FeedbackSound.coin => 'Coin',
      FeedbackSound.meow => 'Meow',
      FeedbackSound.celebration => 'Celebration',
      FeedbackSound.whoosh => 'Whoosh',
    };
  }

  static FeedbackSound fromId(String? id) {
    return FeedbackSound.values.firstWhere(
      (e) => e.id == id,
      orElse: () => FeedbackSound.softTick,
    );
  }
}

class ComponentFeedbackSetting {
  const ComponentFeedbackSetting({
    required this.haptic,
    required this.sound,
  });

  final HapticStrength haptic;
  final FeedbackSound sound;

  ComponentFeedbackSetting copyWith({
    HapticStrength? haptic,
    FeedbackSound? sound,
  }) {
    return ComponentFeedbackSetting(
      haptic: haptic ?? this.haptic,
      sound: sound ?? this.sound,
    );
  }

  Map<String, String> toJson() => {
        'haptic': haptic.id,
        'sound': sound.id,
      };

  static ComponentFeedbackSetting fromJson(
    Map<String, dynamic> json,
    ComponentFeedbackSetting fallback,
  ) {
    return ComponentFeedbackSetting(
      haptic: json['haptic'] is String
          ? HapticStrength.fromId(json['haptic'] as String)
          : fallback.haptic,
      sound: json['sound'] is String
          ? FeedbackSound.fromId(json['sound'] as String)
          : fallback.sound,
    );
  }
}

class FeedbackConfig {
  const FeedbackConfig({
    this.masterHapticEnabled = true,
    this.masterSoundEnabled = true,
    required this.components,
  });

  final bool masterHapticEnabled;
  final bool masterSoundEnabled;
  final Map<FeedbackComponent, ComponentFeedbackSetting> components;

  static final Map<FeedbackComponent, ComponentFeedbackSetting> defaultMap = {
    FeedbackComponent.button: const ComponentFeedbackSetting(
      haptic: HapticStrength.light,
      sound: FeedbackSound.pop,
    ),
    FeedbackComponent.iconButton: const ComponentFeedbackSetting(
      haptic: HapticStrength.selection,
      sound: FeedbackSound.softTick,
    ),
    FeedbackComponent.chip: const ComponentFeedbackSetting(
      haptic: HapticStrength.selection,
      sound: FeedbackSound.woodTap,
    ),
    FeedbackComponent.navTab: const ComponentFeedbackSetting(
      haptic: HapticStrength.selection,
      sound: FeedbackSound.whoosh,
    ),
    FeedbackComponent.fab: const ComponentFeedbackSetting(
      haptic: HapticStrength.medium,
      sound: FeedbackSound.chime,
    ),
    FeedbackComponent.toggle: const ComponentFeedbackSetting(
      haptic: HapticStrength.light,
      sound: FeedbackSound.softTick,
    ),
    FeedbackComponent.transaction: const ComponentFeedbackSetting(
      haptic: HapticStrength.medium,
      sound: FeedbackSound.coin,
    ),
    FeedbackComponent.goal: const ComponentFeedbackSetting(
      haptic: HapticStrength.medium,
      sound: FeedbackSound.celebration,
    ),
  };

  factory FeedbackConfig.defaults() {
    return FeedbackConfig(
      masterHapticEnabled: true,
      masterSoundEnabled: true,
      components: Map.unmodifiable(defaultMap),
    );
  }

  ComponentFeedbackSetting settingFor(FeedbackComponent component) {
    return components[component] ?? defaultMap[component]!;
  }

  FeedbackConfig copyWith({
    bool? masterHapticEnabled,
    bool? masterSoundEnabled,
    Map<FeedbackComponent, ComponentFeedbackSetting>? components,
  }) {
    return FeedbackConfig(
      masterHapticEnabled: masterHapticEnabled ?? this.masterHapticEnabled,
      masterSoundEnabled: masterSoundEnabled ?? this.masterSoundEnabled,
      components: components ?? this.components,
    );
  }

  Map<String, dynamic> toJson() => {
        'masterHapticEnabled': masterHapticEnabled,
        'masterSoundEnabled': masterSoundEnabled,
        'components': {
          for (final entry in components.entries)
            entry.key.id: entry.value.toJson(),
        },
      };

  static FeedbackConfig fromJson(Map<String, dynamic> json) {
    final rawComponents = json['components'];
    final map = <FeedbackComponent, ComponentFeedbackSetting>{
      ...defaultMap,
    };
    if (rawComponents is Map) {
      for (final component in FeedbackComponent.values) {
        final raw = rawComponents[component.id];
        if (raw is Map<String, dynamic>) {
          map[component] = ComponentFeedbackSetting.fromJson(
            raw,
            defaultMap[component]!,
          );
        }
      }
    }
    return FeedbackConfig(
      masterHapticEnabled: json['masterHapticEnabled'] is bool
          ? json['masterHapticEnabled'] as bool
          : true,
      masterSoundEnabled: json['masterSoundEnabled'] is bool
          ? json['masterSoundEnabled'] as bool
          : true,
      components: Map.unmodifiable(map),
    );
  }
}

class FeedbackConfigNotifier extends Notifier<FeedbackConfig> {
  static const _kPrefsKey = 'mihuu_feedback_config_v1';
  bool _hasLocalEdit = false;

  @override
  FeedbackConfig build() {
    _load();
    return FeedbackConfig.defaults();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_hasLocalEdit || !ref.mounted) return;
    final raw = prefs.getString(_kPrefsKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> && !_hasLocalEdit && ref.mounted) {
        state = FeedbackConfig.fromJson(decoded);
      }
    } on Object {
      // Keep defaults if stored JSON is corrupted.
    }
  }

  Future<void> _save(FeedbackConfig next) async {
    _hasLocalEdit = true;
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPrefsKey, jsonEncode(next.toJson()));
  }

  Future<void> setMasterHapticEnabled(bool enabled) async {
    await _save(state.copyWith(masterHapticEnabled: enabled));
  }

  Future<void> setMasterSoundEnabled(bool enabled) async {
    await _save(state.copyWith(masterSoundEnabled: enabled));
  }

  Future<void> setComponentHaptic(
    FeedbackComponent component,
    HapticStrength haptic,
  ) async {
    final updated = Map<FeedbackComponent, ComponentFeedbackSetting>.from(
      state.components,
    );
    updated[component] = state.settingFor(component).copyWith(haptic: haptic);
    await _save(state.copyWith(components: Map.unmodifiable(updated)));
  }

  Future<void> setComponentSound(
    FeedbackComponent component,
    FeedbackSound sound,
  ) async {
    final updated = Map<FeedbackComponent, ComponentFeedbackSetting>.from(
      state.components,
    );
    updated[component] = state.settingFor(component).copyWith(sound: sound);
    await _save(state.copyWith(components: Map.unmodifiable(updated)));
  }

  Future<void> resetDefaults() async {
    await _save(FeedbackConfig.defaults());
  }
}

final feedbackConfigProvider =
    NotifierProvider<FeedbackConfigNotifier, FeedbackConfig>(
  FeedbackConfigNotifier.new,
);
