import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../constants/app_colors.dart';

// use the same stack you already have elsewhere
import '../../services/token_store.dart';
import '../../services/api_client.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;

  // Use your ApiClient so the Authorization header is attached
  late final ApiClient _api;

  bool _loading = true;
  String? _error;

  List<_LogItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _api = ApiClient(TokenStore());

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final Response res = await _api.dio.get(
        '/logs',
        options: Options(validateStatus: (_) => true),
      );

      if (res.statusCode == 200 && res.data is List) {
        final raw = res.data as List;
        final parsed = <_LogItem>[];

        for (final e in raw) {
          if (e is Map) {
            final action = (e['action'] ?? '').toString();
            final user = (e['user'] ?? '').toString();

            // details might be a map or string
            String detailsMsg = '';
            final details = e['details'];
            if (details is Map) {
              detailsMsg = (details['message'] ?? '').toString();
              if (detailsMsg.isEmpty && details['alertId'] != null) {
                detailsMsg = 'alert: ${details['alertId']}';
              }
            } else if (details is String) {
              detailsMsg = details;
            }

            // createdAt / timestamp
            final createdRaw =
                (e['createdAt'] ?? e['timestamp'] ?? e['time'] ?? '').toString();
            final createdAt = _tryParseIso(createdRaw);

            parsed.add(
              _LogItem(
                title: action.isNotEmpty ? action : 'Log',
                subtitle: detailsMsg.isNotEmpty ? detailsMsg : user,
                user: user,
                createdAt: createdAt,
              ),
            );
          } else {
            // Element is a plain string or something unexpected
            parsed.add(
              _LogItem(
                title: 'Log',
                subtitle: e.toString(),
                user: '',
                createdAt: null,
              ),
            );
          }
        }

        setState(() => _items = parsed);
      } else if (res.statusCode == 200 && res.data is! List) {
        setState(() => _error = 'Unexpected response shape.');
      } else {
        setState(() => _error = 'Failed (${res.statusCode}) to load logs.');
      }
    } catch (e) {
      setState(() => _error = 'Failed to load history: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  DateTime? _tryParseIso(String s) {
    if (s.isEmpty) return null;
    try {
      return DateTime.parse(s).toLocal();
    } catch (_) {
      return null;
    }
  }

  String _formatTs(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Artistic Top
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
          // Artistic Bottom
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

          // ← Cancel button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 8),
              child: Material(
                color: Colors.white.withOpacity(0.7),
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.black87),
                  tooltip: 'Cancel',
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),

          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      "History",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_loading) const LinearProgressIndicator(minHeight: 3),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 10),

                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _load,
                        child: (_items.isEmpty && !_loading && _error == null)
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [
                                  _emptyCard(),
                                ],
                              )
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: _items.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final item = _items[index];
                                  return _logCard(item);
                                },
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.history, color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('No history',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87)),
                SizedBox(height: 4),
                Text('No history available yet.',
                    style: TextStyle(fontSize: 13, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _logCard(_LogItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.history, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (item.user.isNotEmpty)
                      Row(
                        children: [
                          const Icon(Icons.person_outline,
                              size: 14, color: Colors.black45),
                          const SizedBox(width: 4),
                          Text(
                            item.user,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ),
                    if (item.createdAt != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _formatTs(item.createdAt!),
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black87),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LogItem {
  final String title;
  final String subtitle;
  final String user;
  final DateTime? createdAt;

  const _LogItem({
    required this.title,
    required this.subtitle,
    required this.user,
    required this.createdAt,
  });
}
