import 'package:flutter/material.dart';
import 'quiz_questions.dart';
import 'ticket_selection.dart';

// Singleton to manage quiz state
class QuizState {
  static final QuizState _instance = QuizState._internal();
  factory QuizState() => _instance;
  QuizState._internal();

  final ValueNotifier<Map<String, List<bool>>> quizResultsNotifier =
  ValueNotifier({
    'wildlife': [],
    'plants': [],
    'ecosystems': [],
    'conservation': [],
  });
  int level = 0;

  Map<String, List<bool>> get quizResults => quizResultsNotifier.value;

  void recordResult(String quizSet, List<bool> results) {
    quizResultsNotifier.value = {
      ...quizResultsNotifier.value,
      quizSet: results,
    };
    if (results.every((result) => result)) {
      level++;
    }
  }

  double getProgress(String quizSet) {
    final results = quizResults[quizSet]!;
    if (results.isEmpty) return 0.0;
    return results.where((r) => r).length / results.length;
  }

  bool canClaimFreeTicket() {
    return quizResults.values.every(
            (results) => results.isNotEmpty && results.every((result) => result));
  }
}

class QuizPage extends StatefulWidget {
  @override
  _QuizPageState createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final List<Map<String, dynamic>> quizSets = [
    {
      'id': 'wildlife',
      'title': 'Wildlife Quiz',
      'description':
      'Test your knowledge of Bako National Park’s monkeys, reptiles, and birds.',
      'imagePath': 'assets/images/Proboscis Monkey.jpg',
    },
    {
      'id': 'plants',
      'title': 'Plants Quiz',
      'description':
      'Explore the unique flora of Bako, from carnivorous plants to mangroves.',
      'imagePath': 'assets/images/NepenthesRafflesiana.jpeg',
    },
    {
      'id': 'ecosystems',
      'title': 'Ecosystems Quiz',
      'description':
      'Learn about the diverse habitats like mangrove forests and lowland forests.',
      'imagePath': 'assets/images/MangroveTree.jpeg',
    },
    {
      'id': 'conservation',
      'title': 'Conservation Quiz',
      'description':
      'Discover efforts to protect Bako’s wildlife and ecosystems.',
      'imagePath': 'assets/images/SonneratiaAlba.jpg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final quizState = QuizState();

    return Scaffold(
      backgroundColor: Colors.green[100], // Light forest green background
      appBar: AppBar(
        title: Text('EcoLife Quiz'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(Icons.quiz, size: 80, color: Colors.green[600]), // Vibrant green icon
            SizedBox(height: 16),
            Text(
              'Test Your Knowledge!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.green[900], // Deep forest green
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Choose a quiz set to challenge yourself with questions about Bako National Park.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.green[700], // Medium green
                fontFamily: 'Roboto',
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            ValueListenableBuilder<Map<String, List<bool>>>(
              valueListenable: quizState.quizResultsNotifier,
              builder: (context, quizResults, child) {
                return Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.amber[400], // Golden yellow
                          size: 28,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Level: ${quizState.level}',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[900], // Deep forest green
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    if (!quizState.canClaimFreeTicket())
                      Text(
                        'Complete all quizzes to claim a free ticket!',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.green[700], // Medium green
                          fontFamily: 'Roboto',
                        ),
                        textAlign: TextAlign.center,
                      ),
                  ],
                );
              },
            ),
            SizedBox(height: 16),
            ValueListenableBuilder<Map<String, List<bool>>>(
              valueListenable: quizState.quizResultsNotifier,
              builder: (context, quizResults, child) {
                return quizState.canClaimFreeTicket()
                    ? ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TicketSelectionPage(),
                      ),
                    );
                  },
                  icon: Icon(Icons.card_giftcard, size: 20, color: Colors.green[900]),
                  label: Text(
                    'Claim Free Ticket!',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: Colors.green[900], // Dark green text
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber[300], // Warm yellow
                    padding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                )
                    : SizedBox.shrink();
              },
            ),
            SizedBox(height: 16),
            Expanded(
              child: ValueListenableBuilder<Map<String, List<bool>>>(
                valueListenable: quizState.quizResultsNotifier,
                builder: (context, quizResults, child) {
                  return ListView.builder(
                    itemCount: quizSets.length,
                    itemBuilder: (context, index) {
                      final quizSet = quizSets[index];
                      final progress = quizState.getProgress(quizSet['id']);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Card(
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          color: Colors.grey[50], // Creamy off-white
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => QuizQuestionsPage(
                                    quizSet: quizSet['id'],
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.asset(
                                          quizSet['imagePath'],
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                              Icon(
                                                Icons.image_not_supported,
                                                size: 100,
                                                color: Colors.grey,
                                              ),
                                        ),
                                      ),
                                      SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              quizSet['title'],
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green[900], // Deep forest green
                                                fontFamily: 'Roboto',
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              quizSet['description'],
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.green[700], // Medium green
                                                fontFamily: 'Roboto',
                                              ),
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8),
                                  LinearProgressIndicator(
                                    value: progress,
                                    backgroundColor: Colors.grey[200], // Light grey
                                    valueColor:
                                    AlwaysStoppedAnimation(Colors.green[600]), // Vibrant green
                                    minHeight: 6,
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '${(progress * 100).toStringAsFixed(0)}% Complete',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.green[800], // Slightly darker green
                                      fontFamily: 'Roboto',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}