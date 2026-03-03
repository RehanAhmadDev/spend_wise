import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';

class AutoFlippingCard extends StatefulWidget {
  const AutoFlippingCard({super.key});

  @override
  State<AutoFlippingCard> createState() => _AutoFlippingCardState();
}

class _AutoFlippingCardState extends State<AutoFlippingCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  Timer? _timer;
  bool _isFront = true;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _animation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack));
    
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted && !_isPaused) {
        _isFront ? _controller.forward() : _controller.reverse();
        _isFront = !_isFront;
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _togglePause() {
    setState(() => _isPaused = !_isPaused);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isPaused ? 'Auto-Flip Paused ⏸️' : 'Auto-Flip Resumed ▶️', style: const TextStyle(fontWeight: FontWeight.bold)),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return GestureDetector(
      onTap: _togglePause,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final angle = _animation.value * pi;
          final isFrontSide = angle < (pi / 2);

          return Transform(
            transform: Matrix4.identity()..setEntry(3, 2, 0.001)..rotateY(angle),
            alignment: Alignment.center,
            child: isFrontSide
                ? _buildFront(provider)
                : Transform(transform: Matrix4.identity()..rotateY(pi), alignment: Alignment.center, child: _buildBack(provider)),
          );
        },
      ),
    );
  }

  Widget _buildFront(TransactionProvider provider) {
    return Container(
      height: 235, // FIX: Barha di gayi height taakay overlap na ho
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF3B4371), Color(0xFFF3904F)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: const Color(0xFFF3904F).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Current Balance", style: TextStyle(color: Colors.white70, fontSize: 16)),
              if (_isPaused) const Icon(Icons.pause_circle_filled, color: Colors.white54, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text("Rs. ${provider.currentBalance.toStringAsFixed(2)}", style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold)),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSmallStat(Icons.south_west_rounded, Colors.greenAccent, "Income", provider.totalIncome),
              _buildSmallStat(Icons.north_east_rounded, Colors.redAccent, "Expense", provider.totalExpense),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSmallStat(IconData icon, Color color, String title, double amount) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text("Rs. ${amount.toStringAsFixed(0)}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        )
      ],
    );
  }

  Widget _buildBack(TransactionProvider provider) {
    String status = provider.currentBalance >= 0 ? "Great going! Keep Saving." : "Warning! You are in Debt.";
    return Container(
      height: 235, // FIX: Height 235 kar di
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20), // FIX: Padding 24 se 20 kar di taakay andar zyada jagah milay
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1D2671), Color(0xFFC33764)], begin: Alignment.bottomLeft, end: Alignment.topRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: const Color(0xFFC33764).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.analytics_rounded, color: Colors.white, size: 40), // FIX: Icon size 45 se 40 kiya
          const SizedBox(height: 10), // FIX: Spacing kam ki 
          const Text("Financial Status", style: TextStyle(color: Colors.white70, fontSize: 15)),
          const SizedBox(height: 8),
          Text(status, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)), // FIX: Font size 22 se 20 kiya
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
            child: Text("Total Records: ${provider.transactions.length}", style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
