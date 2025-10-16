import 'package:flutter/foundation.dart';
import '../../../core/database/hive_service.dart';
import '../models/user.dart';

class UserProvider extends ChangeNotifier {
  User? _currentUser;
  List<User> _users = [];
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  List<User> get users => _users;
  bool get isLoading => _isLoading;

  List<User> get doctors =>
      _users.where((user) => user.role == UserRole.doctor).toList();
  List<User> get nurses =>
      _users.where((user) => user.role == UserRole.nurse).toList();

  Future<void> initializeUsers() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load users from local storage
      final usersBox = HiveService.usersBox;
      final usersData = usersBox.values.toList();

      if (usersData.isEmpty) {
        // Create default users if none exist
        await _createDefaultUsers();
      } else {
        _users = usersData.cast<User>().toList();
      }

      // Set default current user (first nurse)
      if (_currentUser == null && nurses.isNotEmpty) {
        _currentUser = nurses.first;
      }
    } catch (e) {
      debugPrint('Error initializing users: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _createDefaultUsers() async {
    final defaultUsers = [
      User(
        id: 'nurse_1',
        name: 'Nurse Amanda Wilson',
        role: UserRole.nurse,
        email: 'amanda.wilson@hospital.com',
        createdAt: DateTime.now(),
        isActive: true,
      ),
      User(
        id: 'nurse_2',
        name: 'Nurse James Brown',
        role: UserRole.nurse,
        email: 'james.brown@hospital.com',
        createdAt: DateTime.now(),
        isActive: true,
      ),
      User(
        id: 'nurse_3',
        name: 'Nurse Maria Garcia',
        role: UserRole.nurse,
        email: 'maria.garcia@hospital.com',
        createdAt: DateTime.now(),
        isActive: true,
      ),
      User(
        id: 'doctor_1',
        name: 'Dr. Sarah Johnson',
        role: UserRole.doctor,
        email: 'sarah.johnson@hospital.com',
        createdAt: DateTime.now(),
        isActive: true,
      ),
      User(
        id: 'doctor_2',
        name: 'Dr. Michael Chen',
        role: UserRole.doctor,
        email: 'michael.chen@hospital.com',
        createdAt: DateTime.now(),
        isActive: true,
      ),
      User(
        id: 'doctor_3',
        name: 'Dr. Emily Rodriguez',
        role: UserRole.doctor,
        email: 'emily.rodriguez@hospital.com',
        createdAt: DateTime.now(),
        isActive: true,
      ),
    ];

    final usersBox = HiveService.usersBox;
    for (final user in defaultUsers) {
      await usersBox.put(user.id, user);
    }

    _users = defaultUsers;
  }

  void setCurrentUser(User user) {
    _currentUser = user;
    notifyListeners();
  }

  User? getUserById(String id) {
    try {
      return _users.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> addUser(User user) async {
    try {
      final usersBox = HiveService.usersBox;
      await usersBox.put(user.id, user);
      _users.add(user);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding user: $e');
    }
  }

  Future<void> updateUser(User user) async {
    try {
      final usersBox = HiveService.usersBox;
      await usersBox.put(user.id, user);

      final index = _users.indexWhere((u) => u.id == user.id);
      if (index != -1) {
        _users[index] = user;
        if (_currentUser?.id == user.id) {
          _currentUser = user;
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating user: $e');
    }
  }
}
