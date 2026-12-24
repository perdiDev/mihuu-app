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
    this.assetPath,
    this.happyEyes = false,
  });

  final String key;
  final String label;
  final String subtitle;
  final int backgroundHex;
  final int accentHex;
  final int earHex;
  final bool darkEyes;
  final String? assetPath;
  final bool happyEyes;
}

const List<MihuuAppIconOption> mihuuAppIconOptions = [
  MihuuAppIconOption(
    key: 'minimal',
    label: 'Mihuu Klasik',
    subtitle: 'Ikon aktif saat ini',
    backgroundHex: 0xFFFDF1E8,
    accentHex: 0xFFD9956C,
    earHex: 0xFFF4B6C2,
    darkEyes: true,
    assetPath: 'assets/images/app_icon.jpg',
    happyEyes: true,
  ),
  MihuuAppIconOption(
    key: 'pastel',
    label: 'Kucing Sakura',
    subtitle: 'Pink lembut bermekaran',
    backgroundHex: 0xFFFFF0F3,
    accentHex: 0xFFF2A7B8,
    earHex: 0xFFFFD6E0,
    darkEyes: true,
    assetPath: 'assets/images/icon_pastel.jpg',
    happyEyes: true,
  ),
  MihuuAppIconOption(
    key: 'night',
    label: 'Kucing Bulan',
    subtitle: 'Tidur di bulan sabit',
    backgroundHex: 0xFF1F2235,
    accentHex: 0xFFF6D27E,
    earHex: 0xFFE8A0A8,
    darkEyes: true,
    assetPath: 'assets/images/icon_night.jpg',
    happyEyes: false,
  ),
  MihuuAppIconOption(
    key: 'comic',
    label: 'Kucing Keren',
    subtitle: 'Kacamata mint ceria',
    backgroundHex: 0xFFFFF3B0,
    accentHex: 0xFF3A3A3D,
    earHex: 0xFF7AE5C2,
    darkEyes: false,
    assetPath: 'assets/images/icon_comic.jpg',
    happyEyes: true,
  ),
  MihuuAppIconOption(
    key: 'cloud',
    label: 'Kucing Awan',
    subtitle: 'Pelangi di langit biru',
    backgroundHex: 0xFFEBF5FF,
    accentHex: 0xFF8FB8E6,
    earHex: 0xFFE3C8F7,
    darkEyes: true,
    assetPath: 'assets/images/icon_cloud.jpg',
    happyEyes: false,
  ),
  MihuuAppIconOption(
    key: 'journal',
    label: 'Kucing Kopi',
    subtitle: 'Santai bareng secangkir',
    backgroundHex: 0xFFF5EFE6,
    accentHex: 0xFF7DA284,
    earHex: 0xFFD8E4D8,
    darkEyes: true,
    assetPath: 'assets/images/icon_journal.jpg',
    happyEyes: true,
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
