import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../constants/app_colors.dart';
import '../../services/api_client.dart';
import '../../services/token_store.dart';
import '../../services/alerts_service.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  late final TokenStore _tokens;
  late final ApiClient _api;
  late final AlertsService _alerts;

  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _tokens = TokenStore();
    _api = ApiClient(_tokens);
    _alerts = AlertsService(_api);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _alerts.list();
      if (!mounted) return;
      setState(() => _items = list);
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

  // Map backend type -> icon + title/subtitle
  (_AlertVisual, String title, String subtitle) _visual(Map<String, dynamic> a) {
    final type = (a['type'] ?? 'GENERIC').toString();
    final status = (a['status'] ?? 'open').toString(); // you keep status
    final msg = (a['message'] ?? '').toString();
    final train = (a['trainNumber'] ?? '').toString();
    final meta = (a['meta'] ?? {}) as Map? ?? {};
    String title = 'Open';
    String subtitle = msg.isNotEmpty ? msg : '';

    IconData icon = Icons.notification_important_outlined;
    Color color = Colors.orange;

    switch (type) {
      case 'OVERSPEED':
        icon = Icons.speed;
        color = const Color(0xFF1565C0);
        title = 'Over-speed';
        final speed = meta['speed'];
        final limit = meta['limit'];
        subtitle = 'Train ${train.isNotEmpty ? train : '#?'} at ${speed ?? '?'} km/h (limit ${limit ?? '?'})';
        break;
      case 'GPS_LOST':
        icon = Icons.gps_off;
        color = Colors.redAccent;
        title = 'GPS Signal Lost';
        final m = meta['lastFixMinutes'];
        subtitle = 'No GPS from ${train.isNotEmpty ? train : 'train'} for ${m ?? '?'} min';
        break;
      case 'CONNECTION_LOST':
        icon = Icons.wifi_off;
        color = Colors.deepOrange;
        title = 'Connection Lost';
        final m = meta['lastSeenMinutes'];
        subtitle = 'No telemetry from ${train.isNotEmpty ? train : 'train'} for ${m ?? '?'} min';
        break;
      case 'STOPPED':
        icon = Icons.stop_circle_outlined;
        color = Colors.purple;
        title = 'Train Stopped';
        subtitle = '${train.isNotEmpty ? train : 'Train'} not moving for ${meta['minutes'] ?? '?'} min';
        break;
      case 'DELAY':
        icon = Icons.access_time;
        color = Colors.amber[800]!;
        title = 'Train Delayed';
        subtitle = '${train.isNotEmpty ? train : 'Train'} delayed ${meta['minutes'] ?? '?'} min';
        break;
      default:
        icon = Icons.info_outline;
        color = Colors.blueGrey;
        title = status[0].toUpperCase() + status.substring(1);
        subtitle = msg.isNotEmpty ? msg : 'Train ${train.isNotEmpty ? train : ''}'.trim();
    }

    return (_AlertVisual(icon, color), title, subtitle);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -100, left: -100,
            child: Container(
              width: 240, height: 240,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(bottomRight: Radius.circular(300)),
              ),
            ),
          ),
          Positioned(
            bottom: -100, right: -100,
            child: Container(
              width: 240, height: 240,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.3),
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(300)),
              ),
            ),
          ),

          // ← Back button
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 8, top: 8),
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
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    'Alerts',
                    style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const LinearProgressIndicator(minHeight: 3)
                  else if (_error != null)
                    Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_error!, maxLines: 3)),
                        TextButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    )
                  else
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          itemCount: _items.length,
                          itemBuilder: (context, i) {
                            final a = _items[i];
                            final (vis, title, subtitle) = _visual(a);
                            return _alertTile(vis, title, subtitle);
                          },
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

  Widget _alertTile(_AlertVisual v, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: v.color.withOpacity(.12),
            child: Icon(v.icon, color: v.color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertVisual {
  final IconData icon;
  final Color color;
  const _AlertVisual(this.icon, this.color);
}
