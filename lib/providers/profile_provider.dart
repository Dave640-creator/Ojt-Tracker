import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/user_profile.dart';

class ProfileProvider extends ChangeNotifier {
  UserProfile _profile = const UserProfile();
  String _currentUsername = '';

  UserProfile get profile => _profile;
  double get requiredHours => _profile.requiredHours;
  String get currentUsername => _currentUsername;

  Future<void> loadProfile(String username) async {
    _currentUsername = username;
    _profile = await DatabaseHelper.instance.getProfile(username: username);
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile profile) async {
    final updated = profile.copyWith(username: _currentUsername);
    await DatabaseHelper.instance.saveProfile(updated);
    _profile = updated;
    notifyListeners();
  }

  Future<void> updateRequiredHours(double hours) async {
    await DatabaseHelper.instance
        .updateRequiredHours(hours, username: _currentUsername);
    _profile = _profile.copyWith(requiredHours: hours);
    notifyListeners();
  }

  void clearProfile() {
    _profile = const UserProfile();
    _currentUsername = '';
    notifyListeners();
  }
}
