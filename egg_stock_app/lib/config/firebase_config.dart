import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';

/// Firebase configuration and initialization
///
/// This class handles Firebase initialization and provides
/// access to Firebase services with proper configuration.
class FirebaseConfig {
  // Prevent instantiation
  FirebaseConfig._();

  static FirebaseFirestore? _firestore;

  /// Initialize Firebase with default options
  ///
  /// Should be called once at app startup before runApp()
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Configure Firestore settings
      _configureFirestore();
    } catch (e) {
      // Re-throw to be handled by caller
      rethrow;
    }
  }

  /// Configure Firestore with performance settings
  static void _configureFirestore() {
    _firestore = FirebaseFirestore.instance;

    // Enable offline persistence (enabled by default on mobile)
    // This allows the app to work with cached data when offline
    _firestore!.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  /// Get Firestore instance
  ///
  /// Returns the configured Firestore instance.
  /// Throws if Firebase has not been initialized.
  static FirebaseFirestore get firestore {
    if (_firestore == null) {
      throw Exception(
        'Firestore not initialized. Call FirebaseConfig.initialize() first.',
      );
    }
    return _firestore!;
  }

  /// Check if Firebase is initialized
  static bool get isInitialized => _firestore != null;

  /// Get reference to stocks collection
  static CollectionReference get stocksCollection {
    return firestore.collection('stocks');
  }

  /// Get reference to metadata collection
  static CollectionReference get metadataCollection {
    return firestore.collection('metadata');
  }

  /// Get reference to metadata document
  static DocumentReference get metadataDocument {
    return metadataCollection.doc('rs_scores');
  }

  /// Enable network (useful after going offline)
  static Future<void> enableNetwork() async {
    await firestore.enableNetwork();
  }

  /// Disable network (useful for testing offline behavior)
  static Future<void> disableNetwork() async {
    await firestore.disableNetwork();
  }

  /// Clear Firestore cache
  ///
  /// Useful for forcing a fresh data fetch
  static Future<void> clearCache() async {
    await firestore.clearPersistence();
  }

  /// Terminate Firestore instance
  ///
  /// Should be called when the app is being disposed
  /// (rarely needed in normal app lifecycle)
  static Future<void> terminate() async {
    await firestore.terminate();
    _firestore = null;
  }
}
