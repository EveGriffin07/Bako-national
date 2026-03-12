import 'package:flutter/material.dart';

class Monkey {
  final String name;
  final String species;
  final String habitat;
  final String habits;
  final bool isEndangered;
  final String protectionMethods;
  final String imagePath;

  Monkey({
    required this.name,
    required this.species,
    required this.habitat,
    required this.habits,
    required this.isEndangered,
    required this.protectionMethods,
    required this.imagePath,
  });
}

class MonkeyInfo extends StatefulWidget {
  @override
  _MonkeyInfoState createState() => _MonkeyInfoState();
}

class _MonkeyInfoState extends State<MonkeyInfo> {
  int _currentIndex = 0;

  final List<Monkey> monkeys = [
    Monkey(
      name: "Proboscis Monkey",
      species: "Nasalis larvatus",
      habitat: "Mangrove forests, swamps, and coastal forests of Bako National Park.",
      habits: "Lives in groups, excellent swimmers, mainly active during early morning and evening.",
      isEndangered: true,
      protectionMethods: "Protect their natural habitat, prevent illegal hunting, and support ecotourism.",
      imagePath: "assets/images/Proboscis Monkey.jpg",
    ),
    Monkey(
      name: "Long-tailed Macaque",
      species: "Macaca fascicularis",
      habitat: "Tropical forests, mangroves, and coastal areas in Bako National Park.",
      habits: "Social monkeys that live in large troops. They are opportunistic feeders, eating fruits, insects, and small animals.",
      isEndangered: false,
      protectionMethods: "Reduce human-wildlife conflict, prevent habitat destruction, and ensure sustainable ecotourism practices.",
      imagePath: "assets/images/Long-tailed Macaque.jpg",
    ),
    Monkey(
      name: "Silvered Leaf Monkey",
      species: "Trachypithecus cristatus",
      habitat: "Forest canopies and riverine areas in Bako.",
      habits: "Eats leaves and fruits, lives in groups.",
      isEndangered: true,
      protectionMethods: "Prevent deforestation and support wildlife sanctuaries.",
      imagePath: "assets/images/silveredliefmonkey_z.jpg",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Monkeys in Bako'),
        backgroundColor: Theme.of(context).primaryColor, // Light green from theme
        foregroundColor: Colors.white, // Darker green for the AppBar
      ),
      backgroundColor: Colors.green[100],
      body: ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: monkeys.length,
        itemBuilder: (context, index) {
          final monkey = monkeys[index];
          return Card(
            elevation: 6,
            margin: EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            color: Colors.yellow[100], // Light green card background for contrast
            child: ExpansionTile(
              tilePadding: EdgeInsets.all(12),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  monkey.imagePath,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(
                monkey.name,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[900], // Dark green for the title text
                ),
                maxLines: 1,
                softWrap: false,
              ),
              childrenPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                ListTile(
                  leading: Icon(Icons.category, color: Colors.teal),
                  title: Text("Species", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(monkey.species),
                ),
                ListTile(
                  leading: Icon(Icons.terrain, color: Colors.brown),
                  title: Text("Habitat", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(monkey.habitat),
                ),
                ListTile(
                  leading: Icon(Icons.pets, color: Colors.orange),
                  title: Text("Habits", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(monkey.habits),
                ),
                ListTile(
                  leading: Icon(Icons.warning, color: monkey.isEndangered ? Colors.red : Colors.green),
                  title: Text("Endangered", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(monkey.isEndangered ? "Yes" : "No"),
                ),
                ListTile(
                  leading: Icon(Icons.shield, color: Colors.blue),
                  title: Text("Protection Methods", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(monkey.protectionMethods),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
