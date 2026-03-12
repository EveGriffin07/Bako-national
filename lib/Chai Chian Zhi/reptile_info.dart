import 'package:flutter/material.dart';

class Reptile {
  final String name;
  final String species;
  final String habitat;
  final String habits;
  final bool isEndangered;
  final String protectionMethods;
  final String imagePath;

  Reptile({
    required this.name,
    required this.species,
    required this.habitat,
    required this.habits,
    required this.isEndangered,
    required this.protectionMethods,
    required this.imagePath,
  });
}

class ReptileInfo extends StatefulWidget {
  @override
  _ReptileInfoState createState() => _ReptileInfoState();
}

class _ReptileInfoState extends State<ReptileInfo> {
  final List<Reptile> reptiles = [
    Reptile(
      name: "Saltwater Crocodile",
      species: "Crocodylus porosus",
      habitat: "Coastal rivers, mangroves, estuaries in Bako.",
      habits: "Solitary predator; excellent swimmer and ambushes prey.",
      isEndangered: false,
      protectionMethods: "Monitoring and habitat protection.",
      imagePath: "assets/images/SaltwaterCrocodile.jpeg",
    ),
    Reptile(
      name: "Monitor Lizard",
      species: "Varanus salvator",
      habitat: "Forests, mangroves, and riversides in Bako.",
      habits: "Carnivorous scavenger; climbs trees and swims well.",
      isEndangered: false,
      protectionMethods: "Preserve habitat and reduce pollution.",
      imagePath: "assets/images/MonitorLizard.jpeg",
    ),
    Reptile(
      name: "File-eared Tree Frog",
      species: "Polypedates otilophus",
      habitat: "Lowland forests near water.",
      habits: "Nocturnal amphibian that lays eggs on leaves above water.",
      isEndangered: false,
      protectionMethods: "Protect wetland and forest ecosystems.",
      imagePath: "assets/images/TreeFrog.jpeg",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reptiles in Bako'),
        backgroundColor: Theme.of(context).primaryColor, // Light green from theme
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.green[100],
      body: ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: reptiles.length,
        itemBuilder: (context, index) {
          final reptile = reptiles[index];
          return Card(
            elevation: 6,
            margin: EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            color: Colors.yellow[50],
            child: ExpansionTile(
              tilePadding: EdgeInsets.all(12),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  reptile.imagePath,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(
                reptile.name,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[900],
                ),
                maxLines: 1,
                softWrap: false,
              ),
              childrenPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                ListTile(
                  leading: Icon(Icons.category, color: Colors.teal),
                  title: Text("Species", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(reptile.species),
                ),
                ListTile(
                  leading: Icon(Icons.terrain, color: Colors.brown),
                  title: Text("Habitat", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(reptile.habitat),
                ),
                ListTile(
                  leading: Icon(Icons.pets, color: Colors.orange),
                  title: Text("Habits", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(reptile.habits),
                ),
                ListTile(
                  leading: Icon(Icons.warning, color: reptile.isEndangered ? Colors.red : Colors.green),
                  title: Text("Endangered", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(reptile.isEndangered ? "Yes" : "No"),
                ),
                ListTile(
                  leading: Icon(Icons.shield, color: Colors.blue),
                  title: Text("Protection Methods", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(reptile.protectionMethods),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
