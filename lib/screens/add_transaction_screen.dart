import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  // ⬅️ نیا فیچر: یہ اسکرین اب ایک پرانا ٹرانزیکشن بھی لے سکتی ہے (ایڈٹ کرنے کے لیے)
  final AppTransaction? transaction;

  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedType = 'Expense';
  String _selectedCategory = 'Food';
  final List<String> _expenseCats = ['Food', 'Transport', 'Bills', 'Shopping', 'Other'];
  final List<String> _incomeCats = ['Salary', 'Business', 'Freelance', 'Gift', 'Other'];

  // ⬅️ جب اسکرین کھلے گی تو یہ فنکشن چیک کرے گا کہ ڈیٹا نیا ہے یا پرانا
  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      // اگر پرانا ڈیٹا ہے تو فیلڈز میں پہلے سے بھر دیں
      _titleController.text = widget.transaction!.title;
      _amountController.text = widget.transaction!.amount.toStringAsFixed(0);
      _selectedType = widget.transaction!.type;
      _selectedCategory = widget.transaction!.category;
    }
  }

  void _saveData() {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) return;

    // نیا یا اپڈیٹڈ ماڈل تیار کریں
    final tx = AppTransaction(
        id: widget.transaction?.id, // ⬅️ اگر ایڈٹ کر رہے ہیں تو پرانی آئی ڈی (ID) ہی رکھیں گے
        title: _titleController.text,
        amount: double.parse(_amountController.text),
        date: widget.transaction?.date ?? DateFormat('MMM dd, yyyy').format(DateTime.now()), // پرانی تاریخ یا آج کی تاریخ
        category: _selectedCategory,
        type: _selectedType
    );

    // ⬅️ اگر پرانا ڈیٹا نہیں ہے تو نیا شامل کریں، ورنہ پرانے کو اپڈیٹ کریں
    if (widget.transaction == null) {
      context.read<TransactionProvider>().addTransaction(tx);
    } else {
      context.read<TransactionProvider>().updateTransaction(tx);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    List<String> currentCats = _selectedType == 'Income' ? _incomeCats : _expenseCats;
    if (!currentCats.contains(_selectedCategory)) _selectedCategory = currentCats.first;

    Color primaryColor = _selectedType == 'Income' ? Colors.green : Colors.redAccent;
    Color lightBgColor = isDark
        ? (_selectedType == 'Income' ? Colors.green.withOpacity(0.15) : Colors.red.withOpacity(0.15))
        : (_selectedType == 'Income' ? Colors.green.shade50 : Colors.red.shade50);

    Color fieldFillColor = isDark ? Colors.grey.shade900 : Colors.grey.shade100;
    Color textColor = isDark ? Colors.white : Colors.black87;

    // ⬅️ ہیڈنگ کا فیصلہ کریں (نیا یا ایڈٹ)
    final String screenTitle = widget.transaction == null ? "New Transaction" : "Edit Transaction";
    final String buttonText = widget.transaction == null ? "Save Record" : "Update Record";

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(screenTitle, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: lightBgColor,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              child: Column(
                children: [
                  Text("How much?", style: TextStyle(color: primaryColor.withOpacity(0.8), fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: primaryColor),
                    decoration: InputDecoration(
                        prefixText: 'Rs. ',
                        prefixStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor.withOpacity(0.5)),
                        border: InputBorder.none,
                        hintText: '0.00',
                        hintStyle: TextStyle(color: primaryColor.withOpacity(0.3))
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: fieldFillColor, borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      Expanded(
                          child: GestureDetector(
                              onTap: () => setState(() => _selectedType = 'Income'),
                              child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  decoration: BoxDecoration(
                                    color: _selectedType == 'Income' ? (isDark ? Colors.grey.shade800 : Colors.white) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: _selectedType == 'Income' ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5)] : [],
                                  ),
                                  child: Center(child: Text("Income", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: _selectedType == 'Income' ? Colors.green : Colors.grey.shade600)))
                              )
                          )
                      ),
                      Expanded(
                          child: GestureDetector(
                              onTap: () => setState(() => _selectedType = 'Expense'),
                              child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  decoration: BoxDecoration(
                                    color: _selectedType == 'Expense' ? (isDark ? Colors.grey.shade800 : Colors.white) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: _selectedType == 'Expense' ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5)] : [],
                                  ),
                                  child: Center(child: Text("Expense", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: _selectedType == 'Expense' ? Colors.redAccent : Colors.grey.shade600)))
                              )
                          )
                      ),
                    ]),
                  ),

                  const SizedBox(height: 30),
                  Text("Transaction Details", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
                  const SizedBox(height: 12),

                  TextField(
                      controller: _titleController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        labelText: 'Title (e.g., Grocery, Salary)',
                        labelStyle: TextStyle(color: Colors.grey.shade600),
                        prefixIcon: Icon(Icons.description_outlined, color: primaryColor),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: fieldFillColor,
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: primaryColor, width: 1.5)),
                      )
                  ),

                  const SizedBox(height: 20),

                  DropdownButtonFormField(
                      value: _selectedCategory,
                      dropdownColor: isDark ? Colors.grey.shade900 : Colors.white,
                      icon: Icon(Icons.keyboard_arrow_down_rounded, color: primaryColor),
                      style: TextStyle(color: textColor, fontSize: 16),
                      decoration: InputDecoration(
                        labelText: 'Category',
                        labelStyle: TextStyle(color: Colors.grey.shade600),
                        prefixIcon: Icon(Icons.category_outlined, color: primaryColor),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: fieldFillColor,
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: primaryColor, width: 1.5)),
                      ),
                      items: currentCats.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontWeight: FontWeight.w500)))).toList(),
                      onChanged: (v) => setState(() => _selectedCategory = v.toString())
                  ),

                  const SizedBox(height: 40),

                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B4371),
                          elevation: 5,
                          shadowColor: const Color(0xFF3B4371).withOpacity(0.5),
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                      ),
                      onPressed: _saveData,
                      // ⬅️ بٹن کا ٹیکسٹ بھی تبدیل ہو گا
                      child: Text(buttonText, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1))
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}