import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../providers/update_provider.dart';
import '../theme/app_theme.dart';
import 'grouped.dart';
import 'pressable.dart';

/// Offers a newer version of the app and shows its download. Takes no space
/// when there is none.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(updateProvider);
    if (update == null) return const SizedBox.shrink();

    final p = context.palette;
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(updateProvider.notifier);
    final progress = update.progress;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          IconTile(
            icon: CupertinoIcons.arrow_down_circle_fill,
            color: p.accent,
            size: 36,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  progress != null
                      ? l10n.updateDownloading(progress)
                      : update.failed
                      ? l10n.updateFailed
                      : l10n.updateAvailable,
                  style: figures(
                    AppText.subheadline,
                  ).copyWith(color: p.label, fontWeight: FontWeight.w600),
                ),
                if (progress != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4, right: 8),
                    child: LinearProgressIndicator(
                      value: progress / 100,
                      backgroundColor: p.fill,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  )
                else
                  Text(
                    l10n.updateVersion(update.version),
                    style: AppText.footnote.copyWith(color: p.secondaryLabel),
                  ),
              ],
            ),
          ),
          if (progress == null) ...[
            Semantics(
              button: true,
              child: Pressable(
                onTap: controller.install,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  child: Text(
                    update.failed ? l10n.tryAgain : l10n.updateNow,
                    style: AppText.subheadline.copyWith(
                      color: p.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            Semantics(
              button: true,
              label: l10n.updateDismiss,
              child: Pressable(
                onTap: controller.dismiss,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(
                    CupertinoIcons.xmark,
                    size: 17,
                    color: p.secondaryLabel,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
