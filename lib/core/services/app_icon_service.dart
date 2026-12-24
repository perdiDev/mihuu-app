import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents one of the 6 selectable Mihuu home screen launcher icons.
class MihuuAppIconOption {
  const MihuuAppIconOption({
    required this.key,
    required this.label,
    required this.subtitle,
    required this.backgroundHex,
    required this.accentHex,
    required this.earHex,
    required this.darkEyes,
  });

  final String key;
  final String label;
  final String subtitle;
  final int backgroundHex;
  final int accentHex;
  final int earHex;
  final bool darkEyes;
}

const List<MihuuAppIconOption> mihuuAppIconOptions = [
  MihuuAppIconOption(
    key: 'minimal',
    label: 'Minimal',
    subtitle: 'Bersih & modern',
    backgroundHex: 0xFFF4F6F4,
    accentHex: 0xFF2E6F4E,
    earHex: 0xFF8AB89E,
    darkEyes: true,
  ),
  MihuuAppIconOption(
    key: 'pastel',
    label: 'Kucing Pastel',
    subtitle: 'Krem pink hangat',
    backgroundHex: 0xFFFFF0F3,
    accentHex: 0xFFE58C9E,
    earHex: 0xFFF9C6D0,
    darkEyes: true,
  ),
  MihuuAppIconOption(
    key: 'night',
    label: 'Kucing Malam',
    subtitle: 'Indigo emas bulan',
    backgroundHex: 0xFF1F2235,
    accentHex: 0xFFF2C96B,
    earHex: 0xFF3E4466,
    darkEyes: false,
  ),
  MihuuAppIconOption(
    key: 'comic',
    label: 'Pop Komik',
    subtitle: 'Kuning mint ceria',
    backgroundHex: 0xFFFFF3B0,
    accentHex: 0xFF1E1E1E,
    earHex: 0xFF7AE5C2,
    darkEyes: true,
  ),
  MihuuAppIconOption(
    key: 'cloud',
    label: 'Awan Kapas',
    subtitle: 'Biru bayi lembut',
    backgroundHex: 0xFFEBF5FF,
    accentHex: 0xFF7AA7D9,
    earHex: 0xFFD6C8F7,
    darkEyes: true,
  ),
  MihuuAppIconOption(
    key: 'journal',
    label: 'Buku Jurnal',
    subtitle: 'Beige sage estetik',
    backgroundHex: 0xFFF5EFE6,
    accentHex: 0xFF6B8F71,
    earHex: 0xFFC5D5C5,
    darkEyes: true,
  ),
];

/// Changes the Android launcher icon via activity-alias switching.
class AppIconService {
  const AppIconService();

  static const _channel = MethodChannel('com.perdi.mihuu/app_icon');

  Future<bool> setIcon(String iconKey) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'setIcon',
        {'iconKey': iconKey},
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}

final appIconServiceProvider = Provider<AppIconService>((ref) {
  return const AppIconService();
});
