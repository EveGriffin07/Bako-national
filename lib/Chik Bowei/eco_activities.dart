import 'aboutuspage.dart';
import 'GalleryPage.dart';
import 'package:flutter/material.dart';
import 'package:login/Chai Chian Zhi/animalInfo.dart';
import 'package:login/Chai Chian Zhi/quiz.dart';
import 'feedbackPage.dart';



class EcoActivitiesPage extends StatefulWidget {
  @override
  _EcoActivitiesPageState createState() => _EcoActivitiesPageState();
}

class _EcoActivitiesPageState extends State<EcoActivitiesPage> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> allButtonItems = [
    {
      'label': 'Wildlife',
      'icon': Icons.pets,
      'page': AnimalInfo(),
    },
    {
      'label': 'Quiz',
      'icon': Icons.quiz,
      'page': QuizPage(),
    },
    {
      'label': 'Feedback',
      'icon': Icons.feedback,
      'page': FeedbackPage(),
    },
    {
      'label': 'Gallery',
      'icon': Icons.photo_library,
      'page': GalleryPage(),
    },
    {
      'label': 'About Us',
      'icon': Icons.group,
      'page': AboutUsPage(),
    },

  ];

  List<Map<String, dynamic>> filteredButtonItems = [];

  @override
  void initState() {
    super.initState();
    filteredButtonItems = List.from(allButtonItems);

    _searchController.addListener(() {
      final query = _searchController.text.toLowerCase();
      setState(() {
        filteredButtonItems = allButtonItems.where((item) {
          final label = item['label']?.toLowerCase() ?? '';
          return label.contains(query);
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning!';
    if (hour < 17) return 'Good afternoon!';
    return 'Good evening!';
  }

  void navigateTo(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                getGreeting(),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8),
              Text(
                'Welcome to Bako National Park!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),


              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search activities...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
              ),
              SizedBox(height: 20),


              SizedBox(
                height: 220,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    buildImageCard('assets/images/bako_national_park.jpeg'),
                    buildImageCard('assets/images/bako2.webp'),
                    buildImageCard('assets/images/bako3.webp'),
                  ],
                ),
              ),
              SizedBox(height: 30),


              GridView.count(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: filteredButtonItems.map((item) {
                  return ElevatedButton(
                    onPressed: () => navigateTo(item['page'] as Widget),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      backgroundColor: Colors.green[600],
                      foregroundColor: Colors.white,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item['icon'] as IconData, size: 40),
                        SizedBox(height: 12),
                        Text(item['label'] as String, style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildImageCard(String path) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          path,
          width: 300,
          height: 200,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
