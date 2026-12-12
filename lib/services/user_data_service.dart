import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_data.dart';

// Saves personal data under a key that contains the user id:
//   userData_user_123  ->  {"favorites": [...]}
// So two users can never read each other's data.
class UserDataService {
  final SharedPreferencesAsync _prefs;

  UserDataService({SharedPreferencesAsync? prefs})
      : _prefs = prefs ?? SharedPreferencesAsync();

  String _key(String userId) => 'userData_$userId';

  Future<UserData> load(String userId) async {
    final text = await _prefs.getString(_key(userId));
    if (text == null) return UserData.empty; // new account: nothing yet

    try {
      return UserData.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } on FormatException {
      return UserData.empty;
    }
  }

  Future<void> save(String userId, UserData data) {
    return _prefs.setString(_key(userId), jsonEncode(data.toJson()));
  }
}
