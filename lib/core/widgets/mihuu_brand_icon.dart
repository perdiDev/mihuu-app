import 'package:material_ui/material_ui.dart';

import '../services/app_icon_service.dart';

/// Resolves the bundled image asset path for a given Mihuu launcher icon key.
String mihuuAppIconAssetForKey(String iconKey) {
  for (final option in mihuuAppIconOptions) {
    if (option.key == iconKey && option.assetPath != null) {
      return option.assetPath!;
    }
  }
  return 'assets/images/app_icon.jpg';
}

/// Renders the official Mihuu mascot app icon inside a clean squircle frame.
class MihuuBrandIcon extends StatelessWidget {
  const MihuuBrandIcon({
    super.key,
    this.iconKey = 'minimal',
    this.size = 48,
    this.borderRadius,
    this.showBorder = true,
  });

  final String iconKey;
  final double size;
  final double? borderRadius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius ?? size * 0.28);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: showBorder
            ? Border.all(
                color: colorScheme.primary.withValues(alpha: 0.2),
                width: 1,
              )
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        mihuuAppIconAssetForKey(iconKey),
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
