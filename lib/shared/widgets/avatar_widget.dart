import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';

class AvatarWidget extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;
  final Color? backgroundColor;
  final bool showStatus;
  final bool isOnline;
  final VoidCallback? onTap;

  const AvatarWidget({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 44,
    this.backgroundColor,
    this.showStatus = false,
    this.isOnline = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final initials = AppUtils.getInitials(name);
    final bgColor = backgroundColor ?? _colorFromName(name);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: imageUrl == null
                  ? LinearGradient(
                      colors: [bgColor, bgColor.withOpacity(0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              image: imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(imageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
              border: Border.all(
                color: AppColors.glassBorder,
                width: 2,
              ),
            ),
            child: imageUrl == null
                ? Center(
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontSize: size * 0.35,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  )
                : null,
          ),
          if (showStatus)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: size * 0.28,
                height: size * 0.28,
                decoration: BoxDecoration(
                  color: isOnline ? AppColors.success : AppColors.textMuted,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.backgroundDark, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _colorFromName(String name) {
    const colors = [
      AppColors.primary,
      AppColors.accent,
      AppColors.engineering,
      AppColors.design,
      AppColors.marketing,
      AppColors.hr,
      AppColors.finance,
      AppColors.sales,
      AppColors.info,
    ];
    final index = name.codeUnits.fold(0, (a, b) => a + b) % colors.length;
    return colors[index];
  }
}
