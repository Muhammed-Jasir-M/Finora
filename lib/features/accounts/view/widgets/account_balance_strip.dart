import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/accounts/view/account_detail_screen.dart';
import 'package:finora/features/accounts/view/manage_accounts_screen.dart';
import 'package:finora/features/accounts/view/widgets/account_card.dart';

class AccountBalanceStrip extends StatelessWidget {
  const AccountBalanceStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    return BlocBuilder<AccountBloc, AccountState>(
      builder: (context, state) {
        if (state is! AccountLoaded || state.accounts.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Accounts',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    MHelperFunctions.navigateToScreen(
                      context,
                      const ManageAccountsScreen(),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Manage',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: MColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: MSizes.sm),
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: state.accounts.length,
                separatorBuilder: (_, __) => const SizedBox(width: MSizes.sm),
                itemBuilder: (context, index) {
                  final account = state.accounts[index];
                  final balance = state.balanceFor(account.id);
                  return AccountCard(
                    account: account,
                    balance: balance,
                    compact: true,
                    onTap: () {
                      MHelperFunctions.navigateToScreen(
                        context,
                        AccountDetailScreen(accountId: account.id),
                      );
                    },
                  );
                },
              ),
            ),
            if (state.accounts.length > 2)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Swipe to see all ${state.accounts.length} accounts',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: inkSecondary,
                        fontSize: 11,
                      ),
                ),
              ),
          ],
        );
      },
    );
  }
}
