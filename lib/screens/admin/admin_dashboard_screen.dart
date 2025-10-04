import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/train_service.dart';
import '../../models/train.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Future<_DashStats>? _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_DashStats> _load() async {
    final trains = await TrainService.getAll();
    final total = trains.length;
    final active =
        trains.where((t) => t.status.toLowerCase() == 'active').length;

    // "GPS Lost": no update for > 5 minutes or coordinates 0/0
    final now = DateTime.now();
    final gpsLost = trains.where((t) {
      if ((t.latitude == 0 && t.longitude == 0) || t.lastUpdate == null) {
        return true;
      }
      return now.difference(t.lastUpdate!).inMinutes > 5;
    }).length;

    // Be resilient to backend 500 on /trains/latest
    List<Map<String, dynamic>> latest = const [];
    try {
      latest = await TrainService.latest();
    } catch (_) {
      latest = const [];
    }

    final activeAlerts = latest.where((m) {
      final fix = (m['fix'] ?? 'unknown').toString().toLowerCase();
      return fix == 'unknown';
    }).length;

    return _DashStats(
      total: total,
      users: 0,
      activeAlerts: activeAlerts,
      gpsLost: gpsLost,
      active: active,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background blobs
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
            bottom: -100,
            right: -100,
            child: Container(
              width: 250,
              height: 250,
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
                  // Back + refresh row
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black87),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      IconButton(
                        icon:
                            const Icon(Icons.refresh, color: AppColors.primary),
                        onPressed: () {
                          setState(() {
                            _future = _load(); // setState returns void
                          });
                        },
                        tooltip: 'Refresh',
                      ),
                    ],
                  ),
                  const Center(
                    child: Text(
                      'Admin Dashboard',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Stats cards
                  Expanded(
                    child: FutureBuilder<_DashStats>(
                      future: _future,
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (snap.hasError) {
                          return Center(
                            child: Text(
                              'Error: ${snap.error}',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        final s = snap.data!;
                        return GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          children: [
                            _DashboardCard(
                              title: 'Total Trains',
                              count: '${s.total}',
                              icon: Icons.train,
                            ),
                            _DashboardCard(
                              title: 'Active Trains',
                              count: '${s.active}',
                              icon: Icons.directions_railway,
                            ),
                            _DashboardCard(
                              title: 'Active Alerts',
                              count: '${s.activeAlerts}',
                              icon: Icons.warning,
                            ),
                            _DashboardCard(
                              title: 'GPS Lost',
                              count: '${s.gpsLost}',
                              icon: Icons.gps_off,
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Manage Trains
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, '/admin/trains');
                    },
                    icon: const Icon(Icons.train),
                    label: const Text("Manage Trains"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // System Settings
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, '/admin-settings');
                    },
                    icon: const Icon(Icons.settings),
                    label: const Text("System Settings"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // View Logs
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, '/admin-logs');
                    },
                    icon: const Icon(Icons.receipt_long),
                    label: const Text("View Logs"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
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
}

class _DashStats {
  final int total;
  final int users; // reserved for future
  final int activeAlerts;
  final int gpsLost;
  final int active;
  _DashStats({
    required this.total,
    required this.users,
    required this.activeAlerts,
    required this.gpsLost,
    required this.active,
  });
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  const _DashboardCard({
    required this.title,
    required this.count,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(
            count,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
