import 'package:flutter/material.dart';

const Color kLightGreen = Color(0xFFE8F6EA);
const Color kPrimaryGreen = Color(0xFF3AA76D);
const Color kDarkGreen = Color(0xFF2B8A52);
const Color kNavy = Colors.black;
const Color kAccentYellow = Color(0xFFFFC93C);

const String kLogoPath = 'assets/images/logo.jpg';

// Local PC IP for physical Android devices.
// Historically this was set to 127.0.0.1 while using `adb reverse`.
// The app now attempts to discover the PC automatically on the device's
// local Wi‑Fi subnet; `kPcLocalIp` remains the fallback (adb reverse).
const String kPcLocalIp = '127.0.0.1';
