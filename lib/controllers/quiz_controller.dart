import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class QuizController extends GetxController {
  // Available developer categories definition
  final List<QuizCategory> categories = [
    QuizCategory(
      id: 'python',
      title: 'Python',
      jsonPath: 'assets/data/python.json',
      gradientColors: [const Color(0xFF1F4287), const Color(0xFF278EA5)],
      icon: Icons.terminal,
      description: 'Test your Python variables, OOP, and loops knowledge',
    ),
    QuizCategory(
      id: 'javascript',
      title: 'JavaScript',
      jsonPath: 'assets/data/javascript.json',
      gradientColors: [const Color(0xFFF7B131), const Color(0xFFF58F29)],
      icon: Icons.code,
      description: 'Assess promises, scopes, DOM, and async programming',
    ),
    QuizCategory(
      id: 'java',
      title: 'Java',
      jsonPath: 'assets/data/java.json',
      gradientColors: [const Color(0xFFE85A4F), const Color(0xFFD84315)],
      icon: Icons.coffee,
      description: 'Check inheritance, classes, and collections in Java',
    ),
    QuizCategory(
      id: 'cpp',
      title: 'C++',
      jsonPath: 'assets/data/cpp.json',
      gradientColors: [const Color(0xFF00599C), const Color(0xFF0D47A1)],
      icon: Icons.settings,
      description: 'Challenge your C++ pointers, templates, and memory concepts',
    ),
    QuizCategory(
      id: 'html',
      title: 'HTML',
      jsonPath: 'assets/data/html.json',
      gradientColors: [const Color(0xFFE44D26), const Color(0xFFF16529)],
      icon: Icons.web,
      description: 'Evaluate semantic HTML5 tags and web structural forms',
    ),
    QuizCategory(
      id: 'css',
      title: 'CSS',
      jsonPath: 'assets/data/css.json',
      gradientColors: [const Color(0xFF264DE4), const Color(0xFF2965F1)],
      icon: Icons.palette,
      description: 'Check layout architectures, Flexbox, Grid, and transitions',
    ),
    QuizCategory(
      id: 'sql',
      title: 'SQL',
      jsonPath: 'assets/data/sql.json',
      gradientColors: [const Color(0xFF2E7D32), const Color(0xFF1B5E20)],
      icon: Icons.storage,
      description: 'Verify JOIN queries, filters, aggregate functions, and tables',
    ),
    QuizCategory(
      id: 'dart',
      title: 'Dart',
      jsonPath: 'assets/data/dart.json',
      gradientColors: [const Color(0xFF00B4AB), const Color(0xFF005C97)],
      icon: Icons.bolt,
      description: 'Assess mixins, isolates, sound null safety, and streams',
    ),
  ];

  late QuizCategory selectedCategory;
  final RxList<Question> questions = <Question>[].obs;
  final RxInt currentQuestionIndex = 0.obs;
  final RxList<QuestionAttempt> attempts = <QuestionAttempt>[].obs;

  // Active quiz states
  bool isQuizActive = false;
  final RxBool isLoading = false.obs;
  final RxnString selectedOption = RxnString();
  final RxBool isAnswered = false.obs;

  // Timer configuration
  Timer? _timer;
  final int maxTimeSeconds = 20;
  final RxInt remainingSeconds = 20.obs;
  final RxDouble timerProgress = 1.0.obs; // 1.0 to 0.0

  final Rx<ThemeMode> themeMode = ThemeMode.dark.obs;


  Future<void> toggleThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (themeMode.value == ThemeMode.dark) {
        themeMode.value = ThemeMode.light;
        Get.changeThemeMode(ThemeMode.light);
        await prefs.setBool('theme_light', true);
      } else {
        themeMode.value = ThemeMode.dark;
        Get.changeThemeMode(ThemeMode.dark);
        await prefs.setBool('theme_light', false);
      }
    } catch (e) {
      // ignore
    }
  }

  void stopTimer() {
    isQuizActive = false;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void onClose() {
    stopTimer();
    super.onClose();
  }

  // Load questions from JSON
  Future<void> loadCategory(QuizCategory category) async {
    selectedCategory = category;
    isLoading.value = true;
    currentQuestionIndex.value = 0;
    attempts.clear();
    selectedOption.value = null;
    isAnswered.value = false;

    try {
      final path = category.jsonPath;
      final jsonString = await rootBundle.loadString(path);
      final List<dynamic> jsonList = json.decode(jsonString);
      final allQuestions = jsonList.map((j) => Question.fromJson(j)).toList();
      
      // Load seen questions history from shared_preferences
      final prefs = await SharedPreferences.getInstance();
      final key = 'seen_questions_${category.id}';
      final List<String> seen = prefs.getStringList(key) ?? <String>[];
      
      var unseen = allQuestions.where((q) => !seen.contains(q.question)).toList();
      
      if (unseen.isEmpty && allQuestions.isNotEmpty) {
        // Reset history if all questions in the category have been seen
        await prefs.remove(key);
        seen.clear();
        unseen = List<Question>.from(allQuestions);
        
        Get.snackbar(
          'All Questions Completed!',
          'Resetting the quiz to start fresh.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFF8F00),
          colorText: const Color(0xFFFFFFFF),
          duration: const Duration(seconds: 2),
        );
      }
      
      // Form a quiz round of up to 10 questions
      final targetLength = allQuestions.length < 10 ? allQuestions.length : 10;
      final List<Question> selected = [];
      selected.addAll(unseen);
      
      if (selected.length > targetLength) {
        selected.shuffle();
        questions.value = selected.sublist(0, targetLength);
      } else {
        final remainingCount = targetLength - selected.length;
        if (remainingCount > 0) {
          final seenPool = allQuestions.where((q) => seen.contains(q.question)).toList();
          seenPool.shuffle();
          selected.addAll(seenPool.take(remainingCount));
        }
        selected.shuffle();
        questions.value = selected;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Error loading data: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: const Color(0xFFFFFFFF),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void startQuiz() {
    if (questions.isEmpty) return;
    isQuizActive = true;
    currentQuestionIndex.value = 0;
    attempts.clear();
    resetQuestionState();
    startTimer();
  }

  void startTimer() {
    _timer?.cancel();
    remainingSeconds.value = maxTimeSeconds;
    timerProgress.value = 1.0;

    int remainingMs = maxTimeSeconds * 1000;

    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (isAnswered.value) {
        timer.cancel();
        return;
      }
      
      remainingMs -= 100;
      if (remainingMs <= 0) {
        timer.cancel();
        remainingSeconds.value = 0;
        timerProgress.value = 0.0;
        handleTimeout();
      } else {
        remainingSeconds.value = (remainingMs / 1000).ceil();
        timerProgress.value = remainingMs / (maxTimeSeconds * 1000);
      }
    });
  }

  void resetQuestionState() {
    selectedOption.value = null;
    isAnswered.value = false;
  }

  Future<void> _markQuestionAsSeen(Question question) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'seen_questions_${selectedCategory.id}';
      final List<String> seen = prefs.getStringList(key) ?? <String>[];
      if (!seen.contains(question.question)) {
        seen.add(question.question);
        await prefs.setStringList(key, seen);
      }
    } catch (e) {
      // ignore
    }
  }

  void selectOption(String option) {
    if (isAnswered.value) return;

    isAnswered.value = true;
    selectedOption.value = option;
    _timer?.cancel();

    final currentQuestion = questions[currentQuestionIndex.value];
    final isCorrect = currentQuestion.answer == option;
    final timeSpent = maxTimeSeconds - remainingSeconds.value;

    attempts.add(QuestionAttempt(
      question: currentQuestion,
      selectedOption: option,
      isCorrect: isCorrect,
      timeTaken: timeSpent,
    ));

    _markQuestionAsSeen(currentQuestion);

    // Wait for 1.5 seconds then proceed to next question or results page
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (isQuizActive) {
        goToNextOrResults();
      }
    });
  }

  void handleTimeout() {
    isAnswered.value = true;
    selectedOption.value = null; // No option chosen

    final currentQuestion = questions[currentQuestionIndex.value];

    attempts.add(QuestionAttempt(
      question: currentQuestion,
      selectedOption: null,
      isCorrect: false,
      timeTaken: maxTimeSeconds,
    ));

    _markQuestionAsSeen(currentQuestion);

    Get.snackbar(
      'Time Out!',
      'Moving to next question...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFD84315),
      colorText: const Color(0xFFFFFFFF),
      duration: const Duration(seconds: 1),
    );

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (isQuizActive) {
        goToNextOrResults();
      }
    });
  }

  void goToNextOrResults() {
    if (currentQuestionIndex.value < questions.length - 1) {
      currentQuestionIndex.value++;
      resetQuestionState();
      startTimer();
    } else {
      // Completed, navigate to result screen
      Get.offNamed('/result');
    }
  }

  // Scoring analysis getters
  int get totalQuestions => questions.length;
  int get correctAnswers => attempts.where((a) => a.isCorrect).length;
  int get wrongAnswers => attempts.where((a) => a.selectedOption != null && !a.isCorrect).length;
  int get skippedAnswers => attempts.where((a) => a.selectedOption == null).length;

  int get scorePercentage {
    if (totalQuestions == 0) return 0;
    return ((correctAnswers / totalQuestions) * 100).round();
  }

  Future<void> restartQuiz() async {
    await loadCategory(selectedCategory);
    startQuiz();
    Get.offNamed('/quiz');
  }
}
