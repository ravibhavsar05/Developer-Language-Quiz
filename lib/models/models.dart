import 'package:flutter/material.dart';

class Question {
  final String question;
  final List<String> options;
  final String answer;

  Question({
    required this.question,
    required this.options,
    required this.answer,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final parsedOptions = List<String>.from(json['options'] as List);
    parsedOptions.shuffle();
    return Question(
      question: json['question'] as String,
      options: parsedOptions,
      answer: json['answer'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'answer': answer,
    };
  }
}

class QuizCategory {
  final String id;
  final String title;
  final String jsonPath;
  final List<Color> gradientColors;
  final IconData icon;
  final String description;

  QuizCategory({
    required this.id,
    required this.title,
    required this.jsonPath,
    required this.gradientColors,
    required this.icon,
    required this.description,
  });
}

class QuestionAttempt {
  final Question question;
  final String? selectedOption;
  final bool isCorrect;
  final int timeTaken; // in seconds

  QuestionAttempt({
    required this.question,
    this.selectedOption,
    required this.isCorrect,
    required this.timeTaken,
  });
}
