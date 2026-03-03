import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ⬅️ ایپ کو محفوظ طریقے سے بند کرنے کے لیے
import 'home_screen.dart';
import 'analytics_screen.dart';
import 'add_transaction_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = [const HomeScreen(), const AnalyticsScreen()];

  // ⬅️ بیک بٹن دبانے پر یہ فنکشن چلے گا
  Future<bool> _onWillPop() async {
    // اگر یوزر اینالیٹکس (Analytics) سکرین پر ہے، تو بیک دبانے سے وہ پہلے ہوم سکرین پر آئے گا
    if (_currentIndex != 0) {
      setState(() => _currentIndex = 0);
      return false;
    }

    // اگر وہ ہوم سکرین پر ہے، تو یہ ڈائیلاگ باکس دکھائیں
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Exit App?", style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        content: Text("Are you sure you want to close SpendWise?", style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[700])),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            onPressed: () {
              Navigator.of(context).pop(true);
              SystemNavigator.pop(); // ⬅️ یہ لائن ایپ کے فلٹر انجن کو کلین طریقے سے بند کر دے گی
            },
            child: const Text("Exit", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    return shouldExit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // ⬅️ Scaffold کو WillPopScope کے اندر رکھا ہے تاکہ بیک بٹن کنٹرول کیا جا سکے
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        floatingActionButton: Container(
          height: 64,
          width: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFFF3904F), Color(0xFFE67E22)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF3904F).withOpacity(0.4),
                blurRadius: 15,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: FloatingActionButton(
            backgroundColor: Colors.transparent,
            elevation: 0,
            highlightElevation: 0,
            splashColor: Colors.white24,
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 34),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen()));
            },
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          color: theme.cardColor,
          elevation: 20,
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTabItem(icon: Icons.home_rounded, label: "Home", index: 0, theme: theme),
                const SizedBox(width: 48),
                _buildTabItem(icon: Icons.pie_chart_rounded, label: "Analytics", index: 1, theme: theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem({required IconData icon, required String label, required int index, required ThemeData theme}) {
    final isSelected = _currentIndex == index;
    final color = isSelected
        ? (theme.brightness == Brightness.dark ? Colors.white : const Color(0xFF3B4371))
        : Colors.grey.shade500;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                color: color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 12,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}