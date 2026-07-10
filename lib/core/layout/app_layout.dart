import 'package:flutter/widgets.dart';

abstract final class AppLayout {
  static const double bottomNavigationHeight = 76;
  static const double compactWidth = 370;
  static double mainScreenBottomPadding(BuildContext context) =>
      bottomNavigationHeight + MediaQuery.viewPaddingOf(context).bottom + 32;
  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compactWidth;
}
