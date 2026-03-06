import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/theme_provider.dart';
import '../services/pdf_service.dart';

// Data model for charts
class ChartData {
  ChartData(this.x, this.y, [this.color]);
  final String x;
  final double y;
  final Color? color;
}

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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final categoryData = provider.expenseByCategory;
    final totalExpense = provider.totalExpense;
    final totalIncome = provider.totalIncome;
    final balance = totalIncome - totalExpense;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = theme.cardColor;

    // Detect if the device is in landscape mode
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    // Data for Income vs Expense Bar Chart
    final List<ChartData> barData = [
      ChartData('Income', totalIncome, Colors.green),
      ChartData('Expense', totalExpense, Colors.redAccent),
    ];

    // Data for Budget Share Pie Chart
    final List<ChartData> pieData = [
      ChartData('Income Left', balance > 0 ? balance : 0, Colors.greenAccent),
      ChartData('Spent', totalExpense, Colors.redAccent),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Financial Analytics', style: TextStyle(fontWeight: FontWeight.w800, color: textColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent, size: 28),
            onPressed: () => PdfService.generateAndPrintPdf(provider.transactions),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            if (provider.transactions.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(cardColor, isDark, textColor),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Summary Card
                    _buildSummaryCard(totalIncome, totalExpense, balance),

                    const SizedBox(height: 30),

                    // SECTION 1: Cash Flow Analysis (Bar Chart)
                    _buildSectionTitle("Cash Flow Analysis", textColor),
                    const SizedBox(height: 10),
                    Container(
                      // Adjust height dynamically based on orientation
                      height: isLandscape ? 200 : 250,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.06), blurRadius: 15)]
                      ),
                      child: SfCartesianChart(
                        primaryXAxis: CategoryAxis(labelStyle: TextStyle(color: textColor)),
                        primaryYAxis: NumericAxis(labelStyle: TextStyle(color: textColor), numberFormat: NumberFormat.compact()),
                        tooltipBehavior: TooltipBehavior(enable: true),
                        series: <CartesianSeries<ChartData, String>>[
                          ColumnSeries<ChartData, String>(
                            dataSource: barData,
                            xValueMapper: (ChartData data, _) => data.x,
                            yValueMapper: (ChartData data, _) => data.y,
                            pointColorMapper: (ChartData data, _) => data.color,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                            dataLabelSettings: DataLabelSettings(isVisible: true, textStyle: TextStyle(color: textColor)),
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // SECTION 2: Budget Share (Doughnut Chart)
                    _buildSectionTitle("Budget Share (Income vs Spent)", textColor),
                    const SizedBox(height: 10),
                    Container(
                      // Adjust height dynamically based on orientation
                      height: isLandscape ? 220 : 320,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.06), blurRadius: 15)]
                      ),
                      child: SfCircularChart(
                        legend: Legend(
                          isVisible: true,
                          position: LegendPosition.bottom,
                          textStyle: TextStyle(color: textColor),
                          overflowMode: LegendItemOverflowMode.wrap,
                        ),
                        tooltipBehavior: TooltipBehavior(enable: true),
                        series: <CircularSeries<ChartData, String>>[
                          DoughnutSeries<ChartData, String>(
                            dataSource: pieData,
                            xValueMapper: (ChartData data, _) => data.x,
                            yValueMapper: (ChartData data, _) => data.y,
                            pointColorMapper: (ChartData data, _) => data.color,
                            dataLabelSettings: DataLabelSettings(
                                isVisible: true,
                                labelPosition: ChartDataLabelPosition.outside,
                                textStyle: TextStyle(color: textColor, fontWeight: FontWeight.bold)
                            ),
                            innerRadius: '60%',
                            explode: true,
                            animationDuration: 1500,
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // SECTION 3: Detailed Expenses Header
                    _buildSectionTitle("Expense Breakdown", textColor),
                    const SizedBox(height: 16),
                  ]),
                ),
              ),

              // Detailed Expenses List Generated Dynamically
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final entry = categoryData.entries.elementAt(index);
                      final percentage = totalExpense > 0 ? (entry.value / totalExpense) : 0.0;
                      final catColor = _getCategoryColor(entry.key);
                      return _buildCategoryItem(entry.key, entry.value, percentage, catColor, textColor, cardColor, isDark);
                    },
                    childCount: categoryData.length,
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 60)),
            ]
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildSummaryCard(double income, double expense, double balance) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF3B4371),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: const Color(0xFF3B4371).withOpacity(0.3), blurRadius: 15)],
      ),
      child: Column(
        children: [
          const Text("Net Balance", style: TextStyle(color: Colors.white70, fontSize: 14)),
          Text("Rs. ${balance.toStringAsFixed(0)}", style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMiniStat("Income", income, Colors.greenAccent),
              Container(width: 1, height: 30, color: Colors.white24),
              _buildMiniStat("Expense", expense, Colors.redAccent),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, double amount, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        Text("Rs. ${amount.toStringAsFixed(0)}", style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildCategoryItem(String name, double amount, double percentage, Color color, Color textColor, Color cardColor, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.06), blurRadius: 15)]
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
              Text("Rs. ${amount.toStringAsFixed(0)}", style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: isDark ? Colors.grey[800] : Colors.grey[100],
            color: color,
            minHeight: 6,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color));
  }

  Widget _buildEmptyState(Color cardColor, bool isDark, Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 80, color: isDark ? Colors.grey[700] : Colors.grey.shade300),
          const SizedBox(height: 20),
          Text("No Data Available", style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}