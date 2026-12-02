import 'package:material_ui/material_ui.dart';
import 'package:finora/core/utils/money_format.dart';

class MPriceInfoTextWithIcon extends StatelessWidget {
  const MPriceInfoTextWithIcon({
    super.key,
    required this.title,
    required this.amount,
  });

  final String title, amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.white70,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: MoneyFormat.tabularStyle(
            const TextStyle(
              fontSize: 15,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
