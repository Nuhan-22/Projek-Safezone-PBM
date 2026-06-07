import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/report_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get users => _db.collection('users');
  CollectionReference get reports => _db.collection('reports');

  Future<void> createUserProfile(AppUser user) async {
    await users.doc(user.uid).set(user.toMap());
  }

  Future<AppUser?> getUserProfile(String uid) async {
    final doc = await users.doc(uid).get();
    if (!doc.exists) {
      return null;
    }
    final data = doc.data() as Map<String, dynamic>;
    return AppUser.fromMap(data);
  }

  Future<void> saveDeviceToken(String uid, String token) async {
    await users.doc(uid).set({'fcmToken': token}, SetOptions(merge: true));
  }

  Future<void> createReport(ReportModel report) async {
    await reports.add(report.toMap());
  }

  Stream<List<ReportModel>> streamAllReports() {
    return reports
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReportModel.fromDoc(doc))
            .toList());
  }

  Stream<List<ReportModel>> streamUserReports(String uid) {
    return reports
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReportModel.fromDoc(doc))
            .toList());
  }

  Future<void> updateReportStatus(String reportId, String status) async {
    await reports.doc(reportId).update({'status': status});
  }
}
