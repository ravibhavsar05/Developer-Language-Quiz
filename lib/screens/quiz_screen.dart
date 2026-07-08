import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/quiz_controller.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final QuizController controller = Get.find<QuizController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          controller.stopTimer();
        }
      },
      child: Scaffold(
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
          child: Obx(() {
            if (controller.questions.isEmpty) {
              return const Center(
                child: Text(
                  'No questions available.',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              );
            }

            final currentIdx = controller.currentQuestionIndex.value;
            final question = controller.questions[currentIdx];
            final total = controller.questions.length;
            final progress = (currentIdx + 1) / total;

            // Timer color logic
            final seconds = controller.remainingSeconds.value;
            Color timerColor = isDark ? Colors.greenAccent : const Color(0xFF2E7D32);
            if (seconds <= 3) {
              timerColor = isDark ? Colors.redAccent : const Color(0xFFC62828);
            } else if (seconds <= 6) {
              timerColor = isDark ? Colors.orangeAccent : const Color(0xFFEF6C00);
            }

            // Pulsating tic-tic effect
            final progressVal = controller.timerProgress.value;
            final double secondsFraction = (progressVal * controller.maxTimeSeconds) % 1.0;
            final double pulse = secondsFraction > 0.7 ? (secondsFraction - 0.7) / 0.3 : 0.0;
            final double scale = 1.0 + (pulse * 0.15);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              child: Column(
                children: [
                  // App Bar / Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () {
                          // Show exit confirmation dialog
                          Get.dialog(
                            AlertDialog(
                              backgroundColor: isDark ? const Color(0xFF1E0A36) : Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              title: Text(
                                'Leave Quiz?',
                                style: TextStyle(color: isDark ? Colors.amber : const Color(0xFFD84315)),
                              ),
                              content: Text(
                                'Are you sure you want to leave the quiz? Your progress will be lost.',
                                style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF5C3C1C)),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Get.back(),
                                  child: Text('Cancel',
                                      style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF5C3C1C))),
                                ),
                                TextButton(
                                  onPressed: () {
                                    controller.stopTimer();
                                    Get.back();
                                    Get.offAllNamed('/home');
                                  },
                                  child: const Text('Exit Quiz',
                                      style: TextStyle(color: Colors.redAccent)),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : const Color(0xFF2C1600)),
                      ),
                      Text(
                        controller.selectedCategory.title,
                        style: GoogleFonts.poppins(
                          color: isDark ? Colors.amber : const Color(0xFFD84315),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 48), // Spacing placeholder
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Progress Bar
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Question ${currentIdx + 1} / $total',
                            style: TextStyle(
                              color: isDark ? Colors.white70 : const Color(0xFF5C3C1C),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Score: ${controller.correctAnswers}',
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.white12,
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Timer section
                  Center(
                    child: Transform.scale(
                      scale: scale,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 80,
                            height: 80,
                            child: CircularProgressIndicator(
                              value: controller.timerProgress.value,
                              strokeWidth: 8,
                              backgroundColor: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08),
                              valueColor: AlwaysStoppedAnimation<Color>(timerColor),
                            ),
                          ),
                          Text(
                            '$seconds',
                            style: TextStyle(
                              color: timerColor,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Tic-Tic display
                  Transform.scale(
                    scale: scale,
                    child: Text(
                      'Ticking...',
                      style: GoogleFonts.poppins(
                        color: timerColor.withValues(alpha: 0.85),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Question Card
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFFFCC80).withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isDark ? Colors.black.withValues(alpha: 0.4) : Colors.black.withValues(alpha: 0.05),
                            blurRadius: 15,
                            spreadRadius: isDark ? -5 : 0,
                            offset: isDark ? Offset.zero : const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Center(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Text(
                            question.question,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: isDark ? Colors.white : const Color(0xFF2C1600),
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Options List
                  Column(
                    children: question.options.map((option) {
                      final isSelected = controller.selectedOption.value == option;
                      final isAnswered = controller.isAnswered.value;
                      final isCorrectOption = question.answer == option;

                      Color cardBg = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white;
                      Color borderColor = isDark ? Colors.white.withValues(alpha: 0.12) : const Color(0xFFFFCC80).withValues(alpha: 0.5);
                      Widget? trailingIcon;

                      if (isAnswered) {
                        if (isCorrectOption) {
                          // Correct option is always green
                          cardBg = isDark ? Colors.green.withValues(alpha: 0.15) : const Color(0xFFE8F5E9);
                          borderColor = isDark ? Colors.greenAccent : const Color(0xFF2E7D32);
                          trailingIcon = Icon(Icons.check_circle,
                              color: isDark ? Colors.greenAccent : const Color(0xFF2E7D32));
                        } else if (isSelected) {
                          // Selected wrong option is red
                          cardBg = isDark ? Colors.red.withValues(alpha: 0.15) : const Color(0xFFFFEBEE);
                          borderColor = isDark ? Colors.redAccent : const Color(0xFFC62828);
                          trailingIcon = Icon(Icons.cancel,
                              color: isDark ? Colors.redAccent : const Color(0xFFC62828));
                        } else {
                          // Unselected wrong options are faded
                          cardBg = isDark ? Colors.white.withValues(alpha: 0.02) : Colors.black.withValues(alpha: 0.02);
                          borderColor = isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.05);
                        }
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: isAnswered ? null : () => controller.selectOption(option),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                                decoration: BoxDecoration(
                                  color: cardBg,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: borderColor,
                                    width: 1.5,
                                  ),
                                  boxShadow: isDark
                                      ? null
                                      : [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.03),
                                            blurRadius: 6,
                                            offset: const Offset(0, 3),
                                          )
                                        ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        option,
                                        style: GoogleFonts.poppins(
                                          color: isAnswered
                                              ? (isCorrectOption
                                                  ? (isDark ? Colors.greenAccent : const Color(0xFF2E7D32))
                                                  : (isSelected
                                                      ? (isDark ? Colors.redAccent : const Color(0xFFC62828))
                                                      : Colors.grey))
                                              : (isDark ? Colors.white : const Color(0xFF2C1600)),
                                          fontSize: 16,
                                          fontWeight: isSelected || (isAnswered && isCorrectOption)
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    ?trailingIcon,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    ),
  );
}
}
