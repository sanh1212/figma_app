import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentQuestion = 0;
  int? _selectedAnswer;
  bool _answered = false;
  int _score = 0;
  bool _quizFinished = false;

  @override
  Widget build(BuildContext context) {
    final questions = context.watch<AppState>().quizQuestions;

    if (_quizFinished) {
      return _ResultScreen(score: _score, total: questions.length, onRetry: _restart);
    }

    if (questions.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: AppColors.neonYellow)),
      );
    }

    final question = questions[_currentQuestion];

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'CHỌN CÂU TRẢ LỜI ĐÚNG',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.neonYellow,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40), // Balance the back button
                ],
              ),
            ),

            // Choices Grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.85,
                ),
                itemCount: question.options.length,
                itemBuilder: (context, i) {
                  final isSelected = i == _selectedAnswer;
                  final isCorrect = i == question.correctIndex;
                  
                  return GestureDetector(
                    onTap: _answered ? null : () => setState(() => _selectedAnswer = i),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9D9D9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppColors.neonYellow : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: AppImage(
                                  imagePath: question.optionImages[i],
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              question.options[i],
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Progress Indicators
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                '${_currentQuestion + 1}/${questions.length}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ),

            // Next Button
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
              child: ElevatedButton(
                onPressed: _selectedAnswer == null ? null : (_answered ? _nextQuestion : _checkAnswer),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFBEDE61),
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: Text(
                  _answered 
                    ? (_currentQuestion + 1 < questions.length ? 'TIẾP THEO' : 'KIỂM TRA KẾT QUẢ')
                    : 'XÁC NHẬN',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _checkAnswer() {
    setState(() {
      _answered = true;
      if (_selectedAnswer == context.read<AppState>().quizQuestions[_currentQuestion].correctIndex) {
        _score += 10;
      }
    });
  }

  void _nextQuestion() {
    final questions = context.read<AppState>().quizQuestions;
    if (_currentQuestion + 1 < questions.length) {
      setState(() {
        _currentQuestion++;
        _selectedAnswer = null;
        _answered = false;
      });
    } else {
      setState(() => _quizFinished = true);
    }
  }

  void _restart() {
    setState(() {
      _currentQuestion = 0;
      _selectedAnswer = null;
      _answered = false;
      _score = 0;
      _quizFinished = false;
    });
  }
}

class _ResultScreen extends StatelessWidget {
  final int score;
  final int total;
  final VoidCallback onRetry;

  const _ResultScreen({required this.score, required this.total, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepForest,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events_outlined, color: AppColors.neonYellow, size: 100),
            const SizedBox(height: 24),
            const Text(
              'HOÀN THÀNH!',
              style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 16),
            Text(
              'Bạn đã đạt được $score/${total * 10} điểm',
              style: const TextStyle(color: Colors.white70, fontSize: 18),
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: () => context.go('/community/leaderboard'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neonYellow,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('XEM BẢNG XẾP HẠNG', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: onRetry,
              child: const Text('LÀM LẠI', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
