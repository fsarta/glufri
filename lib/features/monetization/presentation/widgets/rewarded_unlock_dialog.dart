import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/monetization/presentation/providers/rewarded_ad_manager.dart';
import 'package:glufri/features/monetization/presentation/screens/upsell_screen.dart';

/// Dialog pulito che permette all'utente Free di sbloccare gratis una funzione
/// guardando un breve video Rewarded, oppure di passare a Glufri Pro.
Future<void> showRewardedUnlockDialog(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String description,
  required VoidCallback onUnlocked,
}) {
  ref.read(rewardedAdManagerProvider).loadAd();
  return showDialog<void>(
    context: context,
    builder: (ctx) => _RewardedUnlockDialog(
      title: title,
      description: description,
      onUnlocked: onUnlocked,
    ),
  );
}

class _RewardedUnlockDialog extends ConsumerStatefulWidget {
  final String title;
  final String description;
  final VoidCallback onUnlocked;

  const _RewardedUnlockDialog({
    required this.title,
    required this.description,
    required this.onUnlocked,
  });

  @override
  ConsumerState<_RewardedUnlockDialog> createState() =>
      _RewardedUnlockDialogState();
}

class _RewardedUnlockDialogState extends ConsumerState<_RewardedUnlockDialog> {
  bool _isShowingAd = false;

  Future<void> _watchAd() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isShowingAd = true);
    final earned = await ref
        .read(rewardedAdManagerProvider)
        .showAdIfAvailable();
    if (!mounted) return;
    setState(() => _isShowingAd = false);

    if (earned) {
      Navigator.of(context).pop();
      widget.onUnlocked();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.rewardedAdUnavailable)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AlertDialog(
      icon: Icon(
        Icons.ondemand_video_rounded,
        size: 36,
        color: theme.colorScheme.primary,
      ),
      title: Text(widget.title, textAlign: TextAlign.center),
      content: Text(widget.description, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton.icon(
              icon: _isShowingAd
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.play_circle_outline),
              label: Text(l10n.rewardedWatchVideoAction),
              onPressed: _isShowingAd ? null : _watchAd,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.workspace_premium_outlined),
              label: Text(l10n.upsellUpgradeBanner),
              onPressed: _isShowingAd
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const UpsellScreen()),
                      );
                    },
            ),
            TextButton(
              onPressed: _isShowingAd ? null : () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ],
    );
  }
}

/// Dialog informativo quando l'utente Free raggiunge il limite di liste o preferiti.
Future<void> showFreeLimitDialog(
  BuildContext context, {
  required String title,
  required String body,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx)!;
      return AlertDialog(
        icon: Icon(
          Icons.workspace_premium_outlined,
          size: 36,
          color: Theme.of(ctx).colorScheme.primary,
        ),
        title: Text(title, textAlign: TextAlign.center),
        content: Text(body, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const UpsellScreen()),
              );
            },
            child: Text(l10n.upsellUpgradeBanner),
          ),
        ],
      );
    },
  );
}
