import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/update/app_update_service.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/shared/widgets/button.dart';

class AppUpdateDialog extends StatelessWidget {
  const AppUpdateDialog({
    super.key,
    required this.info,
    required this.onDownload,
  });

  final AppUpdateInfo info;
  final VoidCallback onDownload;

  static Future<bool> show(
    BuildContext context, {
    required AppUpdateInfo info,
    required VoidCallback onDownload,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AppUpdateDialog(
        info: info,
        onDownload: onDownload,
      ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final surface = isDark ? MColors.cardDark : MColors.cardLight;
    final border = isDark ? MColors.darkBorder : MColors.lightBorder;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    return Dialog(
      backgroundColor: surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(MSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: MColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.system_update_rounded,
                    color: MColors.primary,
                  ),
                ),
                const SizedBox(width: MSizes.sm + 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Update Available',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'v${info.currentVersion} → v${info.latestVersion}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: MColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (info.releaseNotes.isNotEmpty) ...[
              const SizedBox(height: MSizes.md),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 160),
                child: SingleChildScrollView(
                  child: Text(
                    info.releaseNotes,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: inkSecondary,
                          height: 1.4,
                        ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: MSizes.md),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: MColors.incomeGreen.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: MColors.incomeGreen.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 16,
                    color: MColors.incomeGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Updating keeps all your local transactions, accounts, and goals intact.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: MColors.incomeGreen,
                            fontWeight: FontWeight.w600,
                            fontSize: 11.5,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: MSizes.lg),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.schedule_rounded, size: 18),
                    label: const Text('Later'),
                  ),
                ),
                const SizedBox(width: MSizes.sm),
                Expanded(
                  flex: 2,
                  child: MButton(
                    icon: Icons.download_rounded,
                    btnTitle: 'Download',
                    width: double.infinity,
                    onTap: () {
                      Navigator.of(context).pop(true);
                      onDownload();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
