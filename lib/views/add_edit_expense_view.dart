import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/expense_controller.dart';
import '../models/expense_model.dart';

class AddEditExpenseView extends StatefulWidget {
  final ExpenseModel? expense;

  const AddEditExpenseView({super.key, this.expense});

  @override
  State<AddEditExpenseView> createState() => _AddEditExpenseViewState();
}

class _AddEditExpenseViewState extends State<AddEditExpenseView> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _amountController;

  String _category = "Food";
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.expense?.title ?? "");
    _amountController =
        TextEditingController(text: widget.expense?.amount.toString() ?? "");
    if (widget.expense != null) {
      _category = widget.expense!.category;
      _selectedDate = widget.expense!.date;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<ExpenseController>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null ? "Add Expense" : "Edit Expense"),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title Field
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: "Title",
                    prefixIcon: const Icon(Icons.title),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) =>
                      (value == null || value.isEmpty) ? "Enter title" : null,
                ),
                const SizedBox(height: 20),

                // Amount Field
                TextFormField(
                  controller: _amountController,
                  decoration: InputDecoration(
                    labelText: "Amount",
                    prefixIcon: const Icon(Icons.currency_rupee),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      (value == null || value.isEmpty) ? "Enter amount" : null,
                ),
                const SizedBox(height: 20),

                // Category Selection
                const Text("Category",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  children: ["Food", "Travel", "Shopping", "Bills", "Other"]
                      .map((cat) => ChoiceChip(
                            label: Text(cat),
                            selected: _category == cat,
                            onSelected: (selected) {
                              if (selected) setState(() => _category = cat);
                            },
                          ))
                      .toList(),
                ),
                const SizedBox(height: 20),

                // Date Picker Card
                Card(
                  elevation: 0,
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text(
                      "Date: ${_selectedDate.toLocal().toString().split(' ')[0]}",
                    ),
                    trailing: TextButton(
                      child: const Text("Change"),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() => _selectedDate = picked);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // Save Button
                ElevatedButton(
                  onPressed: _isSaving
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            setState(() => _isSaving = true);

                            final amount =
                                double.tryParse(_amountController.text) ?? 0.0;
                            final expense = ExpenseModel(
                              id: widget.expense?.id,
                              title: _titleController.text,
                              amount: amount,
                              category: _category,
                              date: _selectedDate,
                            );

                            bool success;
                            if (widget.expense == null) {
                              success = await controller.addExpense(expense);
                            } else {
                              success = await controller.updateExpense(
                                  widget.expense!.id!, expense);
                            }

                            if (mounted) {
                              if (success) {
                                Navigator.pop(context);
                              } else {
                                setState(() => _isSaving = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(controller.errorMessage ??
                                        "Failed to save expense"),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          widget.expense == null
                              ? "Save Expense"
                              : "Update Expense",
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
