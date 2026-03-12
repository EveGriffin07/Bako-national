import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart'; // To handle byte data
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GalleryPage extends StatefulWidget {
  @override
  _GalleryPageState createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final _picker = ImagePicker();
  final List<String> _imageBase64Strings = [];

  @override
  void initState() {
    super.initState();
    _loadImageUrls();
  }

  // Load images from Firestore
  Future<void> _loadImageUrls() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('gallery').get();
      setState(() {
        _imageBase64Strings.clear();
        for (var doc in snapshot.docs) {
          if (doc.data().containsKey('imageBase64')) {
            _imageBase64Strings.add(doc['imageBase64']);
          } else {
            print('Document does not contain "imageBase64" field.');
          }
        }
      });
    } catch (e) {
      print("Error loading images: $e");
    }
  }

  // Pick an image from gallery and convert it to Base64
  Future<String> pickImageAndConvertToBase64() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final byteData = await pickedFile.readAsBytes();
      final base64String = base64Encode(byteData);
      return base64String;
    }
    return '';
  }

  // Upload Base64 image to Firestore
  Future<void> uploadImageBase64(String base64String, String userId) async {
    try {
      await FirebaseFirestore.instance.collection('gallery').add({
        'imageBase64': base64String,
        'userId': userId,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print("Image uploaded successfully!");
    } catch (e) {
      print("Error uploading image: $e");
    }
  }

  // Convert Base64 back to image and display
  Future<Widget> displayImageFromBase64(String base64String) async {
    try {
      final bytes = base64Decode(base64String);
      return Image.memory(Uint8List.fromList(bytes));
    } catch (e) {
      return Text('Error displaying image');
    }
  }

  // Handle image upload
  Future<void> _uploadImage() async {
    final base64String = await pickImageAndConvertToBase64();
    if (base64String.isNotEmpty) {
      String userId = "user-id";  // Replace this with the actual user ID
      await uploadImageBase64(base64String, userId);
      _loadImageUrls();  // Reload gallery
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Gallery')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                // Container for the Upload Image Button
                Container(
                  padding: EdgeInsets.all(8),
                  child: ElevatedButton(
                    onPressed: _uploadImage,
                    child: Text('Upload Image'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.green[900], backgroundColor: Colors.yellow[100],
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
              ],
            ),
            SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _imageBase64Strings.length,
                itemBuilder: (context, index) {
                  return Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: FutureBuilder<Widget>(
                      future: displayImageFromBase64(_imageBase64Strings[index]),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          return snapshot.data ?? Container();
                        } else {
                          return Center(child: CircularProgressIndicator());
                        }
                      },
                    ),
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
