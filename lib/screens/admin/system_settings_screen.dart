import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  bool notificationsEnabled = true;
  bool maintenanceMode = false;
  bool gpsTracking = true;

  // If you later expose /api/settings on backend, you can load/save here.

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
                borderRadius: BorderRadius.only(bottomRight: Radius.circular(300)),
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
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(300)),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black87),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "System Settings",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          // TODO: Save to backend when endpoint exists
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Settings saved (local).')),
                          );
                        },
                        icon: const Icon(Icons.save, color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildToggle(
                    label: 'Enable Notifications',
                    value: notificationsEnabled,
                    onChanged: (val) => setState(() => notificationsEnabled = val),
                  ),
                  _buildToggle(
                    label: 'Maintenance Mode',
                    value: maintenanceMode,
                    onChanged: (val) => setState(() => maintenanceMode = val),
                  ),
                  _buildToggle(
                    label: 'GPS Tracking',
                    value: gpsTracking,
                    onChanged: (val) => setState(() => gpsTracking = val),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggle({required String label, required bool value, required void Function(bool) onChanged}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 3))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Switch(value: value, onChanged: onChanged, activeColor: AppColors.primary),
        ],
      ),
    );
  }
}
