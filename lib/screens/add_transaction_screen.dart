import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});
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

  void _saveData() {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) return;
    context.read<TransactionProvider>().addTransaction(
      AppTransaction(
        title: _titleController.text, 
        amount: double.parse(_amountController.text), 
        date: DateFormat('MMM dd, yyyy').format(DateTime.now()), 
        category: _selectedCategory, 
        type: _selectedType
      )
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    List<String> currentCats = _selectedType == 'Income' ? _incomeCats : _expenseCats;
    if (!currentCats.contains(_selectedCategory)) _selectedCategory = currentCats.first;

    Color primaryColor = _selectedType == 'Income' ? Colors.green : Colors.redAccent;
    Color lightBgColor = _selectedType == 'Income' ? Colors.green.shade50 : Colors.red.shade50;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("New Transaction", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)), 
        backgroundColor: Colors.white, 
        elevation: 0, 
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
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
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedType = 'Income'), 
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250), 
                            padding: const EdgeInsets.symmetric(vertical: 14), 
                            decoration: BoxDecoration(
                              color: _selectedType == 'Income' ? Colors.white : Colors.transparent, 
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: _selectedType == 'Income' ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, spreadRadius: 1)] : [],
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
                              color: _selectedType == 'Expense' ? Colors.white : Colors.transparent, 
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: _selectedType == 'Expense' ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, spreadRadius: 1)] : [],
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
                    decoration: InputDecoration(
                      labelText: 'Title (e.g., Grocery, Salary)', 
                      prefixIcon: Icon(Icons.description_outlined, color: primaryColor),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none), 
                      filled: true, 
                      fillColor: Colors.grey.shade100,
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: primaryColor, width: 1.5)),
                    )
                  ),
                  
                  const SizedBox(height: 20),
                  DropdownButtonFormField(
                    value: _selectedCategory, 
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    decoration: InputDecoration(
                      labelText: 'Category', 
                      prefixIcon: Icon(Icons.category_outlined, color: primaryColor),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none), 
                      filled: true, 
                      fillColor: Colors.grey.shade100,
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
                    child: const Text('Save Record', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1))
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
