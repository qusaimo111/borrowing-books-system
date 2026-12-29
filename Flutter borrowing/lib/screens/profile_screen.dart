import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../constants.dart';
import '../services/api.dart';
import '../utils/auth_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _primaryTeal = Color(0xFF00A8B5);

  final Api _api = Api();
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _user = {};

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Map<String, dynamic> _extractUserMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      if (raw['user'] is Map<String, dynamic>) {
        return Map<String, dynamic>.from(raw['user'] as Map);
      }
      if (raw['user'] is Map) {
        return Map<String, dynamic>.from(raw['user'] as Map);
      }
      if (raw['data'] is Map) {
        final dataMap = Map<String, dynamic>.from(raw['data'] as Map);
        if (dataMap['user'] is Map) {
          return Map<String, dynamic>.from(dataMap['user'] as Map);
        }
        return dataMap;
      }
      return Map<String, dynamic>.from(raw);
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return <String, dynamic>{};
  }

  Future<void> _loadProfile() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await _api.get(url: '$baseUrl/profile');
      if (!mounted) return;
      setState(() {
        _user = _extractUserMap(res);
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

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    final name = _user['name']?.toString().trim();
    final phone = _user['phone']?.toString().trim();
    final role = _user['role']?.toString().trim();
    final location = _user['location']?.toString().trim();

    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: _primaryTeal),
      );
    }

    if (_error != null) {
      return Center(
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
                onPressed: _loadProfile,
                child: Text('retry'.tr()),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => performLogout(context),
                icon: const Icon(Icons.logout),
                label: Text('logout'.tr()),
              ),
            ],
          ),
        ),
      );
    }

    return SafeArea(child: RefreshIndicator(
      color: _primaryTeal,
      onRefresh: _loadProfile,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: _primaryTeal.withValues(alpha: 0.15),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 40,
                      color: _primaryTeal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    (name != null && name.isNotEmpty) ? name : '-',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    (role != null && role.isNotEmpty) ? role : 'user',
                    style: const TextStyle(
                      color: _primaryTeal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Divider(height: 28),
                  ListTile(
                    leading: const Icon(
                      Icons.phone_outlined,
                      color: _primaryTeal,
                    ),
                    title: Text(isAr ? 'رقم الموبايل' : 'Phone'),
                    subtitle: Text(
                      (phone != null && phone.isNotEmpty) ? phone : '-',
                    ),
                  ),
                  if (location != null && location.isNotEmpty)
                    ListTile(
                      leading: const Icon(
                        Icons.location_on_outlined,
                        color: _primaryTeal,
                      ),
                      title: Text(isAr ? 'الموقع' : 'Location'),
                      subtitle: Text(location),
                    ),
                ],
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_balance_wallet_outlined),
              title: Text('wallet'.tr()),
              subtitle: Text('${_user['wallet_balance'] ?? 0}'),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => context.setLocale(Locale(isAr ? 'en' : 'ar')),
            icon: const Icon(Icons.language),
            label: Text(isAr ? 'English' : 'العربية'),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => performLogout(context),
            icon: const Icon(Icons.logout),
            label: Text('logout'.tr()),
          ),
        ],
      ),
    ));
  }
}
