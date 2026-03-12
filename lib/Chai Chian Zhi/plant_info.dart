import 'package:flutter/material.dart';

class Plant {
  final String name;
  final String species;
  final String habitat;
  final String features;
  final bool isEndangered;
  final String protectionMethods;
  final String imagePath;

  Plant({
    required this.name,
    required this.species,
    required this.habitat,
    required this.features,
    required this.isEndangered,
    required this.protectionMethods,
    required this.imagePath,
  });
}

class PlantInfo extends StatefulWidget {
  @override
  _PlantInfoState createState() => _PlantInfoState();
}

class _PlantInfoState extends State<PlantInfo> {
  final List<Plant> plants = [
    Plant(
      name: "Raffles’ Pitcher Plant",
      species: "Nepenthes rafflesiana",
      habitat: "Peat swamp and lowland forest.",
      features: "Carnivorous plant with deep pitcher traps.",
      isEndangered: true,
      protectionMethods: "Conservation of peatlands and forest reserves.",
      imagePath: "assets/images/NepenthesRafflesiana.jpeg",
    ),
    Plant(
      name: "Mangrove Tree",
      species: "Rhizophora apiculata",
      habitat: "Coastal mangrove areas and estuaries.",
      features: "Has stilt roots and supports biodiversity.",
      isEndangered: false,
      protectionMethods: "Mangrove replanting and pollution control.",
      imagePath: "assets/images/MangroveTree.jpeg",
    ),
    Plant(
      name: "Mangrove Apple",
      species: "Sonneratia alba",
      habitat: "Fringe mangroves in intertidal zones.",
      features: "White flowers that bloom at night; important for shoreline stability.",
      isEndangered: false,
      protectionMethods: "Protection of intertidal habitats.",
      imagePath: "assets/images/SonneratiaAlba.jpg",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Plants in Bako'),
        backgroundColor: Theme.of(context).primaryColor, // Light green from theme
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.green[100],
      body: ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: plants.length,
        itemBuilder: (context, index) {
          final plant = plants[index];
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
                  plant.imagePath,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(
                plant.name,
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
                  leading: Icon(Icons.category, color: Colors.green),
                  title: Text("Species", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(plant.species),
                ),
                ListTile(
                  leading: Icon(Icons.terrain, color: Colors.brown),
                  title: Text("Habitat", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(plant.habitat),
                ),
                ListTile(
                  leading: Icon(Icons.spa, color: Colors.orange),
                  title: Text("Features", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(plant.features),
                ),
                ListTile(
                  leading: Icon(Icons.warning, color: plant.isEndangered ? Colors.red : Colors.green),
                  title: Text("Endangered", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(plant.isEndangered ? "Yes" : "No"),
                ),
                ListTile(
                  leading: Icon(Icons.shield, color: Colors.blue),
                  title: Text("Protection Methods", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(plant.protectionMethods),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
