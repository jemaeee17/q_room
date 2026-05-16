import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:q_room/data/models/question_model.dart';

class QuizService {
  final supabase = Supabase.instance.client;

  Future<void> saveQuiz({
    required String title,
    required String subject,
    required String grade,
    required String section,
    required List<QuestionModel> questions,
    DateTime? dueDate,
  }) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    String quizId;

    try {
      final quizRes = await supabase
          .from('quizzes')
          .insert({
            'title': title,
            'subject': subject,
            'grade': grade,
            'section': section,
            'teacher_id': user.id,
            'due_date': dueDate?.toIso8601String(),
          })
          .select('id')
          .single();

      quizId = quizRes['id'];
    } catch (e) {
      throw Exception("Quiz creation failed: $e");
    }

    try {
      await supabase.from('activity_logs').insert({
        'type': 'quiz',
        'title': title,
        'grade': grade,
        'section': section,
        'teacher_id': user.id,
        'reference_id': quizId,
      });
    } catch (e) {
      print("Activity log failed: $e");
    }

    for (var q in questions) {
      try {
        print("ADDING QUESTION: ${q.question}");

        final questionRes = await supabase
            .from('questions')
            .insert({'quiz_id': quizId, 'question_text': q.question})
            .select('id')
            .single();

        final questionId = questionRes['id'];

        print("QUESTION SUCCESS: $questionId");

        String? correctChoiceId;

        for (int i = 0; i < q.choices.length; i++) {
          final label = ['A', 'B', 'C', 'D'][i];

          final choiceRes = await supabase
              .from('choices')
              .insert({
                'question_id': questionId,
                'label': label,
                'text': q.choices[i],
              })
              .select('id')
              .single();

          if (label == q.correctLabel) {
            correctChoiceId = choiceRes['id'];
          }
        }

        if (correctChoiceId != null) {
          await supabase
              .from('questions')
              .update({'correct_choice_id': correctChoiceId})
              .eq('id', questionId);
        }
      } catch (e) {
        print("FAILED QUESTION: ${q.question}");
        print("ERROR: $e");
      }
    }
  }

  Future<List<QuestionModel>> getQuizQuestions(String quizId) async {
    final questionsRes = await supabase
        .from('questions')
        .select()
        .eq('quiz_id', quizId);

    List<QuestionModel> result = [];

    for (var q in questionsRes) {
      final questionId = q['id'];

      final choicesRes = await supabase
          .from('choices')
          .select()
          .eq('question_id', questionId);

      List<String> choices = [];
      String correctLabel = "A";

      for (var c in choicesRes) {
        choices.add(c['text']);

        if (c['id'] == q['correct_choice_id']) {
          correctLabel = c['label'];
        }
      }

      result.add(
        QuestionModel(
          id: q['id'],
          question: q['question_text'],
          choices: choices,
          correctLabel: correctLabel,
        ),
      );
    }

    return result;
  }

  Future<List<Map<String, dynamic>>> getTeacherQuizzesRaw() async {
    final user = supabase.auth.currentUser;

    if (user == null) throw Exception("Not logged in");

    final response = await supabase
        .from('quizzes')
        .select()
        .eq('teacher_id', user.id)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> getStudentQuizzes() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    final profile = await supabase
        .from('profiles')
        .select('grade_level, section')
        .eq('id', user.id)
        .single();

    final grade = profile['grade_level'];
    final section = profile['section'];

    final teacherLinks = await supabase
        .from('teacher_students')
        .select('teacher_id')
        .eq('student_id', user.id);

    final teacherIds = List<String>.from(
      teacherLinks.map((e) => e['teacher_id']),
    );

    if (teacherIds.isEmpty) return [];

    final quizzes = await supabase
        .from('quizzes')
        .select()
        .eq('grade', grade)
        .eq('section', section)
        .inFilter('teacher_id', teacherIds)
        .order('created_at', ascending: false);

    List<Map<String, dynamic>> result = [];

    for (var quiz in quizzes) {
      final submission = await supabase
          .from('quiz_submissions')
          .select('id')
          .eq('quiz_id', quiz['id'])
          .eq('student_id', user.id)
          .maybeSingle();

      result.add({...quiz, 'submitted': submission != null});
    }

    return result;
  }

  Future<String> submitQuiz({
    required String quizId,
    required List<QuestionModel> questions,
    required Map<int, String> answers,
  }) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    int score = 0;

    final submissionRes = await supabase
        .from('quiz_submissions')
        .insert({'quiz_id': quizId, 'student_id': user.id})
        .select('id')
        .single();

    final submissionId = submissionRes['id'];

    for (int i = 0; i < questions.length; i++) {
      final question = questions[i];
      final selectedLabel = answers[i];

      final choicesRes = await supabase
          .from('choices')
          .select()
          .eq('question_id', question.id);

      String? selectedChoiceId;
      print("------");
      print("Question: ${question.question}");
      print("Selected label: $selectedLabel");

      for (var c in choicesRes) {
        print("DB choice → label: ${c['label']} | id: ${c['id']}");
        final label = c['label'].toString().trim().toUpperCase();

        if (label == selectedLabel?.trim().toUpperCase()) {
          selectedChoiceId = c['id'];
        }
      }

      final questionRes = await supabase
          .from('questions')
          .select('correct_choice_id')
          .eq('id', question.id)
          .single();

      final correctChoiceId = questionRes['correct_choice_id'];

      final isCorrect = selectedChoiceId == correctChoiceId;

      if (isCorrect) score++;

      print("Selected: $selectedLabel → $selectedChoiceId");
      print("Correct: $correctChoiceId");
      print("Is Correct: $isCorrect");

      await supabase.from('student_answers').insert({
        'submission_id': submissionId,
        'question_id': question.id,
        'choice_id': selectedChoiceId,
        'is_correct': isCorrect,
      });
    }

    await supabase
        .from('quiz_submissions')
        .update({'score': score, 'total': questions.length})
        .eq('id', submissionId);

    return submissionId;
  }

  Future<Map<String, dynamic>?> getSubmission(String quizId) async {
    final user = supabase.auth.currentUser;

    if (user == null) throw Exception("Not logged in");

    final res = await supabase
        .from('quiz_submissions')
        .select()
        .eq('quiz_id', quizId)
        .eq('student_id', user.id)
        .maybeSingle();

    return res;
  }

  Future<List<Map<String, dynamic>>> getQuizSubmissions(String quizId) async {
    final res = await supabase
        .from('quiz_submissions')
        .select('''
        id,
        score,
        submitted_at,
        profiles (name)
      ''')
        .eq('quiz_id', quizId)
        .order('submitted_at', ascending: false);

    return List<Map<String, dynamic>>.from(res);
  }

  Future<List<Map<String, dynamic>>> getQuizStudents(String quizId) async {
    final quiz = await supabase
        .from('quizzes')
        .select('grade, section')
        .eq('id', quizId)
        .single();

    final grade = quiz['grade'];
    final section = quiz['section'];

    final res = await supabase
        .from('profiles')
        .select('''
        id,
        name,
        avatar_url,
        quiz_submissions (
          score,
          submitted_at,
          quiz_id
        )
      ''')
        .eq('role', 'student')
        .eq('grade_level', grade)
        .eq('section', section);

    final data = List<Map<String, dynamic>>.from(res);

    return data.map((student) {
      final submissions = student['quiz_submissions'] as List;

      final submission = submissions.isNotEmpty
          ? submissions.firstWhere(
              (s) => s['quiz_id'] == quizId,
              orElse: () => null,
            )
          : null;

      return {
        'name': student['name'],
        'avatar_url': student['avatar_url'],
        'score': submission?['score'],
        'submitted_at': submission?['submitted_at'],
      };
    }).toList();
  }

  Future<void> updateQuiz({
    required String quizId,
    required String title,
    required String subject,
    required String grade,
    required String section,
    required List<QuestionModel> questions,
    DateTime? dueDate,
  }) async {
    await supabase
        .from('quizzes')
        .update({
          'title': title,
          'subject': subject,
          'grade': grade,
          'section': section,
          'due_date': dueDate?.toIso8601String(),
        })
        .eq('id', quizId);

    final existingQuestions = await supabase
        .from('questions')
        .select('id')
        .eq('quiz_id', quizId);

    for (var q in existingQuestions) {
      await supabase.from('choices').delete().eq('question_id', q['id']);
    }

    await supabase.from('questions').delete().eq('quiz_id', quizId);

    for (var q in questions) {
      final questionRes = await supabase
          .from('questions')
          .insert({'quiz_id': quizId, 'question_text': q.question})
          .select('id')
          .single();

      final questionId = questionRes['id'];

      String? correctChoiceId;

      for (int i = 0; i < q.choices.length; i++) {
        final label = ['A', 'B', 'C', 'D'][i];

        final choiceRes = await supabase
            .from('choices')
            .insert({
              'question_id': questionId,
              'label': label,
              'text': q.choices[i],
            })
            .select('id')
            .single();

        if (label == q.correctLabel) {
          correctChoiceId = choiceRes['id'];
        }
      }

      if (correctChoiceId != null) {
        await supabase
            .from('questions')
            .update({'correct_choice_id': correctChoiceId})
            .eq('id', questionId);
      }
    }
  }
}
