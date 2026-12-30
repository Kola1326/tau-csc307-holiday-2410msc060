import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_bar.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Kept in date order, newest first.
  final List<Transaction> _transactions = [];
  String? _category;
  TransactionType? _type;

  void _clearFilters() => setState(() {
        _category = null;
        _type = null;
      });

  Future<void> _add() async {
    // An old Undo must not run after the list has changed.
    ScaffoldMessenger.of(context).clearSnackBars();
    final created = await Navigator.of(context).push<Transaction>(
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );
    if (created == null || !mounted) return;

    setState(() {
      final index =
          _transactions.indexWhere((t) => !t.date.isAfter(created.date));
      _transactions.insert(
        index == -1 ? _transactions.length : index,
        created,
      );
    });

    // Never hide the item the user has just saved.
    if (!created.matches(_category, _type)) {
      _clearFilters();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Filters cleared to show the new transaction'),
        ),
      );
    }
  }

  void _delete(Transaction tx) {
    final index = _transactions.indexOf(tx);
    if (index == -1) return;
    setState(() => _transactions.removeAt(index));

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${tx.title}"'),
          persist: false, // close automatically even though it has an action
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (mounted) setState(() => _transactions.insert(index, tx));
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final income = totalFor(_transactions, TransactionType.income);
    final expense = totalFor(_transactions, TransactionType.expense);
    final balance = income - expense;
    final visible =
        _transactions.where((t) => t.matches(_category, _type)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            // Slivers let the summary scroll with the list on short screens.
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SummaryCard(
                          label: 'Balance',
                          value: formatMoney(balance),
                          icon: Icons.account_balance_wallet_outlined,
                          color: balance < 0
                              ? AppTheme.expense(context)
                              : Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: SummaryCard(
                                label: 'Income',
                                value: formatMoney(income),
                                icon: Icons.arrow_downward,
                                color: AppTheme.income(context),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: SummaryCard(
                                label: 'Expenses',
                                value: formatMoney(expense),
                                icon: Icons.arrow_upward,
                                color: AppTheme.expense(context),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        FilterBar(
                          category: _category,
                          type: _type,
                          onCategoryChanged: (v) =>
                              setState(() => _category = v),
                          onTypeChanged: (v) => setState(() => _type = v),
                        ),
                      ],
                    ),
                  ),
                ),
                if (visible.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      message: _transactions.isEmpty
                          ? 'No transactions yet. Tap Add to record one.'
                          : 'No transactions match this filter.',
                      onClearFilters:
                          _transactions.isEmpty ? null : _clearFilters,
                    ),
                  )
                else
                  SliverPadding(
                    // Bottom space keeps the last item clear of the button.
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    sliver: SliverList.separated(
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => TransactionTile(
                        key: ValueKey(visible[i].id),
                        transaction: visible[i],
                        onDelete: () => _delete(visible[i]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}
