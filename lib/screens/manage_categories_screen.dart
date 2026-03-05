import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  // ⬅️ نئے آئیکنز کو سسٹم میں رجسٹر کر دیا گیا ہے!
  final Map<String, IconData> availableIcons = {
    'restaurant': Icons.restaurant,
    'directions_car': Icons.directions_car,
    'shopping_bag': Icons.shopping_bag,
    'attach_money': Icons.attach_money,
    'laptop_mac': Icons.laptop_mac,
    'receipt_long': Icons.receipt_long_rounded, // نیا (Bills)
    'business_center': Icons.business_center_rounded, // نیا (Business)
    'card_giftcard': Icons.card_giftcard_rounded, // نیا (Gift)
    'category': Icons.category_rounded, // نیا (Other)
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

  final List<String> availableColors = [
    '0xFFFF9800', // Orange
    '0xFF2196F3', // Blue
    '0xFFE91E63', // Pink
    '0xFF4CAF50', // Green
    '0xFF009688', // Teal
    '0xFF9C27B0', // Purple
    '0xFFF44336', // Red
    '0xFF3F51B5', // Indigo
  ];

  void _showAddCategoryBottomSheet(BuildContext context) {
    String name = '';
    String selectedIcon = availableIcons.keys.first;
    String selectedColor = availableColors.first;
    String type = 'Expense';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 24, left: 24, right: 24,
              ),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 50, height: 5,
                        decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text("Create New Category", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    const SizedBox(height: 20),

                    TextField(
                      decoration: InputDecoration(
                        labelText: 'Category Name',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                        prefixIcon: const Icon(Icons.category_rounded),
                      ),
                      onChanged: (val) => name = val,
                    ),
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('Expense'),
                            value: 'Expense',
                            groupValue: type,
                            onChanged: (val) => setState(() => type = val!),
                            activeColor: Colors.redAccent,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('Income'),
                            value: 'Income',
                            groupValue: type,
                            onChanged: (val) => setState(() => type = val!),
                            activeColor: Colors.green,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    Text("Select Color", style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black54)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: availableColors.map((colorHex) {
                        return GestureDetector(
                          onTap: () => setState(() => selectedColor = colorHex),
                          child: CircleAvatar(
                            backgroundColor: Color(int.parse(colorHex)),
                            radius: 20,
                            child: selectedColor == colorHex ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    Text("Select Icon", style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black54)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 15,
                      runSpacing: 15,
                      children: availableIcons.keys.map((iconKey) {
                        return GestureDetector(
                          onTap: () => setState(() => selectedIcon = iconKey),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selectedIcon == iconKey ? Color(int.parse(selectedColor)).withOpacity(0.2) : (isDark ? Colors.grey[800] : Colors.grey.shade200),
                              shape: BoxShape.circle,
                              border: selectedIcon == iconKey ? Border.all(color: Color(int.parse(selectedColor)), width: 2) : null,
                            ),
                            child: Icon(availableIcons[iconKey], color: selectedIcon == iconKey ? Color(int.parse(selectedColor)) : Colors.grey),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (name.trim().isEmpty) return;

                          final newCategory = {
                            'name': name.trim(),
                            'icon': selectedIcon,
                            'color': selectedColor,
                            'type': type,
                          };

                          context.read<TransactionProvider>().addCategory(newCategory);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B4371),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        child: const Text("Save Category", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Categories"),
        centerTitle: true,
      ),
      body: provider.categories.isEmpty
          ? Center(
        child: Text("No categories found.", style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.categories.length,
        itemBuilder: (context, index) {
          final cat = provider.categories[index];

          final catId = cat['id'] as int;
          final catName = cat['name'] as String;
          final catType = cat['type'] as String;
          final catIconKey = cat['icon'] as String;
          final catColorHex = cat['color'] as String;

          final iconData = availableIcons[catIconKey] ?? Icons.category;
          final iconColor = Color(int.parse(catColorHex));

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            color: theme.cardColor,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: iconColor.withOpacity(0.2),
                child: Icon(iconData, color: iconColor),
              ),
              title: Text(catName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  catType,
                  style: TextStyle(color: catType == 'Income' ? Colors.green : Colors.redAccent, fontWeight: FontWeight.w500)
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () {
                  provider.removeCategory(catId);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Category deleted!"), duration: Duration(seconds: 1)));
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCategoryBottomSheet(context),
        backgroundColor: const Color(0xFF3B4371),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("New Category", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}