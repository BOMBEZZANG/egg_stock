import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/stock.dart';
import '../models/rs_metadata.dart';
import '../models/rs_history_point.dart';
import '../config/firebase_config.dart';

/// Firebase service for fetching stock data from Firestore
///
/// Provides methods to fetch stocks, metadata, and individual stock details.
/// Implements caching and error handling for production use.
class FirebaseService {
  final FirebaseFirestore _firestore;

  FirebaseService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseConfig.firestore;

  // ==================== Fetch All Stocks ====================

  /// Fetch all stocks from Firestore
  ///
  /// Returns a list of all stocks sorted by RS score (descending).
  /// Throws an exception if the fetch fails.
  Future<List<Stock>> fetchAllStocks() async {
    try {
      // Query all stocks, ordered by RS score descending
      final querySnapshot = await _firestore
          .collection('stocks')
          .orderBy('rs_score', descending: true)
          .get(const GetOptions(source: Source.serverAndCache));

      // Convert documents to Stock objects
      final stocks = querySnapshot.docs.map((doc) {
        try {
          final data = doc.data();
          return Stock.fromJson(data);
        } catch (e) {
          // Log parsing error but continue with other stocks
          print('Error parsing stock ${doc.id}: $e');
          return null;
        }
      }).whereType<Stock>().toList(); // Filter out null values

      return stocks;
    } on FirebaseException catch (e) {
      throw _handleFirebaseException(e);
    } catch (e) {
      throw Exception('Failed to fetch stocks: $e');
    }
  }

  /// Fetch stocks with pagination
  ///
  /// [limit] - Number of stocks to fetch
  /// [lastDocument] - Last document from previous fetch (for pagination)
  Future<List<Stock>> fetchStocksPaginated({
    required int limit,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore
          .collection('stocks')
          .orderBy('rs_score', descending: true)
          .limit(limit);

      // If lastDocument is provided, start after it
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final querySnapshot =
          await query.get(const GetOptions(source: Source.serverAndCache));

      final stocks = querySnapshot.docs
          .map((doc) {
            try {
              return Stock.fromJson(doc.data() as Map<String, dynamic>);
            } catch (e) {
              print('Error parsing stock ${doc.id}: $e');
              return null;
            }
          })
          .whereType<Stock>()
          .toList();

      return stocks;
    } on FirebaseException catch (e) {
      throw _handleFirebaseException(e);
    } catch (e) {
      throw Exception('Failed to fetch paginated stocks: $e');
    }
  }

  // ==================== Fetch Single Stock ====================

  /// Fetch a single stock by ticker code
  ///
  /// Returns null if stock is not found.
  /// Throws an exception if the fetch fails.
  Future<Stock?> fetchStock(String ticker) async {
    try {
      final docSnapshot = await _firestore
          .collection('stocks')
          .doc(ticker)
          .get(const GetOptions(source: Source.serverAndCache));

      if (!docSnapshot.exists) {
        return null;
      }

      final data = docSnapshot.data();
      if (data == null) {
        return null;
      }

      return Stock.fromJson(data);
    } on FirebaseException catch (e) {
      throw _handleFirebaseException(e);
    } catch (e) {
      throw Exception('Failed to fetch stock $ticker: $e');
    }
  }

  // ==================== Fetch Metadata ====================

  /// Fetch metadata (aggregate statistics)
  ///
  /// Returns metadata including total counts, RS distributions, etc.
  /// Throws an exception if the fetch fails.
  Future<RSMetadata> fetchMetadata() async {
    try {
      final docSnapshot = await _firestore
          .collection('metadata')
          .doc('rs_scores')
          .get(const GetOptions(source: Source.serverAndCache));

      if (!docSnapshot.exists) {
        throw Exception('Metadata document not found');
      }

      final data = docSnapshot.data();
      if (data == null) {
        throw Exception('Metadata data is null');
      }

      return RSMetadata.fromJson(data);
    } on FirebaseException catch (e) {
      throw _handleFirebaseException(e);
    } catch (e) {
      throw Exception('Failed to fetch metadata: $e');
    }
  }

  // ==================== Query Stocks ====================

  /// Fetch stocks by market (KOSPI, KOSDAQ, KONEX)
  Future<List<Stock>> fetchStocksByMarket(String market) async {
    try {
      final querySnapshot = await _firestore
          .collection('stocks')
          .where('market', isEqualTo: market)
          .orderBy('rs_score', descending: true)
          .get(const GetOptions(source: Source.serverAndCache));

      final stocks = querySnapshot.docs
          .map((doc) {
            try {
              return Stock.fromJson(doc.data());
            } catch (e) {
              print('Error parsing stock ${doc.id}: $e');
              return null;
            }
          })
          .whereType<Stock>()
          .toList();

      return stocks;
    } on FirebaseException catch (e) {
      throw _handleFirebaseException(e);
    } catch (e) {
      throw Exception('Failed to fetch stocks by market: $e');
    }
  }

  /// Fetch stocks by RS score range
  Future<List<Stock>> fetchStocksByRsRange({
    required int minRsScore,
    required int maxRsScore,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection('stocks')
          .where('rs_score', isGreaterThanOrEqualTo: minRsScore)
          .where('rs_score', isLessThanOrEqualTo: maxRsScore)
          .orderBy('rs_score', descending: true)
          .get(const GetOptions(source: Source.serverAndCache));

      final stocks = querySnapshot.docs
          .map((doc) {
            try {
              return Stock.fromJson(doc.data());
            } catch (e) {
              print('Error parsing stock ${doc.id}: $e');
              return null;
            }
          })
          .whereType<Stock>()
          .toList();

      return stocks;
    } on FirebaseException catch (e) {
      throw _handleFirebaseException(e);
    } catch (e) {
      throw Exception('Failed to fetch stocks by RS range: $e');
    }
  }

  /// Search stocks by name or ticker
  ///
  /// Note: This is a client-side search. For production, consider
  /// using Algolia or similar for better search performance.
  Future<List<Stock>> searchStocks(String query) async {
    try {
      // Fetch all stocks (will use cache if available)
      final allStocks = await fetchAllStocks();

      // Client-side filtering
      final lowercaseQuery = query.toLowerCase();
      return allStocks.where((stock) {
        return stock.name.toLowerCase().contains(lowercaseQuery) ||
            stock.ticker.contains(query);
      }).toList();
    } catch (e) {
      throw Exception('Failed to search stocks: $e');
    }
  }

  // ==================== Fetch RS History ====================

  /// Fetch RS score history for a stock (last 90 days)
  ///
  /// Returns a list of RsHistoryPoint sorted by date ascending (oldest first).
  /// This enables visualization of RS score trends over time.
  Future<List<RsHistoryPoint>> fetchRsHistory(String ticker) async {
    try {
      print('[DEBUG] Fetching RS history for $ticker');

      // First try without orderBy to avoid index issues
      final querySnapshot = await _firestore
          .collection('stocks')
          .doc(ticker)
          .collection('rs_history')
          .limit(90)
          .get(const GetOptions(source: Source.serverAndCache));

      print('[DEBUG] Found ${querySnapshot.docs.length} documents');

      if (querySnapshot.docs.isEmpty) {
        print('[DEBUG] No documents found for $ticker');
        return [];
      }

      // Print first document for debugging
      if (querySnapshot.docs.isNotEmpty) {
        final firstDoc = querySnapshot.docs.first;
        print('[DEBUG] First doc ID: ${firstDoc.id}');
        print('[DEBUG] First doc data: ${firstDoc.data()}');
      }

      final history = querySnapshot.docs.map((doc) {
        final data = doc.data();
        return RsHistoryPoint.fromJson(data);
      }).toList();

      // Sort by date manually (handles mixed date formats)
      history.sort((a, b) => a.date.compareTo(b.date));

      print('[DEBUG] Parsed ${history.length} history points');
      return history;
    } on FirebaseException catch (e) {
      print('[DEBUG] FirebaseException: ${e.code} - ${e.message}');
      throw _handleFirebaseException(e);
    } catch (e) {
      print('[DEBUG] Error fetching RS history: $e');
      throw Exception('Failed to fetch RS history: $e');
    }
  }

  // ==================== Cache Management ====================

  /// Force refresh data from server (bypass cache)
  Future<List<Stock>> fetchAllStocksFromServer() async {
    try {
      final querySnapshot = await _firestore
          .collection('stocks')
          .orderBy('rs_score', descending: true)
          .get(const GetOptions(source: Source.server));

      final stocks = querySnapshot.docs
          .map((doc) {
            try {
              return Stock.fromJson(doc.data());
            } catch (e) {
              print('Error parsing stock ${doc.id}: $e');
              return null;
            }
          })
          .whereType<Stock>()
          .toList();

      return stocks;
    } on FirebaseException catch (e) {
      throw _handleFirebaseException(e);
    } catch (e) {
      throw Exception('Failed to fetch stocks from server: $e');
    }
  }

  /// Clear Firestore cache
  Future<void> clearCache() async {
    try {
      await FirebaseConfig.clearCache();
    } catch (e) {
      throw Exception('Failed to clear cache: $e');
    }
  }

  // ==================== Error Handling ====================

  /// Handle Firebase exceptions and convert to user-friendly messages
  Exception _handleFirebaseException(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return Exception(
          'Permission denied. Please check Firestore security rules.',
        );
      case 'unavailable':
        return Exception(
          'Service unavailable. Please check your internet connection.',
        );
      case 'not-found':
        return Exception('Data not found.');
      case 'already-exists':
        return Exception('Data already exists.');
      case 'resource-exhausted':
        return Exception('Too many requests. Please try again later.');
      case 'failed-precondition':
        return Exception('Operation failed. Please try again.');
      case 'aborted':
        return Exception('Operation aborted. Please try again.');
      case 'out-of-range':
        return Exception('Invalid range.');
      case 'unimplemented':
        return Exception('Operation not supported.');
      case 'internal':
        return Exception('Internal error. Please try again.');
      case 'deadline-exceeded':
        return Exception('Request timeout. Please try again.');
      case 'cancelled':
        return Exception('Operation cancelled.');
      default:
        return Exception('An error occurred: ${e.message}');
    }
  }

  // ==================== Statistics ====================

  /// Get count of stocks (from metadata)
  Future<int> getStockCount() async {
    try {
      final metadata = await fetchMetadata();
      return metadata.totalCount;
    } catch (e) {
      throw Exception('Failed to get stock count: $e');
    }
  }

  /// Check if service is available
  Future<bool> checkConnection() async {
    try {
      await _firestore
          .collection('metadata')
          .doc('rs_scores')
          .get(const GetOptions(source: Source.server));
      return true;
    } catch (e) {
      return false;
    }
  }
}
