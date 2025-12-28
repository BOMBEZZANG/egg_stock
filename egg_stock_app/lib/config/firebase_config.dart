import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../firebase_options.dart';

/// Firebase configuration and initialization
///
/// This class handles Firebase initialization and provides
/// access to Firebase services with proper configuration.
class FirebaseConfig {
  // Prevent instantiation
  FirebaseConfig._();

  static FirebaseFirestore? _firestore;
  static FirebaseAnalytics? _analytics;
  static FirebaseAnalyticsObserver? _analyticsObserver;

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

      // Initialize Analytics
      _initializeAnalytics();
    } catch (e) {
      // Re-throw to be handled by caller
      rethrow;
    }
  }

  /// Initialize Firebase Analytics
  static void _initializeAnalytics() {
    _analytics = FirebaseAnalytics.instance;
    _analyticsObserver = FirebaseAnalyticsObserver(analytics: _analytics!);

    // Enable analytics collection
    _analytics!.setAnalyticsCollectionEnabled(true);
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
    _analytics = null;
    _analyticsObserver = null;
  }

  // ==================== Analytics ====================

  /// Get Analytics instance
  static FirebaseAnalytics get analytics {
    if (_analytics == null) {
      throw Exception(
        'Analytics not initialized. Call FirebaseConfig.initialize() first.',
      );
    }
    return _analytics!;
  }

  /// Get Analytics Observer for navigation tracking
  static FirebaseAnalyticsObserver get analyticsObserver {
    if (_analyticsObserver == null) {
      throw Exception(
        'Analytics not initialized. Call FirebaseConfig.initialize() first.',
      );
    }
    return _analyticsObserver!;
  }

  /// Log custom event
  static Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    await analytics.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  /// Log screen view
  static Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    await analytics.logScreenView(
      screenName: screenName,
      screenClass: screenClass,
    );
  }

  /// Set user property
  static Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    await analytics.setUserProperty(
      name: name,
      value: value,
    );
  }
}
