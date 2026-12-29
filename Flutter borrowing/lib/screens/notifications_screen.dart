import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../constants.dart';
import '../services/api.dart';

class NotificationsScreen extends StatefulWidget {
  final bool isAdmin;

  const NotificationsScreen({super.key, this.isAdmin = false});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const Color _primaryTeal = Color(0xFF00A8B5);

  final Api _api = Api();
  bool _loading = true;
  bool _checkingReminders = false;
  String? _error;
  List<dynamic> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  List<dynamic> _extractList(dynamic raw) {
    if (raw is List) return List<dynamic>.from(raw);
    if (raw is Map) {
      for (final key in ['notifications', 'data', 'items']) {
        if (raw[key] is List) {
          return List<dynamic>.from(raw[key] as List);
        }
      }
      if (raw['data'] is Map) {
        final inner = raw['data'] as Map;
        for (final key in ['notifications', 'data', 'items']) {
          if (inner[key] is List) {
            return List<dynamic>.from(inner[key] as List);
          }
        }
      }
    }
    return <dynamic>[];
  }

  Future<void> _loadNotifications() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await _api.get(url: '$baseUrl/notifications');
      if (!mounted) return;
      setState(() {
        _notifications = _extractList(res);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '').trim();
        _loading = false;
      });
    }
  }

  Future<void> _markAsRead(dynamic id) async {
    if (id == null) return;
    try {
      await _api.post(
        url: '$baseUrl/notifications/$id/read',
        body: {'_method': 'PATCH'},
      );
      await _loadNotifications();
    } catch (_) {}
  }

  Future<void> _checkReminders() async {
    if (!mounted) return;
    setState(() => _checkingReminders = true);
    try {
      final res = await _api.post(
        url: '$baseUrl/notifications/check-reminders',
        body: {},
      );
      if (!mounted) return;
      final msg = (res is Map && res['message'] != null)
          ? res['message'].toString()
          : (context.locale.languageCode == 'ar'
                ? 'تم فحص تذكيرات مواعيد الإرجاع'
                : 'Return reminders checked');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      await _loadNotifications();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _checkingReminders = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _primaryTeal,
        foregroundColor: Colors.white,
        title: Text(isAr ? 'الإشعارات' : 'Notifications'),
        actions: [
          if (widget.isAdmin)
            IconButton(
              icon: _checkingReminders
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.notifications_active_outlined),
              tooltip: isAr ? 'فحص تذكيرات الإرجاع' : 'Check Return Reminders',
              onPressed: _checkingReminders ? null : _checkReminders,
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotifications,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _primaryTeal))
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryTeal,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _loadNotifications,
                      child: Text('retry'.tr()),
                    ),
                  ],
                ),
              ),
            )
          : _notifications.isEmpty
          ? Center(child: Text(isAr ? 'لا توجد إشعارات' : 'No notifications'))
          : RefreshIndicator(
              color: _primaryTeal,
              onRefresh: _loadNotifications,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _notifications.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = _notifications[index] is Map
                      ? Map<String, dynamic>.from(_notifications[index] as Map)
                      : <String, dynamic>{};
                  final id = item['id'];
                  final title =
                      item['title']?.toString() ??
                      item['type']?.toString() ??
                      (isAr ? 'إشعار' : 'Notification');
                  final body =
                      item['message']?.toString() ??
                      item['body']?.toString() ??
                      '';
                  final isRead =
                      item['read_at'] != null ||
                      item['is_read'] == true ||
                      item['is_read'].toString() == '1';

                  return Card(
                    color: isRead ? null : _primaryTeal.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: Icon(
                        isRead
                            ? Icons.notifications_none
                            : Icons.notifications_active,
                        color: _primaryTeal,
                      ),
                      title: Text(
                        title,
                        style: TextStyle(
                          fontWeight: isRead
                              ? FontWeight.normal
                              : FontWeight.bold,
                        ),
                      ),
                      subtitle: body.isNotEmpty ? Text(body) : null,
                      trailing: isRead
                          ? null
                          : TextButton(
                              onPressed: () => _markAsRead(id),
                              child: Text(isAr ? 'تحديد كمقروء' : 'Mark read'),
                            ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
