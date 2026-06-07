import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String? id;
  final String userId;
  final String kategori;
  final String deskripsi;
  final String foto;
  final double latitude;
  final double longitude;
  final String status;
  final DateTime createdAt;

  ReportModel({
    this.id,
    required this.userId,
    required this.kategori,
    required this.deskripsi,
    required this.foto,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'foto': foto,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ReportModel.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return ReportModel.fromMap(map, doc.id);
  }

  factory ReportModel.fromMap(Map<String, dynamic> map, String id) {
    final createdAtValue = map['createdAt'];
    DateTime dateTime;

    if (createdAtValue is Timestamp) {
      dateTime = createdAtValue.toDate();
    } else if (createdAtValue is String) {
      dateTime = DateTime.tryParse(createdAtValue) ?? DateTime.now();
    } else {
      dateTime = DateTime.now();
    }

    return ReportModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      kategori: map['kategori'] as String? ?? '',
      deskripsi: map['deskripsi'] as String? ?? '',
      foto: map['foto'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] as String? ?? 'Menunggu',
      createdAt: dateTime,
    );
  }
}
