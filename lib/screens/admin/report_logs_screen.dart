import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/train_service.dart';

class ReportLogsScreen extends StatefulWidget {
  const ReportLogsScreen({super.key});

  @override
  State<ReportLogsScreen> createState() => _ReportLogsScreenState();
}

class _ReportLogsScreenState extends State<ReportLogsScreen> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    // first load resilient to backend 500
    _future = (() async {
      try {
        return await TrainService.latest();
      } catch (_) {
        return <Map<String, dynamic>>[];
      }
    })();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                borderRadius:
                    BorderRadius.only(bottomRight: Radius.circular(300)),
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
                borderRadius:
                    const BorderRadius.only(topLeft: Radius.circular(300)),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black87),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "Report & Logs",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon:
                            const Icon(Icons.refresh, color: AppColors.primary),
                        onPressed: () {
                          setState(() {
                            _future = TrainService.latest();
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: _future,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Error: ${snapshot.error}',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        final logs = snapshot.data ?? [];
                        if (logs.isEmpty) {
                          return const Center(child: Text('No recent activity.'));
                        }
                        return ListView.builder(
                          itemCount: logs.length,
                          itemBuilder: (context, index) {
                            final m = logs[index];
                            final id =
                                (m['trainId'] ?? m['_id'] ?? 'Train').toString();
                            final lat = (m['latitude'] ?? 0).toString();
                            final lon = (m['longitude'] ?? 0).toString();
                            final ts =
                                (m['ts'] ?? m['lastUpdate'] ?? '').toString();
                            final line =
                                'Train $id • lat=$lat, lon=$lon • at $ts';
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.history,
                                      color: AppColors.primary),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      line,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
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
