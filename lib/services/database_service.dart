import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Save message to real-time database (Firestore)
  Future<void> sendMessage({
    required String receiverId,
    required String message,
    required String senderName,
  }) async {
    final String currentUserId = _auth.currentUser!.uid;
    
    await _firestore.collection('messages').add({
      'senderId': currentUserId,
      'receiverId': receiverId,
      'message': message,
      'senderName': senderName,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });
  }

  // Stream messages between two users (Real-time)
  Stream<QuerySnapshot<Map<String, dynamic>>> getMessagesBetweenUsers(String otherUserId) {
    final String currentUserId = _auth.currentUser!.uid;
    
    return _firestore
        .collection('messages')
        .where('senderId', whereIn: [currentUserId, otherUserId])
        .where('receiverId', whereIn: [currentUserId, otherUserId])
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  // Get all users except current user (for sending notifications)
  Stream<QuerySnapshot<Map<String, dynamic>>> getAllUsers() {
    final String currentUserId = _auth.currentUser!.uid;
    
    return _firestore
        .collection('users')
        .where('uid', isNotEqualTo: currentUserId)
        .snapshots();
  }

  // Get specific user by ID
  Future<DocumentSnapshot<Map<String, dynamic>>> getUserById(String userId) {
    return _firestore.collection('users').doc(userId).get();
  }

  // Block user (so they don't receive notifications from you)
  Future<void> blockUser(String userIdToBlock) async {
    final String currentUserId = _auth.currentUser!.uid;
    
    await _firestore.collection('users').doc(currentUserId).update({
      'blockedUsers': FieldValue.arrayUnion([userIdToBlock]),
    });
  }

  // Unblock user
  Future<void> unblockUser(String userIdToUnblock) async {
    final String currentUserId = _auth.currentUser!.uid;
    
    await _firestore.collection('users').doc(currentUserId).update({
      'blockedUsers': FieldValue.arrayRemove([userIdToUnblock]),
    });
  }

  // Get real-time online status
  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserOnlineStatus(String userId) {
    return _firestore.collection('users').doc(userId).snapshots();
  }

  // Update online status
  Future<void> updateOnlineStatus(bool isOnline) async {
    final String currentUserId = _auth.currentUser!.uid;
    
    await _firestore.collection('users').doc(currentUserId).update({
      'isOnline': isOnline,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  // Listen for new notifications (Real-time)
  Stream<QuerySnapshot<Map<String, dynamic>>> listenToNotifications(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots();
  }
}