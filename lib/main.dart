import 'package:flutter/material.dart';

void main() {
  runApp(const MoneyTrackerApp());
}

class MoneyTrackerApp extends StatelessWidget {
  const MoneyTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ငွေစာရင်း',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

enum TxType { income, expense }

class TxItem {
  final String id;
  final String title;
  final String category;
  final double amount;
  final TxType type;
  final DateTime date;

  TxItem({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<TxItem> _items = [];
  String _filter = 'all'; // all, income, expense

  double get _totalIncome => _items
      .where((e) => e.type == TxType.income)
      .fold(0, (sum, e) => sum + e.amount);

  double get _totalExpense => _items
      .where((e) => e.type == TxType.expense)
      .fold(0, (sum, e) => sum + e.amount);

  double get _balance => _totalIncome - _totalExpense;

  List<TxItem> get _filteredItems {
    if (_filter == 'income') {
      return _items.where((e) => e.type == TxType.income).toList();
    }
    if (_filter == 'expense') {
      return _items.where((e) => e.type == TxType.expense).toList();
    }
    return _items;
  }

  void _openAddSheet() {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    TxType selectedType = TxType.expense;
    String selectedCategory = 'စားသောက်စရိတ်';

    final categories = [
      'စားသောက်စရိတ်',
      'သွားလာရေး',
      'လစာ/ဝင်ငွေ',
      'အိမ်/ဘေလ်',
      'အခြား',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'စာရင်းအသစ် ထည့်ရန်',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<TxType>(
                    segments: const [
                      ButtonSegment(value: TxType.expense, label: Text('ထွက်ငွေ')),
                      ButtonSegment(value: TxType.income, label: Text('ဝင်ငွေ')),
                    ],
                    selected: {selectedType},
                    onSelectionChanged: (val) {
                      setModalState(() => selectedType = val.first);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'အကြောင်းအရာ (ဥပမာ - ထမင်းစား)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'ပမာဏ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    items: categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedCategory = val);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: 'အမျိုးအစား',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      final amount = double.tryParse(amountCtrl.text.trim());
                      if (title.isEmpty || amount == null || amount <= 0) return;

                      setState(() {
                        _items.insert(
                          0,
                          TxItem(
                            id: DateTime.now().microsecondsSinceEpoch.toString(),
                            title: title,
                            category: selectedCategory,
                            amount: amount,
                            type: selectedType,
                            date: DateTime.now(),
                          ),
                        );
                      });
                      Navigator.pop(ctx);
                    },
                    child: const Text('သိမ်းမည်'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _fmt(double v) {
    if (v % 1 == 0) return v.toInt().toString();
    return v.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredItems;

    return Scaffold(
      appBar: AppBar(title: const Text('ကျွန်တော့် ငွေစာရင်း')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add),
        label: const Text('ထည့်ရန်'),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('လက်ကျန်စုစုပေါင်း'),
                  const SizedBox(height: 4),
                  Text(
                    _fmt(_balance),
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text('ဝင်ငွေ', style: TextStyle(color: Colors.green)),
                          Text(
                            '+${_fmt(_totalIncome)}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('ထွက်ငွေ', style: TextStyle(color: Colors.red)),
                          Text(
                            '-${_fmt(_totalExpense)}',
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'all', label: Text('အားလုံး')),
                ButtonSegment(value: 'income', label: Text('ဝင်ငွေ')),
                ButtonSegment(value: 'expense', label: Text('ထွက်ငွေ')),
              ],
              selected: {_filter},
              onSelectionChanged: (val) => setState(() => _filter = val.first),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('စာရင်းမရှိသေးပါ။ + ထည့်ရန် ကို နှိပ်ပါ။'))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (ctx, i) {
                      final item = list[i];
                      final isIncome = item.type == TxType.income;
                      return Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) {
                          setState(() => _items.removeWhere((e) => e.id == item.id));
                        },
                        child: ListTile(
                          leading: Icon(
                            isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                            color: isIncome ? Colors.green : Colors.red,
                          ),
                          title: Text(item.title),
                          subtitle: Text(
                            '${item.category} • ${item.date.day}/${item.date.month}/${item.date.year}',
                          ),
                          trailing: Text(
                            '${isIncome ? '+' : '-'}${_fmt(item.amount)}',
                            style: TextStyle(
                              color: isIncome ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
