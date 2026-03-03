import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/theme_provider.dart'; // ⬅️ تھیم پرووائیڈر امپورٹ کیا ہے
import '../services/pdf_service.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food': return const Color(0xFFFF9800);
      case 'Transport': return const Color(0xFF2196F3);
      case 'Bills': return const Color(0xFFF44336);
      case 'Shopping': return const Color(0xFF9C27B0);
      default: return const Color(0xFF009688);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food': return Icons.restaurant_rounded;
      case 'Transport': return Icons.directions_car_rounded;
      case 'Bills': return Icons.receipt_long_rounded;
      case 'Shopping': return Icons.shopping_bag_rounded;
      default: return Icons.category_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final categoryData = provider.expenseByCategory;
    final totalExpense = provider.totalExpense;

    // ⬅️ تھیم ڈیٹا اور ڈائنیمک رنگ
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = theme.cardColor;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor, // ⬅️ ڈائنیمک بیک گراؤنڈ
      appBar: AppBar(
        title: Text('Analytics', style: TextStyle(fontWeight: FontWeight.w800, color: textColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent, size: 28),
            onPressed: () {
              PdfService.generateAndPrintPdf(provider.transactions);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: categoryData.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  color: cardColor, // ⬅️ ڈائنیمک کارڈ کلر
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.1), blurRadius: 20)]
              ),
              child: Icon(Icons.pie_chart_outline_rounded, size: 80, color: isDark ? Colors.grey[700] : Colors.grey.shade300),
            ),
            const SizedBox(height: 20),
            Text("No expenses yet!", style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Add your expenses to see detailed analytics.", style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
          ],
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          // ٹوٹل خرچ والا بڑا کارڈ
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF3B4371), // یہ نیلا ہی رہے گا کیونکہ یہ برانڈنگ کلر ہے
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: const Color(0xFF3B4371).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
            ),
            child: Column(
              children: [
                const Text("Total Spent This Month", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Text("Rs. ${totalExpense.toStringAsFixed(0)}", style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          const SizedBox(height: 30),
          Text("Expense Breakdown", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)),
          const SizedBox(height: 16),

          ...categoryData.entries.map((entry) {
            final percentage = totalExpense > 0 ? (entry.value / totalExpense) : 0.0;
            final catColor = _getCategoryColor(entry.key);
            final catIcon = _getCategoryIcon(entry.key);

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: cardColor, // ⬅️ ڈائنیمک کارڈ کلر
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.06), blurRadius: 15, offset: const Offset(0, 5))]
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: catColor.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
                        child: Icon(catIcon, color: catColor, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.key, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                            const SizedBox(height: 4),
                            Text("${(percentage * 100).toStringAsFixed(1)}% of total", style: TextStyle(fontSize: 13, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                      Text("Rs. ${entry.value.toStringAsFixed(0)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: percentage),
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: value,
                            backgroundColor: isDark ? Colors.grey[800] : Colors.grey.shade100,
                            color: catColor,
                            minHeight: 8,
                          ),
                        );
                      }
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 60),
        ],
      ),
    );
  }
}