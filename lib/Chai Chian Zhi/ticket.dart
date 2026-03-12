import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:login/Chai%20Chian%20Zhi/ticket_service.dart';
import 'package:provider/provider.dart';

class Ticket {
  final String? id; // For Firestore document ID
  final String type;
  final double price;
  final DateTime? availableDate;
  final List<String>? includes;
  final bool isUsed;
  final DateTime claimedDate;

  Ticket({
    this.id,
    required this.type,
    required this.price,
    this.availableDate,
    this.includes,
    this.isUsed = false,
    required this.claimedDate,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'price': price,
      'availableDate': availableDate?.toIso8601String(),
      'includes': includes,
      'isUsed': isUsed,
      'claimedDate': claimedDate.toIso8601String(),
    };
  }

  // Create from Firestore document
  factory Ticket.fromMap(String id, Map<String, dynamic> map) {
    return Ticket(
      id: id,
      type: map['type'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      availableDate: map['availableDate'] != null
          ? DateTime.parse(map['availableDate'])
          : null,
      includes: List<String>.from(map['includes'] ?? []),
      isUsed: map['isUsed'] ?? false,
      claimedDate: DateTime.parse(map['claimedDate']),
    );
  }
}

class TicketsPage extends StatefulWidget {
  @override
  _TicketsPageState createState() => _TicketsPageState();
}

class _TicketsPageState extends State<TicketsPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _scaleAnimations;

  final List<Ticket> standardTickets = [
    Ticket(
      type: 'Malaysian',
      price: 50.0,
      claimedDate: DateTime.now(),
    ),
    Ticket(
      type: 'Foreigner',
      price: 60.0,
      claimedDate: DateTime.now(),
    ),
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );

    // Initialize animations with estimated count
    _initAnimations(standardTickets.length + 2); // +2 for potential free tickets
  }

  void _initAnimations(int count) {
    _fadeAnimations = List.generate(
      count,
          (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(0.1 * index, 0.6 + 0.1 * index, curve: Curves.easeInOut),
        ),
      ),
    );

    _slideAnimations = List.generate(
      count,
          (index) => Tween<Offset>(
        begin: Offset(0.3, 0.0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(0.1 * index, 0.6 + 0.1 * index, curve: Curves.easeOutCubic),
        ),
      ),
    );

    _scaleAnimations = List.generate(
      count,
          (index) => Tween<double>(begin: 0.95, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(0.1 * index, 0.6 + 0.1 * index, curve: Curves.easeOutBack),
        ),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ticketService = Provider.of<TicketService>(context);

    return Scaffold(
      backgroundColor: Colors.green[100],
      body: StreamBuilder<List<Ticket>>(
        stream: ticketService.getTickets(),
        builder: (context, snapshot) {
          final userTickets = snapshot.data ?? [];
          final freeTickets = userTickets.where((t) => t.type == 'Free Ticket').toList();

          return ListView(
            padding: EdgeInsets.symmetric(vertical: 32, horizontal: 20),
            children: [
              // Ticket Price Section
              _buildSectionTitle('Ticket Price'),
              SizedBox(height: 16),
              _buildStandardTickets(),
              SizedBox(height: 32),

              // My Tickets Section (Free Tickets)
              if (freeTickets.isNotEmpty) ...[
                _buildSectionTitle('My Tickets'),
                SizedBox(height: 16),
                _buildUserTickets(freeTickets),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.green[900],
        fontFamily: 'Roboto',
      ),
    );
  }

  Widget _buildStandardTickets() {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: standardTickets.length,
      itemBuilder: (context, index) {
        return _buildTicketCard(standardTickets[index], index);
      },
    );
  }

  Widget _buildUserTickets(List<Ticket> tickets) {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: tickets.length,
      itemBuilder: (context, index) {
        // Offset animation index by standard tickets count
        return _buildTicketCard(tickets[index], standardTickets.length + index);
      },
    );
  }

  Widget _buildTicketCard(Ticket ticket, int animationIndex) {
    return FadeTransition(
      opacity: _fadeAnimations[animationIndex],
      child: SlideTransition(
        position: _slideAnimations[animationIndex],
        child: ScaleTransition(
          scale: _scaleAnimations[animationIndex],
          child: Card(
            elevation: 8,
            shadowColor: Colors.black.withOpacity(0.25),
            margin: EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            color: Colors.grey[50],
            child: ExpansionTile(
              leading: AnimatedScale(
                scale: _scaleAnimations[animationIndex].value,
                duration: Duration(milliseconds: 300),
                child: Icon(
                  ticket.type == 'Free Ticket' ? Icons.card_giftcard : Icons.person_rounded,
                  color: ticket.type == 'Free Ticket' ? Colors.blue[600] : Colors.teal[600],
                  size: 40,
                ),
              ),
              title: Text(
                ticket.type,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.green[900],
                  fontFamily: 'Roboto',
                ),
              ),
              children: [
                Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (ticket.type == 'Free Ticket') ...[
                        Text(
                          'Available Until: ${DateFormat('dd MMM yyyy').format(ticket.availableDate!)}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: Colors.green[800],
                            fontFamily: 'Roboto',
                          ),
                        ),
                        SizedBox(height: 16),
                        ...ticket.includes!.map((item) => Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            '• $item',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w500,
                              color: Colors.green[800],
                              fontFamily: 'Roboto',
                            ),
                          ),
                        )),
                      ] else ...[
                        Text(
                          ticket.type == 'Malaysian'
                              ? 'Entry: RM10.00'
                              : 'Entry: RM20.00',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: Colors.green[800],
                            fontFamily: 'Roboto',
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Round-trip ship ticket: RM40.00',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: Colors.green[800],
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ],
                      SizedBox(height: 16),
                      Text(
                        ticket.type == 'Free Ticket'
                            ? 'Total: FREE'
                            : 'Total: RM ${ticket.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.green[800],
                          fontFamily: 'Roboto',
                        ),
                      ),
                      if (ticket.type == 'Free Ticket') ...[
                        SizedBox(height: 16),
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/images/qrcode.png',
                              width: 150,
                              height: 150,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              iconColor: Colors.green[600],
              collapsedIconColor: Colors.green[600],
              tilePadding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              childrenPadding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              clipBehavior: Clip.antiAlias,
              controlAffinity: ListTileControlAffinity.trailing,
              onExpansionChanged: (expanded) {
                if (expanded) {
                  _controller.forward();
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

class TicketSelectionPage extends StatefulWidget {
  @override
  _TicketSelectionPageState createState() => _TicketSelectionPageState();
}

class _TicketSelectionPageState extends State<TicketSelectionPage> {
  bool _isClaiming = false;

  Future<void> _claimTicket() async {
    final ticketService = Provider.of<TicketService>(context, listen: false);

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
                'You\'ve mastered all EcoLife Quizzes and earned a free ticket to Bako National Park!',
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