import 'package:flutter/material.dart';
import 'quiz.dart';

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctOptionIndex;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctOptionIndex,
  });
}

class QuizQuestionsPage extends StatefulWidget {
  final String quizSet;

  QuizQuestionsPage({required this.quizSet});

  @override
  _QuizQuestionsPageState createState() => _QuizQuestionsPageState();
}

class _QuizQuestionsPageState extends State<QuizQuestionsPage> with TickerProviderStateMixin {
  final Map<String, List<QuizQuestion>> questionSets = {
    'wildlife': [
      QuizQuestion(
        question: 'Which monkey in Bako National Park is an excellent swimmer and lives in mangrove forests?',
        options: ['Long-tailed Macaque', 'Silvered Leaf Monkey', 'Proboscis Monkey', 'Stork-billed Kingfisher'],
        correctOptionIndex: 2,
      ),
      QuizQuestion(
        question: 'Which reptile in Bako National Park is a nocturnal amphibian that lays eggs on leaves above water?',
        options: ['Saltwater Crocodile', 'Monitor Lizard', 'File-eared Tree Frog', 'White-bellied Sea Eagle'],
        correctOptionIndex: 2,
      ),
      QuizQuestion(
        question: 'Which bird in Bako National Park hunts fish and crabs by diving from branches?',
        options: ['Oriental Pied Hornbill', 'Stork-billed Kingfisher', 'White-bellied Sea Eagle', 'Silvered Leaf Monkey'],
        correctOptionIndex: 1,
      ),
    ],
    'plants': [
      QuizQuestion(
        question: 'Which plant in Bako National Park is carnivorous and has deep pitcher traps?',
        options: ['Mangrove Tree', 'Raffles’ Pitcher Plant', 'Mangrove Apple', 'Monitor Lizard'],
        correctOptionIndex: 1,
      ),
      QuizQuestion(
        question: 'Which plant in Bako National Park has stilt roots and supports biodiversity in coastal areas?',
        options: ['Raffles’ Pitcher Plant', 'Mangrove Apple', 'Mangrove Tree', 'File-eared Tree Frog'],
        correctOptionIndex: 2,
      ),
      QuizQuestion(
        question: 'Which plant in Bako National Park has white flowers that bloom at night?',
        options: ['Mangrove Tree', 'Raffles’ Pitcher Plant', 'Mangrove Apple', 'Oriental Pied Hornbill'],
        correctOptionIndex: 2,
      ),
    ],
    'ecosystems': [
      QuizQuestion(
        question: 'Which ecosystem in Bako National Park is home to the Saltwater Crocodile and Mangrove Tree?',
        options: ['Lowland Forest', 'Mangrove Forest', 'Coastal Cliffs', 'Peat Swamp'],
        correctOptionIndex: 1,
      ),
      QuizQuestion(
        question: 'Which ecosystem in Bako National Park supports the Oriental Pied Hornbill and Raffles’ Pitcher Plant?',
        options: ['Mangrove Forest', 'Coastal Cliffs', 'Lowland Forest', 'Riverine Areas'],
        correctOptionIndex: 2,
      ),
      QuizQuestion(
        question: 'Which ecosystem in Bako National Park is characterized by intertidal zones and supports the Mangrove Apple?',
        options: ['Peat Swamp', 'Fringe Mangroves', 'Lowland Forest', 'Coastal Cliffs'],
        correctOptionIndex: 1,
      ),
    ],
    'conservation': [
      QuizQuestion(
        question: 'What is a protection method for the Proboscis Monkey in Bako National Park?',
        options: [
          'Encourage deforestation',
          'Support ecotourism and prevent illegal hunting',
          'Increase coastal development',
          'Remove mangrove forests'
        ],
        correctOptionIndex: 1,
      ),
      QuizQuestion(
        question: 'What conservation method helps protect the Raffles’ Pitcher Plant in Bako National Park?',
        options: [
          'Pollution increase',
          'Conservation of peatlands and forest reserves',
          'Urban expansion',
          'Habitat destruction'
        ],
        correctOptionIndex: 1,
      ),
      QuizQuestion(
        question: 'What is a protection method for the White-bellied Sea Eagle in Bako National Park?',
        options: [
          'Regulate human access and conserve nesting sites',
          'Increase fishing activities',
          'Encourage coastal development',
          'Remove coastal vegetation'
        ],
        correctOptionIndex: 0,
      ),
    ],
  };

  int currentQuestionIndex = 0;
  int score = 0;
  bool isAnswerSelected = false;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late List<QuizQuestion> questions;
  List<bool> currentResults = [];
  late AnimationController _dialogController;
  late Animation<double> _dialogFadeAnimation;
  late Animation<double> _dialogScaleAnimation;

  @override
  void initState() {
    super.initState();
    questions = questionSets[widget.quizSet] ?? questionSets['wildlife']!;
    currentResults = List<bool>.filled(questions.length, false);
    _controller = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _dialogController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _dialogFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _dialogController, curve: Curves.easeInOut),
    );
    _dialogScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _dialogController, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _dialogController.dispose();
    super.dispose();
  }

  void _selectAnswer(int selectedIndex) {
    if (!isAnswerSelected) {
      setState(() {
        isAnswerSelected = true;
        bool isCorrect = selectedIndex == questions[currentQuestionIndex].correctOptionIndex;
        currentResults[currentQuestionIndex] = isCorrect;
        if (isCorrect) {
          score++;
        }
      });

      Future.delayed(Duration(seconds: 1), () {
        setState(() {
          if (currentQuestionIndex < questions.length - 1) {
            currentQuestionIndex++;
            isAnswerSelected = false;
            _controller.reset();
            _controller.forward();
          } else {
            QuizState().recordResult(widget.quizSet, currentResults);
            _showResultsDialog();
          }
        });
      });
    }
  }

  void _showResultsDialog() {
    _dialogController.forward();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => FadeTransition(
        opacity: _dialogFadeAnimation,
        child: ScaleTransition(
          scale: _dialogScaleAnimation,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            backgroundColor: Colors.green[50],
            title: Column(
              children: [
                Icon(
                  score == questions.length ? Icons.emoji_events : Icons.check_circle,
                  size: 60,
                  color: Colors.green[800],
                ),
                SizedBox(height: 8),
                Text(
                  score == questions.length ? 'Epic Victory!' : 'Quiz Quest Completed!',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                    fontSize: 24,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Score: $score/${questions.length}',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[900],
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  score == questions.length
                      ? 'Congratulations, Bako Legend! You’ve aced every question in this quiz set! ${QuizState().canClaimFreeTicket() ? 'Claim your free ticket now!' : 'Master all quiz sets to unlock a free ticket!'}'
                      : score >= (questions.length * 0.8)
                      ? 'Fantastic Job! Your knowledge is blooming! Try for a perfect score next time!'
                      : score >= (questions.length * 0.5)
                      ? 'Great Effort! Explore more to become a Bako expert!'
                      : 'Keep Learning! Dive into Bako’s wonders and try again!',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 16,
                    color: Colors.green[700],
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    currentQuestionIndex = 0;
                    score = 0;
                    isAnswerSelected = false;
                    currentResults = List<bool>.filled(questions.length, false);
                    _controller.reset();
                    _controller.forward();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellow[200],
                  foregroundColor: Colors.green[900],
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Try Again',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context); // Return to QuizPage
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.explore, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Explore More',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = questions[currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('EcoLife ${widget.quizSet[0].toUpperCase()}${widget.quizSet.substring(1)} Quiz'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/main_background.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.5),
              BlendMode.darken,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.green[800]!, Colors.green[600]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.yellow[100]!,
                        width: 2,
                      ),
                    ),
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          'Question ${currentQuestionIndex + 1} of ${questions.length}',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 18,
                            color: Colors.yellow[100],
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          currentQuestion.question,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Score: $score/${questions.length}',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 16,
                            color: Colors.yellow[100],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 24),
                ...currentQuestion.options.asMap().entries.map((entry) {
                  final index = entry.key;
                  final option = entry.value;
                  final isCorrect = index == currentQuestion.correctOptionIndex;
                  final isSelected = isAnswerSelected && index == currentQuestion.correctOptionIndex;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ElevatedButton(
                      onPressed: isAnswerSelected ? null : () => _selectAnswer(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSelected ? Colors.green[700] : Colors.yellow[100],
                        foregroundColor: isSelected ? Colors.white : Colors.green[900],
                        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        textStyle: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: Text(
                        option,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}