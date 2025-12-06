import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  RxBool isDark = false.obs;

  @override
  void onInit() {
    loadTheme();
    super.onInit();
  }

  void loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    isDark.value = prefs.getBool("isDark") ?? false;
    Get.changeThemeMode(isDark.value ? ThemeMode.dark : ThemeMode.light);
  }

  void toggleTheme(bool value) async {
    isDark.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("isDark", value);
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }
}
