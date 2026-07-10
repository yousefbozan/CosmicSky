import 'package:flutter/material.dart';
import 'package:stardust/core/localization/stardust_localizations.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text(context.l10n.text('profileScreen'))),
    );
  }
}
