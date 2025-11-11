class InterviewQuestion {
  final String question;
  String? answer;
  String? evaluation;

  InterviewQuestion({
    required this.question,
    this.answer,
    this.evaluation,
  });

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'answer': answer,
      'evaluation': evaluation,
    };
  }

  factory InterviewQuestion.fromJson(Map<String, dynamic> json) {
    return InterviewQuestion(
      question: json['question'] as String,
      answer: json['answer'] as String?,
      evaluation: json['evaluation'] as String?,
    );
  }
}

class InterviewSession {
  final String jobTitle;
  final List<InterviewQuestion> questions;
  final DateTime startedAt;

  InterviewSession({
    required this.jobTitle,
    required this.questions,
    required this.startedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'job_title': jobTitle,
      'questions': questions.map((q) => q.toJson()).toList(),
      'started_at': startedAt.toIso8601String(),
    };
  }
}
