// lib/features/settings/presentation/screens/privacy_policy_screen.dart

import 'package:flutter/material.dart';
import 'package:glufri/core/config/app_legal_config.dart';
import 'package:glufri/core/l10n/app_localizations.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyPolicyTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: SelectableText(
          l10n.privacyPolicyBody(
            AppLegalConfig.dataControllerName,
            AppLegalConfig.privacyEmail,
          ),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
        ),
      ),
    );
  }
}
