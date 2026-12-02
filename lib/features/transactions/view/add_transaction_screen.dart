import 'package:material_ui/material_ui.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/features/transactions/view/widgets/transaction_form.dart';
import 'package:finora/shared/widgets/appbar.dart';

class AddTransactionScreen extends StatelessWidget {
  const AddTransactionScreen({super.key, this.initialType});

  final TransactionType? initialType;

  @override
  Widget build(BuildContext context) {
    final title = switch (initialType) {
      TransactionType.income => 'Add Income',
      TransactionType.expense => 'Add Expense',
      _ => 'Add Transaction',
    };

    return Scaffold(
      appBar: MAppBar(
        showBackArrow: true,
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: SingleChildScrollView(
        child: MTransactionForm(
          isEditing: false,
          initialType: initialType,
        ),
      ),
    );
  }
}
