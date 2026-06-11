import 'package:cloud_firestore/cloud_firestore.dart';

/// Returns the default Firestore instance.
/// All services must use this instead of FirebaseFirestore.instance directly.
FirebaseFirestore get db => FirebaseFirestore.instance;
