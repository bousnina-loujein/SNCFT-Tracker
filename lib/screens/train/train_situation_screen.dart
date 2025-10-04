import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class TrainSituationScreen extends StatelessWidget {
  const TrainSituationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Top blob
          Positioned(
            top: -110,
            left: -110,
            child: Container(
              width: 280,
              height: 280,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(300),
                ),
              ),
            ),
          ),
          // Bottom blob
          Positioned(
            bottom: -110,
            right: -110,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.28),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(300),
                ),
              ),
            ),
          ),

          // Back
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 8),
              child: Material(
                color: Colors.white.withOpacity(.8),
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black87),
                  tooltip: 'Back',
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'Train Situation',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: const [
                      Expanded(
                        child: _KpiCard(
                          icon: Icons.speed,
                          label: 'Speed',
                          value: '98 km/h',
                          progress: 0.65,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _KpiCard(
                          icon: Icons.thermostat,
                          label: 'Temperature',
                          value: '36.8 °C',
                          progress: 0.37,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      Expanded(
                        child: _KpiCard(
                          icon: Icons.vibration,
                          label: 'Vibration',
                          value: 'Low',
                          progress: 0.22,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _KpiCard(
                          icon: Icons.bolt_outlined,
                          label: 'Power',
                          value: '82 %',
                          progress: 0.82,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  const _SectionTitle('Speed (last 10 min)'),
                  const SizedBox(height: 8),
                  const _ChartCard(points: [64, 70, 63, 66, 72, 78, 74, 69, 71, 68]),
                  const SizedBox(height: 16),

                  const _SectionTitle('Sensors status'),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView(
                      children: const [
                        _SensorTile(name: 'GPS', ok: true),
                        _SensorTile(name: 'IMU / Accel', ok: true),
                        _SensorTile(name: 'Door Sensor', ok: false),
                        _SensorTile(name: 'Brake Pressure', ok: true),
                        _SensorTile(name: 'Cabin Temp', ok: true),
                        _SensorTile(name: 'Network Link', ok: true),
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
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final double progress;

  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.06),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(.22),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              const Spacer(),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 6,
              backgroundColor: const Color(0xFFEFF2F6),
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style:
          const TextStyle(fontWeight: FontWeight.w700, color: Colors.black54),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final List<double> points;
  const _ChartCard({required this.points});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.06),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: CustomPaint(
        painter: _MiniLinePainter(points),
        child: Container(),
      ),
    );
  }
}

class _MiniLinePainter extends CustomPainter {
  final List<double> values;
  _MiniLinePainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final bg = Paint()
      ..color = const Color(0xFFEFF2F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final baselineY = size.height - 26;
    canvas.drawLine(Offset(0, baselineY), Offset(size.width, baselineY), bg);

    final minV = values.reduce((a, b) => a < b ? a : b);
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final range = (maxV - minV).abs() < 0.01 ? 1.0 : maxV - minV;

    final stepX = size.width / (values.length - 1);
    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final norm = (values[i] - minV) / range;
      final y = (size.height - 30) * (1 - norm) + 6;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final stroke = Paint
      ()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _MiniLinePainter oldDelegate) =>
      oldDelegate.values != values;
}

class _SensorTile extends StatelessWidget {
  final String name;
  final bool ok;
  const _SensorTile({required this.name, required this.ok});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.sensors, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: (ok ? Colors.green : Colors.red).withOpacity(.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              ok ? 'OK' : 'Fault',
              style: TextStyle(
                fontSize: 12,
                color: ok ? Colors.green[700] : Colors.red[700],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
