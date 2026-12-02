import 'package:material_ui/material_ui.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/transactions/view/widgets/transaction_form.dart';
import 'package:finora/shared/widgets/appbar.dart';

class EditTransactionScreen extends StatelessWidget {
  const EditTransactionScreen({
    super.key,
    required this.transaction,
  });

  final TransactionModel transaction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MAppBar(
        showBackArrow: true,
        title: Text(
          'Edit Transaction',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: SingleChildScrollView(
        child: MTransactionForm(
          isEditing: true,
          transaction: transaction,
        ),
      ),
    );
  }
}
