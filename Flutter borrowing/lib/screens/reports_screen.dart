import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../constants.dart';
import '../services/api.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  static const Color _primaryTeal = Color(0xFF00A8B5);

  final Api _api = Api();
  DateTime _fromDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _toDate = DateTime.now();

  bool _loading = false;
  String? _error;
  Map<String, dynamic> _summary = {};
  List<dynamic> _topBooks = [];

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final initial = isFrom ? _fromDate : _toDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _fromDate = picked;
        if (_fromDate.isAfter(_toDate)) {
          _toDate = _fromDate;
        }
      } else {
        _toDate = picked;
        if (_toDate.isBefore(_fromDate)) {
          _fromDate = _toDate;
        }
      }
    });
    await _fetchReports();
  }

  Map<String, dynamic> _extractSummaryMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      if (raw['report'] is Map<String, dynamic>) {
        return Map<String, dynamic>.from(raw['report'] as Map);
      }
      if (raw['data'] is Map<String, dynamic>) {
        return Map<String, dynamic>.from(raw['data'] as Map);
      }
      if (raw['summary'] is Map<String, dynamic>) {
        return Map<String, dynamic>.from(raw['summary'] as Map);
      }
      return Map<String, dynamic>.from(raw);
    }
    return <String, dynamic>{};
  }

  List<dynamic> _extractTopBooksList(dynamic raw) {
    if (raw is List) return List<dynamic>.from(raw);
    if (raw is Map) {
      for (final key in ['top_books', 'books', 'data']) {
        if (raw[key] is List) {
          return List<dynamic>.from(raw[key] as List);
        }
      }
      if (raw['data'] is Map) {
        final inner = raw['data'] as Map;
        for (final key in ['top_books', 'books', 'items']) {
          if (inner[key] is List) {
            return List<dynamic>.from(inner[key] as List);
          }
        }
      }
    }
    return <dynamic>[];
  }

  Future<void> _fetchReports() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final fromStr = _formatDate(_fromDate);
    final toStr = _formatDate(_toDate);

    try {
      final results = await Future.wait([
        _api.get(
          url:
              '$baseUrl/reports/orders-summary?from_date=$fromStr&to_date=$toStr',
        ),
        _api.get(
          url: '$baseUrl/reports/top-books?from_date=$fromStr&to_date=$toStr',
        ),
      ]);

      if (!mounted) return;
      setState(() {
        _summary = _extractSummaryMap(results[0]);
        _topBooks = _extractTopBooksList(results[1]);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    final totalOrders =
        _summary['total_orders'] ?? _summary['orders_count'] ?? 0;
    final borrowedBooks =
        _summary['total_books_borrowed'] ??
        _summary['borrowed_books_count'] ??
        _summary['total_borrowed_books'] ??
        _summary['total_books'] ??
        0;
    final totalRevenue =
        _summary['total_revenue'] ??
        _summary['total_price'] ??
        _summary['revenue'];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _primaryTeal,
        foregroundColor: Colors.white,
        title: Text(isAr ? 'التقارير' : 'Reports'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(isFrom: true),
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        '${isAr ? 'من' : 'From'}: ${_formatDate(_fromDate)}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(isFrom: false),
                      icon: const Icon(Icons.event),
                      label: Text(
                        '${isAr ? 'إلى' : 'To'}: ${_formatDate(_toDate)}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: _fetchReports,
                    icon: const Icon(Icons.refresh, color: _primaryTeal),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(color: _primaryTeal),
              ),
            )
          else if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            )
          else ...[
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'ملخص الطلبيات' : 'Orders Summary',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${isAr ? 'عدد الطلبيات' : 'Total Orders'}: $totalOrders',
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${isAr ? 'عدد الكتب المستعارة' : 'Borrowed Books'}: $borrowedBooks',
                    ),
                    if (totalRevenue != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${isAr ? 'الإجمالي المالي' : 'Total Amount'}: $totalRevenue',
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isAr ? 'أكثر الكتب استعارة' : 'Top Borrowed Books',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            if (_topBooks.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    isAr
                        ? 'لا توجد بيانات للفترة المحددة'
                        : 'No data for selected range',
                  ),
                ),
              )
            else
              ..._topBooks.map((item) {
                final map = item is Map<String, dynamic>
                    ? item
                    : (item is Map
                          ? Map<String, dynamic>.from(item)
                          : <String, dynamic>{});
                final bookMap = map['book'] is Map
                    ? Map<String, dynamic>.from(map['book'] as Map)
                    : <String, dynamic>{};
                final title =
                    map['title']?.toString() ??
                    bookMap['title']?.toString() ??
                    '#${map['book_id'] ?? ''}';
                final count =
                    map['total_borrowed_quantity'] ??
                    map['borrow_count'] ??
                    map['total_quantity'] ??
                    map['orders_count'] ??
                    map['count'] ??
                    0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(
                      Icons.star_rounded,
                      color: _primaryTeal,
                    ),
                    title: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: Text(
                      '${isAr ? 'الاستعارات' : 'Borrows'}: $count',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }
}
