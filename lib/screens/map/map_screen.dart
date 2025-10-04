// lib/screens/map/map_screen.dart
import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../constants/env.dart';
import '../../services/api_client.dart';
import '../../services/positions_service.dart';
import '../../services/token_store.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with WidgetsBindingObserver {
  final _map = MapController();

  // services
  late final TokenStore _tokens;
  late final ApiClient _api;
  late final PositionsService _positions;

  io.Socket? _socket;
  StreamSubscription? _timerSub;

  String? _trainId;
  String _trainNumber = '';
  String _trainName = '';

  LatLng _pos = const LatLng(36.8, 10.1); // near Tunis
  String _status = 'loading…';
  DateTime? _lastUpdate;

  bool _booted = false;

  // Sama palette
  static const Color _samaPrimary = Color(0xFF0E5E7F); // deep blue
  static const Color _samaLight = Color(0xFFBFE8F7);   // light blue
  static const Color _cardBg = Colors.white;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tokens = TokenStore();
    _api = ApiClient(_tokens);
    _positions = PositionsService(_api);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_booted) return;
    _booted = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      _trainId = args['_id']?.toString();
      _trainNumber = args['number']?.toString() ?? '';
      _trainName = args['name']?.toString() ?? '';
    }
    _boot();
  }

  Future<void> _boot() async {
    _safeSet(() => _status = 'fetching latest…');
    await _fetchOnce();
    _connectSocket();

    await _timerSub?.cancel();
    _timerSub = Stream.periodic(const Duration(seconds: 10)).listen((_) => _fetchOnce());
  }

  Future<void> _fetchOnce() async {
    try {
      final arr = await _positions.latest();
      final filtered = _applyFilter(arr);
      if (filtered.isNotEmpty) {
        final p = filtered.first;
        final lat = (p['latitude'] as num).toDouble();
        final lng = (p['longitude'] as num).toDouble();
        final ll = LatLng(lat, lng);

        _safeSet(() {
          _pos = ll;
          _lastUpdate = DateTime.now();
          _status = 'OK';
        });

        if (mounted) _map.move(ll, _map.camera.zoom);
      } else {
        _safeSet(() => _status = 'No position yet for this train');
      }
    } catch (e) {
      _safeSet(() => _status = 'Fetch error: $e');
    }
  }

  List<Map<String, dynamic>> _applyFilter(List<Map<String, dynamic>> arr) {
    if (_trainId == null && _trainNumber.isEmpty) return arr;
    return arr.where((m) {
      final id = (m['trainId'] ?? '').toString();
      final number = (m['number'] ?? '').toString();
      final byId = _trainId != null && id == _trainId;
      final byNumber = _trainNumber.isNotEmpty && number == _trainNumber;
      return byId || byNumber || (_trainId == null && _trainNumber.isEmpty);
    }).toList();
  }

  void _connectSocket() async {
    try {
      final token = await _tokens.access();
      final s = io.io(
        Env.socketBase,
        io.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .setExtraHeaders(token != null ? {'Authorization': 'Bearer $token'} : {})
            .build(),
      );

      s.onConnect((_) => _safeSet(() => _status = 'socket connected'));
      s.onConnectError((err) => _safeSet(() => _status = 'socket error: $err'));
      s.onDisconnect((_) => _safeSet(() => _status = 'socket disconnected'));

      s.on('positionUpdate', (data) {
        if (!mounted) return;
        if (data is Map) {
          final map = data.map((k, v) => MapEntry(k.toString(), v));
          final filtered = _applyFilter([map]);
          if (filtered.isEmpty) return;

          final lat = (map['latitude'] as num?)?.toDouble();
          final lng = (map['longitude'] as num?)?.toDouble();
          if (lat == null || lng == null) return;

          final ll = LatLng(lat, lng);
          _safeSet(() {
            _pos = ll;
            _lastUpdate = DateTime.now();
          });
          if (mounted) _map.move(ll, _map.camera.zoom);
        }
      });

      s.connect();
      _socket = s;
    } catch (e) {
      _safeSet(() => _status = 'socket init failed: $e');
    }
  }

  void _safeSet(VoidCallback fn) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(fn);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timerSub?.cancel();
    _timerSub = null;

    if (_socket != null) {
      try {
        _socket!.off('positionUpdate');
        _socket!.disconnect();
        _socket!.dispose();
      } catch (_) {}
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (_trainName.isNotEmpty) _trainName,
      if (_trainNumber.isNotEmpty) '#$_trainNumber',
      if (_lastUpdate != null) 'Last: ${_lastUpdate!.toIso8601String()}',
    ].join('   ');

    return Scaffold(
      // === ONLY BACKGROUND CHANGED TO SAMA THEME ===
      body: Stack(
        children: [
          const _SamaBackdrop(), // white + corner arcs
          SafeArea(
            child: Column(
              children: [
                // top card (same info, light theme)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Live Train Map',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            color: _samaPrimary,
                            letterSpacing: 0.2,
                          ),
                        ),
                        if (subtitle.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black.withOpacity(0.6),
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _StatusDot(status: _status, light: true),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _status,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            _PlainIconButton(
                              icon: Icons.refresh,
                              onTap: _fetchOnce,
                              tooltip: 'Refresh',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // map card (unchanged behavior)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        children: [
                          // white underlay to match Sama card look
                          Container(color: Colors.white),
                          FlutterMap(
                            mapController: _map,
                            options: MapOptions(
                              initialCenter: _pos,
                              initialZoom: 13,
                              interactionOptions: const InteractionOptions(
                                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                              ),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.example.sncft_app',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: _pos,
                                    width: 44,
                                    height: 44,
                                    child: const _PulsingTrainMarker(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          // current-location floating button (light theme)
                          Positioned(
                            right: 12,
                            bottom: 12,
                            child: _PlainIconButton(
                              icon: Icons.my_location,
                              onTap: () {
                                if (mounted) _map.move(_pos, _map.camera.zoom);
                              },
                              tooltip: 'Center on train',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ====== SAMA BACKDROP (white + two artistic corner arcs) ======
class _SamaBackdrop extends StatelessWidget {
  const _SamaBackdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Stack(
        children: const [
          // Top-left dark blue arc
          _CornerArc(
            color: _MapScreenState._samaPrimary,
            diameter: 260,
            offsetX: -60,
            offsetY: -80,
            alignment: Alignment.topLeft,
          ),
          // Bottom-right light blue arc
          _CornerArc(
            color: _MapScreenState._samaLight,
            diameter: 300,
            offsetX: -70,
            offsetY: -70,
            alignment: Alignment.bottomRight,
          ),
        ],
      ),
    );
  }
}

class _CornerArc extends StatelessWidget {
  final Color color;
  final double diameter;
  final double offsetX;
  final double offsetY;
  final Alignment alignment;

  const _CornerArc({
    required this.color,
    required this.diameter,
    required this.offsetX,
    required this.offsetY,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Transform.translate(
        offset: Offset(
          alignment == Alignment.topLeft ? offsetX : offsetX,
          alignment == Alignment.topLeft ? offsetY : offsetY,
        ),
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

// ====== Buttons / small widgets adjusted for light theme ======
class _PlainIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const _PlainIconButton({required this.icon, required this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final btn = Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: _MapScreenState._samaPrimary, size: 20),
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: btn) : btn;
  }
}

class _StatusDot extends StatelessWidget {
  final String status;
  final bool light;
  const _StatusDot({required this.status, this.light = false});

  Color get _color {
    final s = status.toLowerCase();
    if (s.contains('ok') || s.contains('connected')) return const Color(0xFF14A66B);
    if (s.contains('fetch') || s.contains('loading')) return const Color(0xFFE6A700);
    if (s.contains('error') || s.contains('disconnected')) return const Color(0xFFD64545);
    return light ? Colors.black38 : Colors.white70;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
    );
  }
}

class _PulsingTrainMarker extends StatefulWidget {
  const _PulsingTrainMarker();

  @override
  State<_PulsingTrainMarker> createState() => _PulsingTrainMarkerState();
}

class _PulsingTrainMarkerState extends State<_PulsingTrainMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = CurvedAnimation(parent: _c, curve: Curves.easeOut).value;
        final radius = 10 + 10 * t;
        final opacity = (1 - t).clamp(0.0, 1.0);

        return Stack(
          alignment: Alignment.center,
          children: [
            // pulse ring
            Container(
              width: radius * 2,
              height: radius * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0EA5FF).withOpacity(0.12 * opacity),
                border: Border.all(
                  color: const Color(0xFF0EA5FF).withOpacity(0.24 * opacity),
                  width: 2,
                ),
              ),
            ),
            // dot + icon
            Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: Color(0xFF0EA5FF),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x400EA5FF),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
            const Icon(Icons.train, size: 18, color: Colors.white),
          ],
        );
      },
    );
  }
}
