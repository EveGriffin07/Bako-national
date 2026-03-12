import 'package:flutter/material.dart';

class Bird {
  final String name;
  final String species;
  final String habitat;
  final String behavior;
  final bool isEndangered;
  final String protectionMethods;
  final String imagePath;

  Bird({
    required this.name,
    required this.species,
    required this.habitat,
    required this.behavior,
    required this.isEndangered,
    required this.protectionMethods,
    required this.imagePath,
  });
}

class BirdInfo extends StatefulWidget {
  @override
  _BirdInfoState createState() => _BirdInfoState();
}

class _BirdInfoState extends State<BirdInfo> {
  final List<Bird> birds = [
    Bird(
      name: "Oriental Pied Hornbill",
      species: "Anthracoceros albirostris",
      habitat: "Lowland and mangrove forests.",
      behavior: "Feeds on fruits and insects, nests in tree holes.",
      isEndangered: false,
      protectionMethods: "Preserve forest habitats and monitor population.",
      imagePath: "assets/images/OrientalPiedHornbill.jpeg",
    ),
    Bird(
      name: "Stork-billed Kingfisher",
      species: "Pelargopsis capensis",
      habitat: "Mangrove rivers and forest edges.",
      behavior: "Hunts fish and crabs by diving from branches.",
      isEndangered: false,
      protectionMethods: "Protect mangrove areas and riverbanks.",
      imagePath: "assets/images/StorkBilledKingfisher.jpeg",
    ),
    Bird(
      name: "White-bellied Sea Eagle",
      species: "Haliaeetus leucogaster",
      habitat: "Coastal cliffs, estuaries, and open sea near Bako.",
      behavior: "Soars above coastlines and preys on fish and small animals.",
      isEndangered: false,
      protectionMethods: "Conserve nesting sites and regulate human access.",
      imagePath: "assets/images/WhiteBelliedSeaEagle.jpeg",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Birds in Bako'),
        backgroundColor: Theme.of(context).primaryColor, // Light green from theme
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.green[100],
      body: ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: birds.length,
        itemBuilder: (context, index) {
          final bird = birds[index];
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
                  bird.imagePath,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(
                bird.name,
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
                  subtitle: Text(bird.species),
                ),
                ListTile(
                  leading: Icon(Icons.terrain, color: Colors.brown),
                  title: Text("Habitat", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(bird.habitat),
                ),
                ListTile(
                  leading: Icon(Icons.pets, color: Colors.orange),
                  title: Text("Habits", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(bird.behavior),
                ),
                ListTile(
                  leading: Icon(Icons.warning, color: bird.isEndangered ? Colors.red : Colors.green),
                  title: Text("Endangered", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(bird.isEndangered ? "Yes" : "No"),
                ),
                ListTile(
                  leading: Icon(Icons.shield, color: Colors.blue),
                  title: Text("Protection Methods", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(bird.protectionMethods),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
