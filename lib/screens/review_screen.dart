import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/quiz_controller.dart';

class ReviewScreen extends StatelessWidget {
  ReviewScreen({super.key});

  final QuizController controller = Get.find<QuizController>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : const Color(0xFF2C1600)),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Answer Review",
                      style: GoogleFonts.poppins(
                        color: isDark ? Colors.amber : const Color(0xFFD84315),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Review List
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16.0),
                  itemCount: controller.attempts.length,
                  itemBuilder: (context, index) {
                    final attempt = controller.attempts[index];
                    final question = attempt.question;
                    final isCorrect = attempt.isCorrect;
                    final isSkipped = attempt.selectedOption == null;

                    Color statusColor = isDark ? Colors.greenAccent : const Color(0xFF2E7D32);
                    String statusText = "Correct";
                    IconData statusIcon = Icons.check_circle_outline;

                    if (isSkipped) {
                      statusColor = isDark ? Colors.orangeAccent : const Color(0xFFEF6C00);
                      statusText = "Skipped (Time Out)";
                      statusIcon = Icons.timer_off_outlined;
                    } else if (!isCorrect) {
                      statusColor = isDark ? Colors.redAccent : const Color(0xFFC62828);
                      statusText = "Incorrect";
                      statusIcon = Icons.highlight_off_outlined;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16.0),
                      padding: const EdgeInsets.all(18.0),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.2),
                          width: 1.5,
                        ),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Status Badge
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Question ${index + 1}",
                                style: TextStyle(
                                  color: isDark ? Colors.white60 : const Color(0xFF5C3C1C),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(statusIcon, color: statusColor, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    statusText,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Question Text
                          Text(
                            question.question,
                            style: GoogleFonts.poppins(
                              color: isDark ? Colors.white : const Color(0xFF2C1600),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Answers breakdown
                          if (!isSkipped) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isCorrect
                                    ? Colors.green.withValues(alpha: isDark ? 0.08 : 0.12)
                                    : Colors.red.withValues(alpha: isDark ? 0.08 : 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: RichText(
                                text: TextSpan(
                                  text: "Your Answer: ",
                                  style: TextStyle(
                                    color: isDark ? Colors.white70 : const Color(0xFF5C3C1C),
                                    fontSize: 14,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: attempt.selectedOption,
                                      style: TextStyle(
                                        color: statusColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],

                          if (!isCorrect || isSkipped)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: isDark ? 0.08 : 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: RichText(
                                text: TextSpan(
                                  text: "Correct Answer: ",
                                  style: TextStyle(
                                    color: isDark ? Colors.white70 : const Color(0xFF5C3C1C),
                                    fontSize: 14,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: question.answer,
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          const SizedBox(height: 8),
                          // Time taken
                          Text(
                            "Time Taken: ${attempt.timeTaken} seconds",
                            style: TextStyle(
                              color: isDark ? Colors.white30 : const Color(0xFF8C6C4C),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
