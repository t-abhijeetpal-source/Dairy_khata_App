import 'package:flutter/material.dart';

/// Consistent top bar: minimal, M3 surface tint, optional leading.
class DairyAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DairyAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.centerTitle = true,
    this.leading,
  }) : assert(
          title != null || titleWidget != null,
          'Provide title or titleWidget',
        );

  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final bool centerTitle;
  final Widget? leading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
    );
    return AppBar(
      leading: leading,
      centerTitle: centerTitle,
      title: titleWidget ??
          Text(
            title!,
            style: titleStyle,
          ),
      actions: actions,
      shape: Border(
        bottom: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
    );
  }
}
