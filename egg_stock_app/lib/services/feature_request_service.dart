import 'package:cloud_firestore/cloud_firestore.dart';

/// Service for handling feature requests
///
/// Stores user feature requests in Firestore so you can review them
/// in the Firebase Console or retrieve them programmatically.
class FeatureRequestService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collectionName = 'feature_requests';

  /// Submit a feature request
  ///
  /// Saves the request to Firestore with timestamp and device info
  /// Returns true if successful, false otherwise
  static Future<bool> submitRequest(String requestText) async {
    try {
      // Create request document
      final request = {
        'request': requestText,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'pending', // pending, reviewed, completed, rejected
        'createdAt': DateTime.now().toIso8601String(),
      };

      // Add to Firestore
      await _firestore.collection(_collectionName).add(request);

      return true;
    } catch (e) {
      print('Error submitting feature request: $e');
      return false;
    }
  }

  /// Get all feature requests (for admin use)
  ///
  /// Returns a list of all feature requests ordered by timestamp
  static Future<List<Map<String, dynamic>>> getAllRequests() async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();
    } catch (e) {
      print('Error fetching feature requests: $e');
      return [];
    }
  }

  /// Update request status (for admin use)
  ///
  /// Status options: pending, reviewed, completed, rejected
  static Future<bool> updateRequestStatus(
    String requestId,
    String status,
  ) async {
    try {
      await _firestore.collection(_collectionName).doc(requestId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error updating request status: $e');
      return false;
    }
  }

  /// Delete a feature request (for admin use)
  static Future<bool> deleteRequest(String requestId) async {
    try {
      await _firestore.collection(_collectionName).doc(requestId).delete();
      return true;
    } catch (e) {
      print('Error deleting request: $e');
      return false;
    }
  }

  /// Stream of feature requests (for real-time updates)
  ///
  /// Useful for admin dashboard to see requests in real-time
  static Stream<List<Map<String, dynamic>>> streamRequests() {
    return _firestore
        .collection(_collectionName)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();
    });
  }
}
