import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/settings_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _svc = SettingsService();

  bool _loading = true;
  String? _error;

  // Safety alerts
  bool _overspeed = true;
  bool _stopped = true;
  bool _gpsLost = true;
  bool _connLost = true;

  // Operational updates
  bool _maintenance = false;
  bool _schedule = true;

  // Preferences
  bool _criticalOnly = false;
  bool _sound = true;
  bool _vibration = true;

  // Setting keys (server: /api/settings/:key)
  static const _kOverspeed = 'notif_overspeed';
  static const _kStopped = 'notif_stopped';
  static const _kGpsLost = 'notif_gps_lost';
  static const _kConnLost = 'notif_conn_lost';

  static const _kMaint = 'notif_maintenance';
  static const _kSchedule = 'notif_schedule';

  static const _kCriticalOnly = 'notif_critical_only';
  static const _kSound = 'notif_sound';
  static const _kVibration = 'notif_vibration';

  // Parse any backend value into a bool, safely.
  bool _toBool(dynamic v, {required bool fallback}) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.trim().toLowerCase();
      if (s == 'true' || s == '1' || s == 'yes' || s == 'on') return true;
      if (s == 'false' || s == '0' || s == 'no' || s == 'off') return false;
    }
    return fallback;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // allow whatever the service returns (bool OR String)
      final results = await Future.wait<dynamic>([
        _svc.getBool(_kOverspeed, fallback: _overspeed),
        _svc.getBool(_kStopped, fallback: _stopped),
        _svc.getBool(_kGpsLost, fallback: _gpsLost),
        _svc.getBool(_kConnLost, fallback: _connLost),
        _svc.getBool(_kMaint, fallback: _maintenance),
        _svc.getBool(_kSchedule, fallback: _schedule),
        _svc.getBool(_kCriticalOnly, fallback: _criticalOnly),
        _svc.getBool(_kSound, fallback: _sound),
        _svc.getBool(_kVibration, fallback: _vibration),
      ]);

      if (!mounted) return;
      setState(() {
        _overspeed = _toBool(results[0], fallback: _overspeed);
        _stopped = _toBool(results[1], fallback: _stopped);
        _gpsLost = _toBool(results[2], fallback: _gpsLost);
        _connLost = _toBool(results[3], fallback: _connLost);
        _maintenance = _toBool(results[4], fallback: _maintenance);
        _schedule = _toBool(results[5], fallback: _schedule);
        _criticalOnly = _toBool(results[6], fallback: _criticalOnly);
        _sound = _toBool(results[7], fallback: _sound);
        _vibration = _toBool(results[8], fallback: _vibration);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save(String key, bool value) async {
    try {
      await _svc.setBool(key, value);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save "$key": $e')),
      );
      _load(); // reload to revert UI if server rejected
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabledByCritical = _criticalOnly;

    return Scaffold(
      body: Stack(
        children: [
          // top blob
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
          // bottom blob
          Positioned(
            bottom: -110,
            right: -110,
            child: Container(
              width: 270,
              height: 270,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(.3),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(300),
                ),
              ),
            ),
          ),

          // Back (return) button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 8),
              child: Material(
                color: Colors.white.withOpacity(.8),
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black87),
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Back',
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 64, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_loading) const LinearProgressIndicator(minHeight: 3),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  const SizedBox(height: 8),

                  Expanded(
                    child: ListView(
                      children: [
                        _section(
                          title: 'Safety alerts',
                          children: [
                            _rowSwitch(
                              icon: Icons.speed,
                              label: 'Overspeed detected',
                              value: _overspeed,
                              onChanged: (v) {
                                setState(() => _overspeed = v);
                                _save(_kOverspeed, v);
                              },
                            ),
                            _rowSwitch(
                              icon: Icons.pause_circle_filled_outlined,
                              label: 'Train stopped (anomalous)',
                              value: _stopped,
                              onChanged: (v) {
                                setState(() => _stopped = v);
                                _save(_kStopped, v);
                              },
                            ),
                            _rowSwitch(
                              icon: Icons.gps_off,
                              label: 'GPS signal lost',
                              value: _gpsLost,
                              onChanged: (v) {
                                setState(() => _gpsLost = v);
                                _save(_kGpsLost, v);
                              },
                            ),
                            _rowSwitch(
                              icon: Icons.wifi_off,
                              label: 'Connection lost',
                              value: _connLost,
                              onChanged: (v) {
                                setState(() => _connLost = v);
                                _save(_kConnLost, v);
                              },
                            ),
                          ],
                        ),

                        _section(
                          title: 'Operational updates',
                          children: [
                            _rowSwitch(
                              icon: Icons.engineering_outlined,
                              label: 'Maintenance announcements',
                              value: _maintenance,
                              onChanged: (v) {
                                setState(() => _maintenance = v);
                                _save(_kMaint, v);
                              },
                              enabled: !disabledByCritical,
                            ),
                            _rowSwitch(
                              icon: Icons.event_repeat,
                              label: 'Schedule changes & delays',
                              value: _schedule,
                              onChanged: (v) {
                                setState(() => _schedule = v);
                                _save(_kSchedule, v);
                              },
                              enabled: !disabledByCritical,
                            ),
                          ],
                        ),

                        _section(
                          title: 'Preferences',
                          children: [
                            _rowSwitch(
                              icon: Icons.warning_amber_outlined,
                              label: 'Critical-only mode',
                              subtitle: 'Only show safety-critical alerts',
                              value: _criticalOnly,
                              onChanged: (v) {
                                setState(() => _criticalOnly = v);
                                _save(_kCriticalOnly, v);
                              },
                            ),
                            _rowSwitch(
                              icon: Icons.volume_up_outlined,
                              label: 'Sound',
                              value: _sound,
                              onChanged: (v) {
                                setState(() => _sound = v);
                                _save(_kSound, v);
                              },
                            ),
                            _rowSwitch(
                              icon: Icons.vibration,
                              label: 'Vibration',
                              value: _vibration,
                              onChanged: (v) {
                                setState(() => _vibration = v);
                                _save(_kVibration, v);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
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

  // ----- UI bits -----
  Widget _section({required String title, required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.black54,
              )),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.06),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                for (int i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, thickness: 1, color: Color(0xFFEFF1F4)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: children[i],
                  ),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowSwitch({
    required IconData icon,
    required String label,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool enabled = true,
  }) {
    final row = Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.accent.withOpacity(.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14)),
              if (subtitle != null)
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.black45)),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );

    // Dim when disabled by critical-only mode
    return Opacity(opacity: enabled ? 1 : .45, child: row);
  }
}
