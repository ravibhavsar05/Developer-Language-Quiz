import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/quiz_controller.dart';
import '../widgets/custom_charts.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final QuizController controller = Get.find<QuizController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final correct = controller.correctAnswers;
    final wrong = controller.wrongAnswers;
    final skipped = controller.skippedAnswers;
    final pct = controller.scorePercentage;

    // Badges/Status text configuration
    String badgeText = "Keep Practicing!";
    Color badgeColor = isDark ? Colors.redAccent : const Color(0xFFC62828);
    IconData badgeIcon = Icons.error_outline;

    if (pct == 100) {
      badgeText = "Incredible! Perfect Score";
      badgeColor = isDark ? Colors.amber : const Color(0xFFF57C00);
      badgeIcon = Icons.emoji_events;
    } else if (pct >= 70) {
      badgeText = "Excellent Job!";
      badgeColor = isDark ? Colors.greenAccent : const Color(0xFF2E7D32);
      badgeIcon = Icons.thumb_up_alt;
    } else if (pct >= 40) {
      badgeText = "Good Try!";
      badgeColor = isDark ? Colors.orangeAccent : const Color(0xFFEF6C00);
      badgeIcon = Icons.military_tech;
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [const Color(0xFF140226), const Color(0xFF0F001D), Colors.black]
                : [const Color(0xFFFFE0B2), const Color(0xFFFFF3E0), const Color(0xFFFCF8F2)],
          ),
        ),
        child: SafeArea(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Opacity(
                  opacity: value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1.0 - value)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Congratulatory Header
                        Center(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: badgeColor.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: badgeColor, width: 2),
                                ),
                                child: Icon(
                                  badgeIcon,
                                  color: badgeColor,
                                  size: 48,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                badgeText,
                                style: GoogleFonts.poppins(
                                  color: isDark ? Colors.white : const Color(0xFF2C1600),
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Quiz Completed!",
                                style: GoogleFonts.poppins(
                                  color: isDark ? Colors.white54 : const Color(0xFF5C3C1C),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Score percentage ring
                        Center(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 120,
                                height: 120,
                                child: CircularProgressIndicator(
                                  value: (pct / 100) * value,
                                  strokeWidth: 10,
                                  backgroundColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                                  valueColor: AlwaysStoppedAnimation<Color>(badgeColor),
                                ),
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$pct%',
                                    style: TextStyle(
                                      color: badgeColor,
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Score',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Tab Layout for Charts
                        DefaultTabController(
                          length: 2,
                          child: Column(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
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
                                child: TabBar(
                                  indicatorColor: Colors.amber,
                                  indicator: BoxDecoration(
                                    color: Colors.amber.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  labelColor: Colors.amber,
                                  unselectedLabelColor: isDark ? Colors.white60 : const Color(0xFF5C3C1C),
                                  labelStyle: const TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.bold),
                                  tabs: const [
                                    Tab(text: "Pie Chart"),
                                    Tab(text: "Bar Graph"),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 260,
                                child: TabBarView(
                                  physics: const BouncingScrollPhysics(),
                                  children: [
                                    CustomPieChart(
                                      correct: correct,
                                      wrong: wrong,
                                      skipped: skipped,
                                      animationValue: value,
                                    ),
                                    CustomBarChart(
                                      correct: correct,
                                      wrong: wrong,
                                      skipped: skipped,
                                      animationValue: value,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Action Buttons
                        ElevatedButton(
                          onPressed: () => controller.restartQuiz(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 5,
                            shadowColor: Colors.amber.withValues(alpha: 0.3),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.replay, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                "Retry Quiz",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => Get.toNamed('/review'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark ? Colors.white : const Color(0xFF2C1600),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.2) : const Color(0xFF2C1600).withValues(alpha: 0.2)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.playlist_add_check, size: 22),
                              const SizedBox(width: 8),
                              Text(
                                "Review Answers",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => Get.offAllNamed('/home'),
                          style: TextButton.styleFrom(
                            foregroundColor: isDark ? Colors.amber : const Color(0xFFD84315),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            "Back to Main Menu",
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
