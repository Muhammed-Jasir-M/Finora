import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/shared/widgets/text_form_field.dart';

class SettingsProfileSection extends StatelessWidget {
  const SettingsProfileSection({
    super.key,
    required this.userName,
    required this.isEditing,
    required this.nameController,
    required this.onNameChanged,
    required this.onStartEdit,
    required this.onCancelEdit,
    required this.onSave,
  });

  final String userName;
  final bool isEditing;
  final TextEditingController nameController;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onStartEdit;
  final VoidCallback onCancelEdit;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final hasSavedName = userName.trim().isNotEmpty;
    final showEditor = !hasSavedName || isEditing;

    if (showEditor) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MTextFormField(
            controller: nameController,
            label: 'Name',
            hintText: 'Enter your name',
            prefixIcon: Icons.person_outline,
            onChanged: onNameChanged,
          ),
          const SizedBox(height: MSizes.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (hasSavedName) ...[
                TextButton.icon(
                  onPressed: onCancelEdit,
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: const Text('Cancel'),
                ),
                const SizedBox(width: MSizes.sm),
              ],
              FilledButton.icon(
                onPressed: nameController.text.trim().isEmpty ||
                        nameController.text.trim() == userName
                    ? null
                    : onSave,
                icon: const Icon(Icons.check_rounded, size: 16),
                label: const Text('Save'),
              ),
            ],
          ),
        ],
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onStartEdit,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 4.0,
            vertical: 4.0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Name',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.color
                                ?.withValues(alpha: 0.7),
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userName.trim(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onStartEdit,
                tooltip: 'Edit name',
                icon: const Icon(
                  Icons.edit_outlined,
                  color: MColors.secondary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
