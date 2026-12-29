// lib/features/settings/presentation/screens/report_issue_screen.dart

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/config/app_legal_config.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

enum _IssueCategory { technical, feature, suggestion, other }

class ReportIssueScreen extends ConsumerStatefulWidget {
  const ReportIssueScreen({super.key});

  @override
  ConsumerState<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends ConsumerState<ReportIssueScreen> {
  final _descriptionController = TextEditingController();
  _IssueCategory _selectedCategory = _IssueCategory.technical;
  bool _attachDebugInfo = true;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  String _categoryLabel(_IssueCategory category, AppLocalizations l10n) {
    return switch (category) {
      _IssueCategory.technical => l10n.reportCategoryTechnical,
      _IssueCategory.feature => l10n.reportCategoryFeature,
      _IssueCategory.suggestion => l10n.reportCategorySuggestion,
      _IssueCategory.other => l10n.reportCategoryOther,
    };
  }

  Future<void> _sendSupportEmail() async {
    final l10n = AppLocalizations.of(context)!;
    final categoryLabel = _categoryLabel(_selectedCategory, l10n);
    final packageInfo = await PackageInfo.fromPlatform();
    final appVersion = packageInfo.version;
    final buildNumber = packageInfo.buildNumber;
    final os = kIsWeb ? 'web' : Platform.operatingSystem;
    final osVersion = kIsWeb ? 'web' : Platform.operatingSystemVersion;
    final userId = ref.read(userProvider)?.uid ?? 'Guest';
    final isPro = ref.read(isProUserProvider);
    final userMessage = _descriptionController.text.trim();

    String debugInfo = '';
    if (_attachDebugInfo) {
      debugInfo =
          '''
-------------------------------------------
${l10n.reportIssueDebugNotice}
App Version: $appVersion ($buildNumber)
OS: $os $osVersion
User ID: $userId
Is Pro: $isPro
Category: $categoryLabel
-------------------------------------------
''';
    }

    final String emailBody =
        '''
${l10n.reportIssueEmailBodyIntro}

$userMessage

$debugInfo
''';

    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: AppLegalConfig.supportEmail,
      query:
          'subject=${Uri.encodeComponent(l10n.reportIssueEmailSubject(categoryLabel))}&body=${Uri.encodeComponent(emailBody)}',
    );

    try {
      final launched = await launchUrl(
        emailLaunchUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw Exception('Could not launch $emailLaunchUri');
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.reportIssueEmailError(AppLegalConfig.supportEmail),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportIssueTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.reportIssueCategoryPrompt,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<_IssueCategory>(
              initialValue: _selectedCategory,
              items: _IssueCategory.values
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(_categoryLabel(category, l10n)),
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
              l10n.reportIssueDescriptionPrompt,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 8,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: l10n.reportIssueDescriptionHint,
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
            FilledButton.icon(
              icon: const Icon(Icons.email_outlined),
              onPressed: _sendSupportEmail,
              label: Text(l10n.reportIssueSendButton),
            ),
          ],
        ),
      ),
    );
  }
}
