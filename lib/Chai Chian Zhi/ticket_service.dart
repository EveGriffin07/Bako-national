import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'ticket.dart';
import 'ticket_service.dart';
// Import the Ticket model

class TicketService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference get _ticketsCollection =>
      _firestore.collection('users').doc(_auth.currentUser?.uid).collection('tickets');

  Future<void> addTicket(Ticket ticket) async {
    await _ticketsCollection.add(ticket.toMap());
  }

  Stream<List<Ticket>> getTickets() {
    return _ticketsCollection
        .orderBy('claimedDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Ticket.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList());
  }

  Future<void> markTicketAsUsed(String ticketId) async {
    await _ticketsCollection.doc(ticketId).update({'isUsed': true});
  }

  Future<bool> hasClaimedFreeTicket() async {
    final query = await _ticketsCollection
        .where('type', isEqualTo: 'Free Ticket')
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }
}