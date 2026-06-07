import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../models/report_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/report_card.dart';
import 'create_report_screen.dart';
import 'report_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  static const _titles = [
    'Peta Insiden',
    'Buat Laporan',
    'Riwayat Laporan',
  ];

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final pages = [
      const UserMapTab(),
      const CreateReportScreen(),
      const ReportHistoryScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.logout();
            },
          )
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Lapor',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }
}

class UserMapTab extends StatelessWidget {
  const UserMapTab({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = Provider.of<FirestoreService>(context, listen: false);
    return StreamBuilder<List<ReportModel>>(
      stream: firestore.streamAllReports(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final reports = snapshot.data ?? [];
        final markers = reports
            .map(
              (report) => Marker(
                markerId: MarkerId(report.id ?? report.userId),
                position: LatLng(report.latitude, report.longitude),
                infoWindow: InfoWindow(
                  title: report.kategori,
                  snippet: '${report.status} • ${report.deskripsi}',
                ),
              ),
            )
            .toSet();

        return GoogleMap(
          initialCameraPosition: const CameraPosition(
            target: LatLng(-8.173, 113.700),
            zoom: 12,
          ),
          markers: markers,
          myLocationEnabled: true,
          zoomControlsEnabled: false,
        );
      },
    );
  }
}
