import 'package:flutter/material.dart';
import 'monkey.dart';
import 'bird_info.dart';
import 'plant_info.dart';
import 'reptile_info.dart';

class AnimalInfo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Animal Information"),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,// Use theme primary color
      ),
      backgroundColor: Colors.green[100],
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            // Monkey Card
            AnimalCard(
              imagePath: "assets/images/Proboscis Monkey.jpg",
              buttonText: 'Monkeys',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MonkeyInfo()),
                );
              },
            ),
            // Placeholder 1
            AnimalCard(
              imagePath: 'assets/images/StorkBilledKingfisher.jpeg',
              buttonText: 'Birds',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BirdInfo()),
                );
              },
            ),
            // Placeholder 2
            AnimalCard(
              imagePath: 'assets/images/SaltwaterCrocodile.jpeg',
              buttonText: 'Reptiles',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ReptileInfo()),
                );
              },
            ),
            // Placeholder 3
            AnimalCard(
              imagePath: 'assets/images/NepenthesRafflesiana.jpeg',
              buttonText: 'Plants',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PlantInfo()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class AnimalCard extends StatelessWidget {
  final String imagePath;
  final String buttonText;
  final VoidCallback onPressed;

  AnimalCard({
    required this.imagePath,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[300], // Warm yellow
                foregroundColor: Colors.green[900],
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 16), // Adjust padding for larger button
                textStyle: TextStyle(fontSize: 18), // Adjust text size
              ),
              child: Text(buttonText),
            ),
          ),
        ],
      ),
    );
  }
}
