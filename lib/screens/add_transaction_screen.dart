import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  final AppTransaction? transaction;

  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedType = 'Expense';
  String? _selectedCategory;

  // ⬅️ List of icons so actual icons appear in the dropdown
  final Map<String, IconData> availableIcons = {
    'restaurant': Icons.restaurant,
    'directions_car': Icons.directions_car,
    'shopping_bag': Icons.shopping_bag,
    'attach_money': Icons.attach_money,
    'laptop_mac': Icons.laptop_mac,
    'receipt_long': Icons.receipt_long_rounded,
    'business_center': Icons.business_center_rounded,
    'card_giftcard': Icons.card_giftcard_rounded,
    'category': Icons.category_rounded,
    'home': Icons.home_rounded,
    'local_hospital': Icons.local_hospital_rounded,
    'school': Icons.school_rounded,
    'flight': Icons.flight_rounded,
    'phone_android': Icons.phone_android_rounded,
    'sports_esports': Icons.sports_esports_rounded,
    'pets': Icons.pets_rounded,
    'fitness_center': Icons.fitness_center_rounded,
    'menu_book': Icons.menu_book_rounded,
  };

  // ⬅️ Backup categories (so they show up even if not in the database)
  final List<Map<String, dynamic>> _defaultFallbackCategories = [
    // Expense
    {'name': 'Food', 'icon': 'restaurant', 'color': '0xFFFF9800', 'type': 'Expense'},
    {'name': 'Transport', 'icon': 'directions_car', 'color': '0xFF2196F3', 'type': 'Expense'},
    {'name': 'Bills', 'icon': 'receipt_long', 'color': '0xFFF44336', 'type': 'Expense'},
    {'name': 'Shopping', 'icon': 'shopping_bag', 'color': '0xFFE91E63', 'type': 'Expense'},
    {'name': 'Other', 'icon': 'category', 'color': '0xFF9E9E9E', 'type': 'Expense'},
    // Income
    {'name': 'Salary', 'icon': 'attach_money', 'color': '0xFF4CAF50', 'type': 'Income'},
    {'name': 'Business', 'icon': 'business_center', 'color': '0xFF3F51B5', 'type': 'Income'},
    {'name': 'Freelance', 'icon': 'laptop_mac', 'color': '0xFF009688', 'type': 'Income'},
    {'name': 'Gift', 'icon': 'card_giftcard', 'color': '0xFFFFC107', 'type': 'Income'},
    {'name': 'Other', 'icon': 'category', 'color': '0xFF9E9E9E', 'type': 'Income'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _titleController.text = widget.transaction!.title;
      _amountController.text = widget.transaction!.amount.toStringAsFixed(0);
      _selectedType = widget.transaction!.type;
      _selectedCategory = widget.transaction!.category;
    }
  }

  void _saveData() {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty || _selectedCategory == null) return;

    final tx = AppTransaction(
        id: widget.transaction?.id,
        title: _titleController.text,
        amount: double.parse(_amountController.text),
        date: widget.transaction?.date ?? DateFormat('MMM dd, yyyy').format(DateTime.now()),
        category: _selectedCategory!,
        type: _selectedType
    );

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

    // Check if device is in landscape mode
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    final provider = context.watch<TransactionProvider>();

    // ⬅️ Merging provider categories and default categories
    List<Map<String, dynamic>> allCategories = List.from(provider.categories);

    for (var fallbackCat in _defaultFallbackCategories) {
      // Add default category if it does not exist in the database
      if (!allCategories.any((c) => c['name'] == fallbackCat['name'] && c['type'] == fallbackCat['type'])) {
        allCategories.add(fallbackCat);
      }
    }

    // ⬅️ Now only show categories of the selected type
    final List<Map<String, dynamic>> currentCategories = allCategories
        .where((cat) => cat['type'] == _selectedType)
        .toList();

    if (currentCategories.isNotEmpty) {
      bool categoryExists = currentCategories.any((cat) => cat['name'] == _selectedCategory);
      if (!categoryExists) {
        _selectedCategory = currentCategories.first['name'] as String;
      }
    } else {
      _selectedCategory = null;
    }

    Color primaryColor = _selectedType == 'Income' ? Colors.green : Colors.redAccent;
    Color lightBgColor = isDark
        ? (_selectedType == 'Income' ? Colors.green.withOpacity(0.15) : Colors.red.withOpacity(0.15))
        : (_selectedType == 'Income' ? Colors.green.shade50 : Colors.red.shade50);

    Color fieldFillColor = isDark ? Colors.grey.shade900 : Colors.grey.shade100;
    Color textColor = isDark ? Colors.white : Colors.black87;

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
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: lightBgColor,
                // Adjust padding based on orientation to save space in landscape
                padding: EdgeInsets.symmetric(vertical: isLandscape ? 15 : 40, horizontal: 24),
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

                    // ⬅️ Here is the new dropdown showing icons and colors!
                    currentCategories.isEmpty
                        ? Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                      child: Text("Please add some ${_selectedType} categories first from the home screen.", style: const TextStyle(color: Colors.redAccent)),
                    )
                        : DropdownButtonFormField(
                        value: _selectedCategory,
                        dropdownColor: isDark ? Colors.grey.shade900 : Colors.white,
                        icon: Icon(Icons.keyboard_arrow_down_rounded, color: primaryColor),
                        style: TextStyle(color: textColor, fontSize: 16),
                        decoration: InputDecoration(
                          labelText: 'Category',
                          labelStyle: TextStyle(color: Colors.grey.shade600),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                          filled: true,
                          fillColor: fieldFillColor,
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: primaryColor, width: 1.5)),
                        ),
                        items: currentCategories.map((cat) {
                          // Extracting color code and icon from the database
                          final iconColor = Color(int.parse(cat['color'].toString()));
                          final iconData = availableIcons[cat['icon'].toString()] ?? Icons.category_rounded;

                          return DropdownMenuItem(
                              value: cat['name'].toString(),
                              child: Row(
                                children: [
                                  // ⬅️ Beautiful icon with each category
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: iconColor.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(iconData, color: iconColor, size: 18),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(cat['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w500)),
                                ],
                              )
                          );
                        }).toList(),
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
                        onPressed: currentCategories.isEmpty ? null : _saveData,
                        child: Text(buttonText, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1))
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}