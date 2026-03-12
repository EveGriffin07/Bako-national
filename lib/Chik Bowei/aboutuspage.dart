import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutUsPage extends StatelessWidget {

  Future<void> _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("About Us"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            Text(
              'About Eco Explorer',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'Eco Explorer is an educational app designed to raise awareness about wildlife conservation and promote eco-friendly activities. '
                  'Explore protected parks, learn about native animals, test your knowledge through quizzes, and give feedback to help us improve!',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 24),
            Text(
              'Our Mission',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'To inspire a new generation of nature lovers and environmental advocates through engaging digital experiences.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 24),
            Text(
              'Contact Us',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            // Contact Links with clickable buttons
            GestureDetector(
              onTap: () => _launchURL('https://bakonationalpark.com/'),
              child: Text(
                'Email: support@ecoexplorer.app',
                style: TextStyle(color: Colors.blue, fontSize: 16),
              ),
            ),
            SizedBox(height: 8),
            GestureDetector(
              onTap: () => _launchURL('https://bakonationalpark.com/'),
              child: Text(
                'Instagram: @ecoexplorer',
                style: TextStyle(color: Colors.blue, fontSize: 16),
              ),
            ),
            SizedBox(height: 8),
            GestureDetector(
              onTap: () => _launchURL('https://bakonationalpark.com/'),
              child: Text(
                'Website: www.ecoexplorer.app',
                style: TextStyle(color: Colors.blue, fontSize: 16),
              ),
            ),
            SizedBox(height: 24),
            // Interactive button for users to navigate
            ElevatedButton(
              onPressed: () => _launchURL('https://bakonationalpark.com/'),
              child: Text('Visit our Website'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                textStyle: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
