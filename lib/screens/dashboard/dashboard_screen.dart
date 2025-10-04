import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../constants/app_colors.dart';

// services
import '../../services/token_store.dart';
import '../../services/api_client.dart';
import '../../services/trains_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final TokenStore _tokens;
  late final ApiClient _api;
  late final TrainsService _trains;

  bool _loading = true;
  String? _error;

  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _tokens = TokenStore();
    _api = ApiClient(_tokens);
    _trains = TrainsService(_api);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final list = await _trains.list();

      final typed = list
          .where((e) => e is Map)
          .map<Map<String, dynamic>>(
            (e) => e is Map<String, dynamic>
                ? e
                : Map<String, dynamic>.from(e as Map),
          )
          .toList();

      if (!mounted) return;
      setState(() => _items = typed);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.response?.data?.toString() ?? e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _open(String route) {
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 250,
              height: 250,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(300),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            right: -120,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.3),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(300),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),

                  // ✅ Back button
                  Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      color: Colors.white.withOpacity(0.7),
                      shape: const CircleBorder(),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black87),
                        onPressed: () => Navigator.pop(context),
                        tooltip: 'Back',
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ✅ Centered title
                  const Center(
                    child: Text(
                      'Dashboard',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: [
                        _tile(
                          icon: Icons.map_outlined,
                          title: 'Live Map',
                          onTap: () => _open('/map'),
                        ),
                        _tile(
                          icon: Icons.warning_amber_outlined,
                          title: 'Alerts',
                          onTap: () => _open('/alerts'),
                        ),
                        _tile(
                          icon: Icons.person_outline,
                          title: 'Profile',
                          onTap: () => _open('/profile'),
                        ),
                        _tile(
                          icon: Icons.settings_outlined,
                          title: 'Settings',
                          onTap: () => _open('/settings'),
                        ),
                        _tile(
                          icon: Icons.history,
                          title: 'History',
                          onTap: () => _open('/history'),
                        ),
                        _tile(
                          icon: Icons.train,
                          title: 'Train Situation',
                          onTap: () => _open('/train-situation'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 36, color: AppColors.primary),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
