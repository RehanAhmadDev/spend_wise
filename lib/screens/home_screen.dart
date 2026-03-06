import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/auto_flip_card.dart';
import 'add_transaction_screen.dart';
import 'manage_categories_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<TransactionProvider>().loadTransactions());
  }

  Future<void> _showEditBudgetDialog(BuildContext context, double currentBudget) async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final TextEditingController budgetController = TextEditingController(text: currentBudget.toStringAsFixed(0));

    return showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black54 : Colors.grey.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: 5,
                )
              ]
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B4371).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF3B4371), size: 36),
              ),
              const SizedBox(height: 20),

              Text("Set Monthly Budget", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
              const SizedBox(height: 8),
              Text("How much do you plan to spend this month?", textAlign: TextAlign.center, style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 14)),

              const SizedBox(height: 25),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: isDark ? Colors.transparent : Colors.grey.shade300),
                ),
                child: TextField(
                  controller: budgetController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    prefixText: "Rs. ",
                    prefixStyle: TextStyle(fontSize: 20, color: const Color(0xFF3B4371).withOpacity(0.8), fontWeight: FontWeight.bold),
                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: Text("Cancel", style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final newBudget = double.tryParse(budgetController.text);
                        if (newBudget != null && newBudget > 0) {
                          context.read<TransactionProvider>().updateBudget(newBudget);
                        }
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B4371),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 5,
                        shadowColor: const Color(0xFF3B4371).withOpacity(0.4),
                      ),
                      child: const Text("Save", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, int id, String title) async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Delete Record?", style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        content: Text("Are you sure you want to delete '$title'?", style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[700])),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              context.read<TransactionProvider>().removeTransaction(id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Record deleted successfully"), duration: Duration(seconds: 1)),
              );
            },
            child: const Text("Delete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDateRange(BuildContext context, TransactionProvider provider) async {
    final theme = Theme.of(context);

    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: provider.startDate != null && provider.endDate != null
          ? DateTimeRange(start: provider.startDate!, end: provider.endDate!)
          : null,
      builder: (context, child) {
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: const Color(0xFF3B4371),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      provider.setDateRange(picked.start, picked.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final cardBgColor = theme.cardColor;

    final double actualPercentage = provider.monthlyBudget > 0
        ? (provider.totalExpense / provider.monthlyBudget) * 100
        : 0.0;

    final bool isOverBudget = actualPercentage > 100;
    final bool isFilterActive = provider.startDate != null && provider.endDate != null;

    String dateFilterText = "";
    if (isFilterActive) {
      final startStr = DateFormat('MMM dd').format(provider.startDate!);
      final endStr = DateFormat('MMM dd').format(provider.endDate!);
      dateFilterText = "$startStr - $endStr";
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leading: IconButton(
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(Icons.filter_alt_rounded, color: isDark ? Colors.white : Colors.black87, size: 28),
              if (isFilterActive)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.scaffoldBackgroundColor, width: 2),
                    ),
                    constraints: const BoxConstraints(minWidth: 12, minHeight: 12),
                  ),
                )
            ],
          ),
          onPressed: () => _selectDateRange(context, provider),
        ),
        title: Column(
          children: [
            Text('Welcome Back!', style: TextStyle(fontSize: 12, color: subtitleColor, fontWeight: FontWeight.normal)),
            Text('SpendWise', style: TextStyle(fontWeight: FontWeight.w800, color: textColor, fontSize: 22)),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.category_rounded, color: isDark ? Colors.white : Colors.black87),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ManageCategoriesScreen()),
              );
            },
          ),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return IconButton(
                icon: Icon(
                  themeProvider.isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                  color: themeProvider.isDarkMode ? Colors.amber : Colors.black87,
                ),
                onPressed: () => themeProvider.toggleTheme(),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),

      // Converted to CustomScrollView with Slivers for perfect responsiveness
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [

            // 1. AutoFlipping Card
            const SliverToBoxAdapter(
              child: AutoFlippingCard(),
            ),

            // 2. Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: cardBgColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: isDark ? Colors.black12 : Colors.grey.withOpacity(0.06), blurRadius: 15, offset: const Offset(0, 5))],
                  ),
                  child: TextField(
                    onChanged: (val) => context.read<TransactionProvider>().setSearchQuery(val),
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      hintText: "Search your transactions...",
                      hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF3B4371)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ),
            ),

            // 3. Budget Indicator
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text("Monthly Budget", style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 15)),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => _showEditBudgetDialog(context, provider.monthlyBudget),
                              child: Icon(Icons.edit_rounded, size: 18, color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                        Text(
                            isOverBudget ? "Over Budget! (${actualPercentage.toStringAsFixed(0)}%)" : "${actualPercentage.toStringAsFixed(1)}% Used",
                            style: TextStyle(
                                color: provider.budgetUsedPercentage > 0.8 ? Colors.redAccent : const Color(0xFF00B4D8),
                                fontWeight: FontWeight.bold
                            )
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Spent: Rs. ${provider.totalExpense.toStringAsFixed(0)}", style: TextStyle(fontSize: 12, color: subtitleColor, fontWeight: FontWeight.w600)),
                        Text("Limit: Rs. ${provider.monthlyBudget.toStringAsFixed(0)}", style: TextStyle(fontSize: 12, color: subtitleColor, fontWeight: FontWeight.w600)),
                      ],
                    ),

                    const SizedBox(height: 10),
                    TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: provider.budgetUsedPercentage),
                        duration: const Duration(milliseconds: 1000),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: value,
                              backgroundColor: isDark ? Colors.grey[800] : Colors.grey.shade200,
                              color: value > 0.8 ? Colors.redAccent : const Color(0xFF00B4D8),
                              minHeight: 8,
                            ),
                          );
                        }
                    ),
                  ],
                ),
              ),
            ),

            // 4. Header & Filter Chip
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Transactions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                    if (isFilterActive)
                      GestureDetector(
                        onTap: () => provider.clearDateFilter(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 14, color: Colors.redAccent),
                              const SizedBox(width: 6),
                              Text(
                                dateFilterText,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.redAccent),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.close_rounded, size: 14, color: Colors.redAccent),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // 5. Transactions List or Empty State
            if (provider.transactions.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: cardBgColor, shape: BoxShape.circle, boxShadow: [BoxShadow(color: isDark ? Colors.black12 : Colors.grey.withOpacity(0.05), blurRadius: 10)]),
                        child: Icon(Icons.receipt_long_rounded, size: 50, color: Colors.grey.shade500),
                      ),
                      const SizedBox(height: 15),
                      Text(isFilterActive ? "No records for selected dates." : "No records found.", style: TextStyle(color: subtitleColor, fontSize: 16, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final tx = provider.transactions[index];
                      final isIncome = tx.type == 'Income';

                      return TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: 1),
                        duration: Duration(milliseconds: 400 + (index * 50).clamp(0, 500)),
                        curve: Curves.easeOutQuart,
                        builder: (context, val, child) {
                          return Transform.translate(
                            offset: Offset(0, 30 * (1 - val)),
                            child: Opacity(opacity: val, child: child),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: cardBgColor,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [BoxShadow(color: isDark ? Colors.black12 : Colors.grey.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 5))]
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                    color: isIncome
                                        ? (isDark ? Colors.green.withOpacity(0.2) : Colors.green.shade50)
                                        : (isDark ? Colors.red.withOpacity(0.2) : Colors.red.shade50),
                                    borderRadius: BorderRadius.circular(16)
                                ),
                                child: Icon(isIncome ? Icons.south_west_rounded : Icons.north_east_rounded, color: isIncome ? Colors.green : Colors.redAccent, size: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(tx.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                                    const SizedBox(height: 4),
                                    Text("${tx.category} • ${tx.date}", style: TextStyle(fontSize: 12, color: subtitleColor, fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text("${isIncome ? '+' : '-'} Rs. ${tx.amount}", style: TextStyle(color: isIncome ? Colors.green : Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15)),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => AddTransactionScreen(transaction: tx),
                                            ),
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                              color: isDark ? Colors.grey[800] : Colors.grey.shade100,
                                              borderRadius: BorderRadius.circular(8)
                                          ),
                                          child: Icon(Icons.edit_rounded, size: 18, color: subtitleColor),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () => _confirmDelete(context, tx.id!, tx.title),
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                              color: isDark ? Colors.grey[800] : Colors.grey.shade100,
                                              borderRadius: BorderRadius.circular(8)
                                          ),
                                          child: Icon(Icons.delete_outline_rounded, size: 18, color: Colors.redAccent.withOpacity(0.8)),
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: provider.transactions.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}