import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'notification_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  // Sign in with Google
  Future<UserModel?> signInWithGoogle() async {
    try {
      // Sign out first to ensure account selection
      await _googleSignIn.signOut();
      
      // Trigger Google Sign In
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      // Get authentication details
      final GoogleSignInAuthentication googleAuth = 
          await googleUser.authentication;

      // Create credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      final UserCredential userCredential = 
          await _auth.signInWithCredential(credential);
      
      final User? user = userCredential.user;
      if (user != null) {
        // Get FCM token
        String? fcmToken = await _notificationService.getToken();
        
        // Create or update user in Firestore
        UserModel userModel = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          name: user.displayName ?? '',
          photoUrl: user.photoURL ?? '',
          fcmToken: fcmToken ?? '',
          lastLogin: DateTime.now(),
          blockedUsers: [],
        );
        
        await _firestore.collection('users').doc(user.uid).set(
          userModel.toJson(),
          SetOptions(merge: true),
        );
        
        // Save device token separately for targeted notifications
        if (fcmToken != null) {
          await _firestore.collection('devices').doc(fcmToken).set({
            'uid': user.uid,
            'email': user.email,
            'name': user.displayName,
            'token': fcmToken,
            'lastActive': DateTime.now().toIso8601String(),
          });
        }
        
        return userModel;
      }
      return null;
    } catch (e) {
      print('Error signing in with Google: $e');
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    // Remove FCM token from devices collection
    String? token = await _notificationService.getToken();
    if (token != null) {
      await _firestore.collection('devices').doc(token).delete();
    }
    
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // Get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // Stream user data
  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }
}