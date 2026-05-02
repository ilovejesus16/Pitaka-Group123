import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../widgets/bottom_navbar.dart';
import '../widgets/currency_input_formatter.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final firestoreService = FirestoreService();
  String userName = "";
  late Timer _timer;
  DateTime now = DateTime.now();

  final _currencyFormatter = NumberFormat("#,##0.00", "en_US");

  bool _showCalendar = false;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _loadUserName();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _loadUserName() async {
    final user = AuthService().currentUser;
    if (user != null) {
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      setState(() {
        userName = doc.data()?['name'] ?? "";
      });
    }
  }

  String _getGreeting() {
    final hour = now.hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  String _getFormattedDateTime() {
    return "${now.day.toString().padLeft(2, '0')}/"
        "${now.month.toString().padLeft(2, '0')}/"
        "${now.year} ${now.hour.toString().padLeft(2, '0')}:"
        "${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
  }

  String _formatDate(DateTime dt) {
    return "${dt.day}/${dt.month}/${dt.year}";
  }

  String _getEmojiFromIcon(IconData icon) {
    if (icon == Icons.fastfood) return "🍔";
    if (icon == Icons.receipt_long) return "🧾";
    if (icon == Icons.directions_car) return "🚗";
    if (icon == Icons.shopping_bag) return "🛍️";
    if (icon == Icons.attach_money) return "💰";
    return "📌";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/logo.png', width: 34, height: 34),
            const SizedBox(width: 6),
            const Text("Pitaka",
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: firestoreService.getTransactions(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final transactions = snapshot.data!;

          double balance = 0;
          final nowDate = DateTime.now();

          for (var t in transactions) {
            final amount = (t['amount'] as num?)?.toDouble() ?? 0;
            final isIncome = t['isIncome'] == true;
            final isBill = t['isBill'] == true;
            final dueTimestamp = t['dueDate'] as Timestamp?;

            if (isIncome) {
              balance += amount;
            } else {
              if (isBill && dueTimestamp != null) {
                final dueDate = dueTimestamp.toDate();
                if (dueDate.isAfter(nowDate)) continue;
              }
              balance -= amount;
            }
          }

          final bills = transactions.where((t) {
            return t['isBill'] == true && t['dueDate'] != null;
          }).toList();

          bills.sort((a, b) {
            final da = (a['dueDate'] as Timestamp).toDate();
            final db = (b['dueDate'] as Timestamp).toDate();
            return da.compareTo(db);
          });

          final previewBills = bills.take(3).toList();

          final filteredTx = _selectedDay == null
              ? transactions
              : transactions.where((t) {
                  final ts = t['timestamp'] as Timestamp?;
                  if (ts == null) return false;
                  final dt = ts.toDate();
                  return dt.year == _selectedDay!.year &&
                      dt.month == _selectedDay!.month &&
                      dt.day == _selectedDay!.day;
                }).toList();

          return SingleChildScrollView(
            child: Column(
              children: [
                // Greeting
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${_getGreeting()}, $userName"),
                      Text(_getFormattedDateTime(),
                          style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),

                // 🔥 MODERN WALLET CARD
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 25,
                        offset: const Offset(0, 12),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text("Wallet Balance",
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 6),
                      Text(
                        "₱${_currencyFormatter.format(balance)}",
                        style: const TextStyle(
                            fontSize: 36, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 🔥 BILL CARD (kept logic, improved UI)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                        )
                      ],
                    ),
                    child: bills.isEmpty
                        ? const Text("✅ No upcoming bills")
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Upcoming Bills (${bills.length})",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              ...previewBills.map((b) {
                                final due =
                                    (b['dueDate'] as Timestamp).toDate();
                                final isOverdue =
                                    due.isBefore(DateTime.now());

                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(child: Text(b['title'])),
                                      Text(
                                        _formatDate(due),
                                        style: TextStyle(
                                            color: isOverdue
                                                ? Colors.red
                                                : Colors.grey),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _pill("Add Income", true),
                    const SizedBox(width: 10),
                    _pill("Add Expense", false),
                  ],
                ),

                const SizedBox(height: 20),

                // Transactions
                filteredTx.isEmpty
                    ? const Text("No transactions")
                    : Column(
                        children: filteredTx.map((t) {
                          final amount =
                              (t['amount'] as num?)?.toDouble() ?? 0;
                          final isIncome = t['isIncome'] == true;

                          return Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(t['title'])),
                                Text(
                                  "${isIncome ? "+" : "-"}₱${_currencyFormatter.format(amount)}",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isIncome
                                          ? Colors.green
                                          : Colors.red),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _pill(String text, bool isIncome) {
    return GestureDetector(
      onTap: () =>
          _showTransactionDialog(context, firestoreService, isIncome),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            )
          ],
        ),
        child: Text(text),
      ),
    );
  }

void _showAllBills(BuildContext context, List bills) {
  showModalBottomSheet(
    context: context,
    builder: (_) => ListView(
      children: bills.map<Widget>((b) {
        DateTime due;

        final raw = b['dueDate'];

        if (raw is Timestamp) {
          due = raw.toDate();
        } else if (raw is DateTime) {
          due = raw;
        } else {
          due = DateTime.now(); // fallback
        }

        return ListTile(
          title: Text(b['title'] ?? ""),
          subtitle: Text(_formatDate(due)),
        );
      }).toList(),
    ),
  );
}

void _showTransactionDialog(
    BuildContext context, FirestoreService firestoreService, bool isIncome) {

  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final customCategoryController = TextEditingController();

  bool isBill = false;
  DateTime? dueDate;
  int reminderDays = 1;

  final categories = {
    "Food": Icons.fastfood,
    "Bills": Icons.receipt_long,
    "Transport": Icons.directions_car,
    "Shopping": Icons.shopping_bag,
    "Salary": Icons.attach_money,
    "Other": Icons.more_horiz,
  };

  String selectedCategory = categories.keys.first;

  showDialog(
    context: context,
    builder: (context) {
      bool isSaving = false;

      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(isIncome ? "Add Income" : "Add Expense"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: "Title"),
                  ),

                  TextField(
                    controller: amountController,
                    decoration: const InputDecoration(labelText: "Amount"),
                    keyboardType: TextInputType.number,
                    inputFormatters: [CurrencyInputFormatter()],
                  ),

                  const SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: const InputDecoration(labelText: "Category"),
                    items: categories.entries.map((entry) {
                      return DropdownMenuItem(
                        value: entry.key,
                        child: Row(
                          children: [
                            Icon(entry.value, size: 18),
                            const SizedBox(width: 8),
                            Text(entry.key),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedCategory = val!;
                      });
                    },
                  ),

                  if (selectedCategory == "Other")
                    TextField(
                      controller: customCategoryController,
                      decoration:
                          const InputDecoration(labelText: "Custom Category"),
                    ),

                  const SizedBox(height: 10),

                  if (!isIncome)
                    CheckboxListTile(
                      title: const Text("This is a bill"),
                      value: isBill,
                      onChanged: (val) {
                        setState(() {
                          isBill = val!;
                        });
                      },
                    ),

                  if (isBill)
                    Column(
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2100),
                              initialDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setState(() {
                                dueDate = picked;
                              });
                            }
                          },
                          child: Text(dueDate == null
                              ? "Select Due Date"
                              : _formatDate(dueDate!)),
                        ),

                        DropdownButton<int>(
                          value: reminderDays,
                          items: [1, 2, 3]
                              .map((e) => DropdownMenuItem(
                                    value: e,
                                    child: Text("$e days before"),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              reminderDays = val!;
                            });
                          },
                        )
                      ],
                    )
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        setState(() => isSaving = true);

                        final title = titleController.text;
                        final raw =
                            amountController.text.replaceAll(',', '');
                        final amount = double.tryParse(raw) ?? 0;

                        String finalCategory = selectedCategory;

                        if (selectedCategory == "Other") {
                          finalCategory = customCategoryController.text;
                        }

                        final icon = categories[selectedCategory]!;
                        final iconEmoji = _getEmojiFromIcon(icon);

                        final finalTitle =
                            "$iconEmoji $finalCategory - $title";

                        await firestoreService.addTransaction(
                          finalTitle,
                          amount,
                          isIncome,
                          finalCategory,
                          isBill,
                          dueDate,
                          reminderDays,
                        );

                        if (isBill && dueDate != null) {
                          await NotificationService.scheduleBillReminder(
                            title: finalTitle,
                            dueDate: dueDate!,
                            reminderDays: reminderDays,
                          );
                        }

                        if (context.mounted) {
                          Navigator.pop(context);
                        }
                      },
                child: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child:
                            CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Add"),
              ),
            ],
          );
        },
      );
    },
  );
}
}