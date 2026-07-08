import 'dart:math';
import 'package:flutter/material.dart';

class CustomPieChart extends StatelessWidget {
  final int correct;
  final int wrong;
  final int skipped;
  final double animationValue;

  const CustomPieChart({
    super.key,
    required this.correct,
    required this.wrong,
    required this.skipped,
    this.animationValue = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = correct + wrong + skipped;
    if (total == 0) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'No data available',
            style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF5C3C1C), fontSize: 16),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.black.withValues(alpha: 0.3) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.amber.withValues(alpha: 0.2) : const Color(0xFFFFCC80).withValues(alpha: 0.5), width: 1.5),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ],
      ),
      child: Column(
        children: [
          const Text(
            'Result Analysis (Pie Chart)',
            style: TextStyle(
              color: Colors.amber,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              SizedBox(
                width: 150,
                height: 150,
                child: CustomPaint(
                  painter: _PieChartPainter(
                    correct: correct,
                    wrong: wrong,
                    skipped: skipped,
                    animationValue: animationValue,
                    isDark: isDark,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$total',
                          style: TextStyle(
                            color: isDark ? Colors.white : const Color(0xFF2C1600),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Total Qs',
                          style: TextStyle(
                            color: isDark ? Colors.white70 : const Color(0xFF5C3C1C),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLegendItem(
                    context: context,
                    color: isDark ? Colors.greenAccent : const Color(0xFF2E7D32),
                    label: 'Correct ($correct)',
                  ),
                  const SizedBox(height: 12),
                  _buildLegendItem(
                    context: context,
                    color: isDark ? Colors.redAccent : const Color(0xFFC62828),
                    label: 'Wrong ($wrong)',
                  ),
                  const SizedBox(height: 12),
                  _buildLegendItem(
                    context: context,
                    color: isDark ? Colors.orangeAccent : const Color(0xFFEF6C00),
                    label: 'Skipped ($skipped)',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({required BuildContext context, required Color color, required String label}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF2C1600),
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final int correct;
  final int wrong;
  final int skipped;
  final double animationValue;
  final bool isDark;

  _PieChartPainter({
    required this.correct,
    required this.wrong,
    required this.skipped,
    required this.animationValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = correct + wrong + skipped;
    if (total == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);
    const strokeWidth = 22.0;

    // Draw background track
    final bgPaint = Paint()
      ..color = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    final correctAngle = (correct / total) * 2 * pi * animationValue;
    final wrongAngle = (wrong / total) * 2 * pi * animationValue;
    final skippedAngle = (skipped / total) * 2 * pi * animationValue;

    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);
    var startAngle = -pi / 2; // Start from top

    final correctColor = isDark ? Colors.greenAccent : const Color(0xFF2E7D32);
    final wrongColor = isDark ? Colors.redAccent : const Color(0xFFC62828);
    final skippedColor = isDark ? Colors.orangeAccent : const Color(0xFFEF6C00);

    // Correct Answers (Green)
    if (correctAngle > 0) {
      final correctPaint = Paint()
        ..color = correctColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, correctAngle, false, correctPaint);
      startAngle += correctAngle;
    }

    // Wrong Answers (Red)
    if (wrongAngle > 0) {
      final wrongPaint = Paint()
        ..color = wrongColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, wrongAngle, false, wrongPaint);
      startAngle += wrongAngle;
    }

    // Skipped Answers (Orange)
    if (skippedAngle > 0) {
      final skippedPaint = Paint()
        ..color = skippedColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, skippedAngle, false, skippedPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) {
    return oldDelegate.correct != correct ||
        oldDelegate.wrong != wrong ||
        oldDelegate.skipped != skipped ||
        oldDelegate.animationValue != animationValue ||
        oldDelegate.isDark != isDark;
  }
}

class CustomBarChart extends StatelessWidget {
  final int correct;
  final int wrong;
  final int skipped;
  final double animationValue;

  const CustomBarChart({
    super.key,
    required this.correct,
    required this.wrong,
    required this.skipped,
    this.animationValue = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = correct + wrong + skipped;
    if (total == 0) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'No data available',
            style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF5C3C1C), fontSize: 16),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.black.withValues(alpha: 0.3) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.amber.withValues(alpha: 0.2) : const Color(0xFFFFCC80).withValues(alpha: 0.5), width: 1.5),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ],
      ),
      child: Column(
        children: [
          const Text(
            'Comparative Breakdown (Bar Graph)',
            style: TextStyle(
              color: Colors.amber,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildBar(
                  context: context,
                  label: 'Correct',
                  value: correct,
                  max: total,
                  color: isDark ? Colors.greenAccent : const Color(0xFF2E7D32),
                ),
                _buildBar(
                  context: context,
                  label: 'Wrong',
                  value: wrong,
                  max: total,
                  color: isDark ? Colors.redAccent : const Color(0xFFC62828),
                ),
                _buildBar(
                  context: context,
                  label: 'Skipped',
                  value: skipped,
                  max: total,
                  color: isDark ? Colors.orangeAccent : const Color(0xFFEF6C00),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar({
    required BuildContext context,
    required String label,
    required int value,
    required int max,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final double barHeightFactor = max > 0 ? (value / max) * animationValue : 0.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '$value',
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF2C1600),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double maxHeight = constraints.maxHeight;
              final double height = maxHeight * barHeightFactor;
              return Container(
                width: 32,
                height: height > 0 ? height : 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      color.withValues(alpha: 0.6),
                      color,
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, -2),
                    )
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white70 : const Color(0xFF5C3C1C),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
