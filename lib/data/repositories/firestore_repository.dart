import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Custom exceptions for Firestore operations
class FirestoreException implements Exception {
  final String message;
  final String code;

  FirestoreException(this.message, this.code);

  @override
  String toString() => 'FirestoreException: $message (Code: $code)';
}

/// Generic Firestore repository with common operations
class FirestoreRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Map<String, CollectionReference> _collections = {};

  /// Get collection reference with caching
  CollectionReference _getCollection(String collectionName) {
    if (_collections[collectionName] == null) {
      _collections[collectionName] = _firestore.collection(collectionName);
    }
    return _collections[collectionName]!;
  }

  /// Get document reference
  DocumentReference getDocument(String collectionName, String documentId) {
    return _getCollection(collectionName).doc(documentId);
  }

  /// Add document to collection
  Future<DocumentReference> addDocument<T>({
    required String collectionName,
    required Map<String, dynamic> data,
  }) async {
    try {
      return await _getCollection(collectionName).add(data);
    } on FirebaseException catch (e) {
      throw FirestoreException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw FirestoreException('Failed to add document: $e', 'unknown');
    }
  }

  /// Set document (create or update)
  Future<void> setDocument<T>({
    required String collectionName,
    required String documentId,
    required Map<String, dynamic> data,
    bool merge = false,
  }) async {
    try {
      await getDocument(collectionName, documentId).set(data, SetOptions(merge: merge));
    } on FirebaseException catch (e) {
      throw FirestoreException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw FirestoreException('Failed to set document: $e', 'unknown');
    }
  }

  /// Get document by ID
  Future<DocumentSnapshot> getDocumentById({
    required String collectionName,
    required String documentId,
  }) async {
    try {
      return await getDocument(collectionName, documentId).get();
    } on FirebaseException catch (e) {
      throw FirestoreException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw FirestoreException('Failed to get document: $e', 'unknown');
    }
  }

  /// Update document
  Future<void> updateDocument({
    required String collectionName,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await getDocument(collectionName, documentId).update(data);
    } on FirebaseException catch (e) {
      throw FirestoreException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw FirestoreException('Failed to update document: $e', 'unknown');
    }
  }

  /// Delete document
  Future<void> deleteDocument({
    required String collectionName,
    required String documentId,
  }) async {
    try {
      await getDocument(collectionName, documentId).delete();
    } on FirebaseException catch (e) {
      throw FirestoreException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw FirestoreException('Failed to delete document: $e', 'unknown');
    }
  }

  /// Query documents with filters
  Future<QuerySnapshot> queryDocuments({
    required String collectionName,
    List<QueryConstraint> constraints = const [],
    int? limit,
  }) async {
    try {
      Query query = _getCollection(collectionName);
      
      for (final constraint in constraints) {
        query = constraint.apply(query);
      }
      
      if (limit != null) {
        query = query.limit(limit);
      }
      
      return await query.get();
    } on FirebaseException catch (e) {
      throw FirestoreException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw FirestoreException('Failed to query documents: $e', 'unknown');
    }
  }

  /// Stream documents with real-time updates
  Stream<QuerySnapshot> streamDocuments({
    required String collectionName,
    List<QueryConstraint> constraints = const [],
    int? limit,
  }) {
    Query query = _getCollection(collectionName);
    
    for (final constraint in constraints) {
      query = constraint.apply(query);
    }
    
    if (limit != null) {
      query = query.limit(limit);
    }
    
    return query.snapshots();
  }

  /// Stream single document
  Stream<DocumentSnapshot> streamDocument({
    required String collectionName,
    required String documentId,
  }) {
    return getDocument(collectionName, documentId).snapshots();
  }

  /// Batch write operations
  Future<void> batchWrite(List<BatchOperation> operations) async {
    try {
      final batch = _firestore.batch();
      
      for (final operation in operations) {
        operation.apply(batch);
      }
      
      await batch.commit();
    } on FirebaseException catch (e) {
      throw FirestoreException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw FirestoreException('Failed to execute batch: $e', 'unknown');
    }
  }

  /// Run transaction
  Future<T> runTransaction<T>(
    Future<T> Function(Transaction transaction) transactionHandler,
  ) async {
    try {
      return await _firestore.runTransaction(transactionHandler);
    } on FirebaseException catch (e) {
      throw FirestoreException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw FirestoreException('Transaction failed: $e', 'unknown');
    }
  }

  /// Get user-friendly error message from Firestore exception
  String _getErrorMessage(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Permission denied. You don\'t have access to this resource.';
      case 'not-found':
        return 'The requested document was not found.';
      case 'already-exists':
        return 'The document already exists.';
      case 'resource-exhausted':
        return 'Quota exceeded. Please try again later.';
      case 'failed-precondition':
        return 'Operation failed due to preconditions not being met.';
      case 'aborted':
        return 'The operation was aborted.';
      case 'out-of-range':
        return 'The operation was attempted past the valid range.';
      case 'unimplemented':
        return 'The operation is not implemented or supported.';
      case 'internal':
        return 'Internal server error. Please try again later.';
      case 'unavailable':
        return 'Service unavailable. Please check your connection.';
      case 'data-loss':
        return 'Data loss occurred. Please try again.';
      case 'unauthenticated':
        return 'You are not authenticated. Please sign in.';
      case 'deadline-exceeded':
        return 'The operation timed out. Please try again.';
      default:
        return e.message ?? 'A database error occurred.';
    }
  }
}

/// Query constraint for Firestore queries
abstract class QueryConstraint {
  Query apply(Query query);
}

/// Where constraint
class WhereConstraint extends QueryConstraint {
  final String field;
  final String operator;
  final dynamic value;

  WhereConstraint(this.field, this.operator, this.value);

  @override
  Query apply(Query query) {
    return query.where(field, isEqualTo: value);
  }
}

/// OrderBy constraint
class OrderByConstraint extends QueryConstraint {
  final String field;
  final bool descending;

  OrderByConstraint(this.field, {this.descending = false});

  @override
  Query apply(Query query) {
    return query.orderBy(field, descending: descending);
  }
}

/// Limit constraint
class LimitConstraint extends QueryConstraint {
  final int limit;

  LimitConstraint(this.limit);

  @override
  Query apply(Query query) {
    return query.limit(limit);
  }
}

/// Batch operation for batch writes
abstract class BatchOperation {
  void apply(WriteBatch batch);
}

/// Set operation
class SetOperation extends BatchOperation {
  final DocumentReference reference;
  final Map<String, dynamic> data;
  final bool merge;

  SetOperation(this.reference, this.data, {this.merge = false});

  @override
  void apply(WriteBatch batch) {
    batch.set(reference, data, SetOptions(merge: merge));
  }
}

/// Update operation
class UpdateOperation extends BatchOperation {
  final DocumentReference reference;
  final Map<String, dynamic> data;

  UpdateOperation(this.reference, this.data);

  @override
  void apply(WriteBatch batch) {
    batch.update(reference, data);
  }
}

/// Delete operation
class DeleteOperation extends BatchOperation {
  final DocumentReference reference;

  DeleteOperation(this.reference);

  @override
  void apply(WriteBatch batch) {
    batch.delete(reference);
  }
}
