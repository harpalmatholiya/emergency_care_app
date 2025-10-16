import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/messaging/providers/user_provider.dart';
import '../services/connectivity_service.dart';
import '../services/sync_service.dart';
import 'emergency_cases/emergency_cases_screen.dart';
import 'emergency_cases/create_emergency_case_screen.dart';
import 'medical_reports/medical_reports_screen.dart';
import 'messaging/messaging_screen.dart';
import 'user_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const EmergencyCasesScreen(),
    const MedicalReportsScreen(),
    const MessagingScreen(),
    const UserProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
  }

  void _checkConnectivity() {
    final connectivityService = context.read<ConnectivityService>();
    if (!connectivityService.isConnected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showOfflineDialog();
      });
    }
  }

  void _showOfflineDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.wifi_off, color: Colors.orange),
            SizedBox(width: 10),
            Text('Offline Mode'),
          ],
        ),
        content: const Text(
          'You are currently offline. The app will work with local data only. '
          'Data will be synced when you reconnect to the internet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final currentUser = userProvider.currentUser;

        return Scaffold(
          appBar: AppBar(
            title: Text(_getAppBarTitle()),
            actions: [
              // Connectivity indicator
              Consumer<ConnectivityService>(
                builder: (context, connectivityService, child) {
                  return Icon(
                    connectivityService.isConnected
                        ? Icons.wifi
                        : Icons.wifi_off,
                    color: connectivityService.isConnected
                        ? Colors.white
                        : Colors.orange,
                  );
                },
              ),
              const SizedBox(width: 10),

              // Sync indicator
              Consumer<SyncService>(
                builder: (context, syncService, child) {
                  if (syncService.isSyncing) {
                    return const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    );
                  } else if (syncService.pendingItems > 0) {
                    return Stack(
                      children: [
                        const Icon(Icons.sync_problem, color: Colors.orange),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '${syncService.pendingItems}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                  return const Icon(Icons.sync, color: Colors.white);
                },
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            selectedItemColor: Theme.of(context).primaryColor,
            unselectedItemColor: Colors.grey,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.emergency),
                label: 'Emergency Cases',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.medical_information),
                label: 'Medical Reports',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.message),
                label: 'Messages',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
          floatingActionButton: _currentIndex == 0
              ? FloatingActionButton(
                  onPressed: () => _navigateToCreateEmergency(),
                  child: const Icon(Icons.add),
                )
              : null,
        );
      },
    );
  }

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0:
        return 'Emergency Cases';
      case 1:
        return 'Medical Reports';
      case 2:
        return 'Messages';
      case 3:
        return 'Profile';
      default:
        return 'Emergency Care';
    }
  }

  void _navigateToCreateEmergency() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CreateEmergencyCaseScreen(),
      ),
    );
  }
}
