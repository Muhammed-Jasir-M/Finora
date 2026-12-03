import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';

class MilestoneCelebrationDialog extends StatelessWidget {
  const MilestoneCelebrationDialog({
    super.key,
    required this.goalTitle,
    required this.milestone,
  });

  final String goalTitle;
  final int milestone;

  static Future<void> show(
    BuildContext context, {
    required String goalTitle,
    required int milestone,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => MilestoneCelebrationDialog(
        goalTitle: goalTitle,
        milestone: milestone,
      ),
    );
  }

  String get _headline {
    return switch (milestone) {
      100 => 'Goal Completed!',
      75 => 'Almost There — 75%!',
      50 => 'Halfway There — 50%!',
      _ => 'Great Start — 25%!',
    };
  }

  String get _subtitle {
    return switch (milestone) {
      100 => 'You reached 100% of "$goalTitle". Amazing discipline!',
      75 => 'You have saved 75% toward "$goalTitle". Only a quarter left!',
      50 => 'You are halfway to "$goalTitle". Keep the momentum going!',
      _ => 'You hit your first 25% milestone for "$goalTitle"!',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isComplete = milestone >= 100;
    final accent = isComplete ? MColors.incomeGreen : MColors.primary;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MSizes.borderRadiusXl),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isComplete ? Icons.emoji_events_rounded : Icons.celebration_rounded,
              color: accent,
              size: 38,
            ),
          ),
          const SizedBox(height: MSizes.md),
          Text(
            _headline,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: MSizes.xs),
          Text(
            _subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Keep Going'),
          ),
        ),
      ],
    );
  }
}
