import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/auto_flip_card.dart';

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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Column(
          children: const [
            Text('Welcome Back!', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.normal)),
            Text('My Finance Pro', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.black87, fontSize: 22)),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AutoFlippingCard(),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.06), blurRadius: 15, offset: const Offset(0, 5))],
                ),
                child: TextField(
                  onChanged: (val) => context.read<TransactionProvider>().setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: "Search your transactions...",
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                    prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF3B4371)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ),

            // Budget Indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Monthly Budget", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade800, fontSize: 15)),
                      Text("${(provider.budgetUsedPercentage * 100).toStringAsFixed(1)}% Used", 
                        style: TextStyle(color: provider.budgetUsedPercentage > 0.8 ? Colors.redAccent : const Color(0xFF00B4D8), fontWeight: FontWeight.bold)
                      ),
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
                          backgroundColor: Colors.grey.shade200,
                          color: value > 0.8 ? Colors.redAccent : const Color(0xFF00B4D8),
                          minHeight: 8,
                        ),
                      );
                    }
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 10),
            
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 5),
              child: Text("Recent Transactions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            ),

            // Transaction List
            Expanded(
              child: provider.transactions.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10)]),
                            child: Icon(Icons.receipt_long_rounded, size: 50, color: Colors.grey.shade300),
                          ),
                          const SizedBox(height: 15),
                          Text("No records found.", style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      itemCount: provider.transactions.length,
                      itemBuilder: (context, index) {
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
                              color: Colors.white, 
                              borderRadius: BorderRadius.circular(20), 
                              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 5))]
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isIncome ? Colors.green.shade50 : Colors.red.shade50, 
                                    borderRadius: BorderRadius.circular(16)
                                  ),
                                  child: Icon(isIncome ? Icons.south_west_rounded : Icons.north_east_rounded, color: isIncome ? Colors.green : Colors.redAccent, size: 24),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                                      const SizedBox(height: 4),
                                      Text("${tx.category} • ${tx.date}", style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text("${isIncome ? '+' : '-'} Rs. ${tx.amount}", style: TextStyle(color: isIncome ? Colors.green : Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15)),
                                    const SizedBox(height: 8),
                                    GestureDetector(
                                      onTap: () => context.read<TransactionProvider>().removeTransaction(tx.id!), 
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(8)
                                        ),
                                        child: Icon(Icons.delete_outline_rounded, size: 18, color: Colors.grey.shade500),
                                      ),
                                    )
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
