import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'ticket.dart';
import 'ticket_service.dart';

class TicketSelectionPage extends StatefulWidget {
  @override
  _TicketSelectionPageState createState() => _TicketSelectionPageState();
}

class _TicketSelectionPageState extends State<TicketSelectionPage> {
  bool _isClaiming = false;

  Future<void> _claimTicket() async {
    final ticketService = Provider.of<TicketService>(context, listen: false);
    final user = FirebaseAuth.instance.currentUser;

    setState(() {
      _isClaiming = true;
    });

    try {
      // Check if already claimed
      final alreadyClaimed = await ticketService.hasClaimedFreeTicket();
      if (alreadyClaimed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('You have already claimed your free ticket!'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Create free ticket
      final freeTicket = Ticket(
        type: 'Free Ticket',
        price: 0.0,
        availableDate: DateTime.now().add(Duration(days: 30)),
        includes: [
          'Entry to Bako National Park',
          'Round-trip ship ticket',
          'EcoLife Souvenir T-Shirt',
          'Reusable Water Bottle',
        ],
        claimedDate: DateTime.now(),
      );

      // Add to Firestore
      await ticketService.addTicket(freeTicket);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Free ticket claimed successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to claim ticket: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isClaiming = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Claim Your Free Ticket'),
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
            Icon(
            Icons.card_giftcard,
            size: 80,
            color: Colors.yellow[100],
          ),
          SizedBox(height: 16),
          Text(
            'Congratulations!',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'You have mastered all EcoLife Quizzes and earned a free ticket to Bako National Park!',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 18,
            color: Colors.yellow[100],
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 24),
        StreamBuilder<bool>(
          stream: Provider.of<TicketService>(context).hasClaimedFreeTicket().asStream(),
          builder: (context, snapshot) {
            final hasClaimed = snapshot.data ?? false;

            return Card(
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
                      hasClaimed ? 'Ticket Already Claimed' : 'Claim Your Free Ticket',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: hasClaimed || _isClaiming ? null : _claimTicket,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow[100],
                        foregroundColor: Colors.green[900],
                        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                      ),
                      child: _isClaiming
                          ? CircularProgressIndicator()
                          : Text(
                        hasClaimed ? 'Claimed' : 'Claim Free Ticket',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        ],
      ),
    ),
    ),
    );
  }
}