import 'dart:typed_data';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';

/// Displays a child's photo from uploaded bytes or bundled assets, with optional
/// privacy blur for unverified reports.
class ChildAvatar extends StatelessWidget {
  const ChildAvatar({
    super.key,
    required this.assetPath,
    this.uploadedBytes,
    this.width,
    this.height,
    this.borderRadius = 16,
    this.blurForPrivacy = false,
  });

  final String assetPath;
  final Uint8List? uploadedBytes;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool blurForPrivacy;

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;
    if (uploadedBytes != null) {
      imageWidget = Image.memory(
        uploadedBytes!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallback(),
      );
    } else {
      imageWidget = Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }

    if (blurForPrivacy) {
      imageWidget = Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: imageWidget,
          ),
          Container(
            color: ShishoraColors.navyBackground.withValues(alpha: 0.45),
            alignment: Alignment.center,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield_outlined, color: ShishoraColors.white, size: 24),
                SizedBox(height: 4),
                Text(
                  'Privacy Protected',
                  style: TextStyle(
                    color: ShishoraColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: imageWidget,
      ),
    );
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: ShishoraColors.purpleElevated,
      alignment: Alignment.center,
      child: const Icon(
        Icons.child_care_rounded,
        color: ShishoraColors.orange,
        size: 32,
      ),
    );
  }
}
