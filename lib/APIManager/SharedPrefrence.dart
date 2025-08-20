import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefrenceModel {
  static getData(String key) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    String? value = pref.getString(key);
    return value;
  }

  static setData(String key, String data) async {
    SharedPreferences? pref = await SharedPreferences.getInstance();
    await pref.setString(key, data);
  }

  static removeAllPrefrence() async {
    SharedPreferences? pref = await SharedPreferences.getInstance();
    await pref.clear();
  }

  static removePrefrence(String key) async {
    SharedPreferences? pref = await SharedPreferences.getInstance();
    await pref.remove(key);
  }
}
