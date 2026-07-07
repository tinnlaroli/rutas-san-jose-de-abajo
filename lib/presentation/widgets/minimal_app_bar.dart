import 'package:flutter/material.dart';

import '../../core/constants.dart';

class MinimalAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MinimalAppBar({
    super.key,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
  });

  final Widget? leading;
  final List<Widget> actions;
  final bool automaticallyImplyLeading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      title: const SizedBox.shrink(),
      toolbarHeight: kToolbarHeight,
      backgroundColor: colorCanvas,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      actions: actions,
    );
  }
}
