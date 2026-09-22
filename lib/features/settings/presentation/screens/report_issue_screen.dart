// lib/features/settings/presentation/screens/report_issue_screen.dart

import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ReportIssueScreen extends ConsumerStatefulWidget {
  const ReportIssueScreen({super.key});

  @override
  ConsumerState<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends ConsumerState<ReportIssueScreen> {
  final _descriptionController = TextEditingController();
  // Chiavi stabili indipendenti dalla lingua (usate anche nel corpo email).
  static const List<String> _categoryKeys = [
    'technical',
    'feature',
    'suggestion',
    'other',
  ];
  String _selectedCategory = 'technical';
  bool _attachDebugInfo = true;

  String _categoryLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'feature':
        return l10n.supportCategoryFeature;
      case 'suggestion':
        return l10n.supportCategorySuggestion;
      case 'other':
        return l10n.supportCategoryOther;
      case 'technical':
      default:
        return l10n.supportCategoryTechnical;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _sendSupportEmail() async {
    final l10n = AppLocalizations.of(context)!;
    final categoryLabel = _categoryLabel(l10n, _selectedCategory);
    // 1. Raccogli i dati di debug
    final packageInfo = await PackageInfo.fromPlatform();
    final appVersion = packageInfo.version;
    final buildNumber = packageInfo.buildNumber;
    final os = Platform.operatingSystem;
    final osVersion = Platform.operatingSystemVersion;
    final userId = ref.read(userProvider)?.uid ?? "Guest";
    final isPro = ref.read(isProUserProvider);
    final userMessage = _descriptionController.text.trim();

    String debugInfo = "";
    if (_attachDebugInfo) {
      debugInfo =
          """
      -------------------------------------------
      Non modificare le informazioni sottostanti.
      App Version: $appVersion ($buildNumber)
      OS: $os $osVersion
      User ID: $userId
      Is Pro: $isPro
      Categoria: $categoryLabel
      -------------------------------------------
      """;
    }

    final String emailBody =
        """
    Descrivi qui il tuo problema o suggerimento:

    $userMessage
    
    $debugInfo
    """;

    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      // path: 'tuo.supporto@esempio.com', // <-- INSERISCI LA TUA EMAIL REALE
      path: 'frasar86@gmail.com',
      query:
          'subject=${Uri.encodeComponent('Supporto Glufri: [$categoryLabel]')}&body=${Uri.encodeComponent(emailBody)}',
    );

    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        throw 'Could not launch $emailLaunchUri';
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.reportIssueEmailError),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.contactSupportTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.reportIssueChooseCategory,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              items: _categoryKeys
                  .map(
                    (key) => DropdownMenuItem(
                      value: key,
                      child: Text(_categoryLabel(l10n, key)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedCategory = value);
              },
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),

            const SizedBox(height: 24),
            Text(
              l10n.reportIssueDescribe,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 8,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: l10n.reportIssueDescribeHint,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: Text(l10n.reportIssueAttachDebug),
              subtitle: Text(l10n.reportIssueAttachDebugSubtitle),
              value: _attachDebugInfo,
              onChanged: (value) => setState(() => _attachDebugInfo = value),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _sendSupportEmail,
              child: Text(l10n.reportIssueSendEmail),
            ),
          ],
        ),
      ),
    );
  }
}
