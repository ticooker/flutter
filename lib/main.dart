import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const SmartLightApp());
}

class SmartLightApp extends StatelessWidget {
  const SmartLightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const LightControlPage(deviceId: 4),
    );
  }
}

class LightControlPage extends StatefulWidget {
  final int deviceId;

  const LightControlPage({super.key, required this.deviceId});

  @override
  State<LightControlPage> createState() => _LightControlPageState();
}

class _LightControlPageState extends State<LightControlPage> {
  bool isOn = false;
  double intensity = 0.5;

  final String baseUrl = "http://172.20.10.3:8080";

  /// ======================================
  ///         GỬI LỆNH TỚI ESP/Server
  /// ======================================
  Future<void> sendControlToBackend(String payload) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/devices/${widget.deviceId}/control"),
        headers: {"Content-Type": "text/plain"},
        body: payload,
      );

      debugPrint("Send payload = $payload → ${response.statusCode}");
    } catch (e) {
      debugPrint("Lỗi khi gửi lệnh: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF20382C),
      body: SafeArea(
        child: Stack(
          children: [
            /// ===========================================================
            ///                    PHẦN HIỂN THỊ ĐÈN
            /// ===========================================================
            Positioned.fill(
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  /// Lồng đèn
                  Transform.translate(
                    offset: const Offset(0, 20),
                    child: Image.asset(
                      "assets/lamp.png",
                      width: 220,
                      fit: BoxFit.contain,
                    ),
                  ),

                  /// Vector sáng
                  Transform.translate(
                    offset: const Offset(0, -30),
                    child: AnimatedOpacity(
                      opacity: isOn ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: Image.asset(
                        "assets/vector.png",
                        width: 110,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  /// Glow sáng CODE
                  Transform.translate(
                    offset: const Offset(0, -80),
                    child: AnimatedOpacity(
                      opacity: isOn ? (0.3 + intensity * 0.7) : 0.0,
                      duration: const Duration(milliseconds: 400),
                      child: Transform.scale(
                        scale: 2.0 + intensity * 0.6,
                        child: Container(
                          width: 500,
                          height: 300,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Colors.white.withOpacity(0.7 * intensity),
                                Colors.white.withOpacity(0.0),
                              ],
                              stops: const [0.0, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// ===========================================================
            ///                 HEADER
            /// ===========================================================
            Positioned(
              top: 20,
              left: 20,
              child: Row(
                children: const [
                  Icon(Icons.arrow_back_ios, color: Colors.white, size: 18),
                  SizedBox(width: 10),
                  Text(
                    "Hồ Thanh Phúc",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            ),

            /// ===========================================================
            ///                 CONTROL PANEL (BOTTOM)
            /// ===========================================================
            Positioned(
              bottom: 50,
              left: 30,
              right: 30,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Island Kitchen Bar\nLED Pendant Ceiling Light",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// Công tắc ON/OFF
                  Row(
                    children: [
                      Switch(
                        value: isOn,
                        activeColor: Colors.greenAccent,
                        onChanged: (v) {
                          setState(() => isOn = v);
                          sendControlToBackend(v ? "ON" : "OFF"); // 👈 Gửi lệnh
                        },
                      ),
                      Text(
                        isOn ? "ON" : "OFF",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  /// Slider độ sáng (luôn hiển thị)
                  const SizedBox(height: 20),
                  const Text(
                    "Light Intensity",
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.lightbulb_outline,
                        color: Colors.white70,
                      ),
                      Expanded(
                        child: Slider(
                          value: intensity,
                          activeColor: Colors.white,
                          inactiveColor: Colors.white24,
                          onChanged: (v) {
                            setState(() => intensity = v);

                            /// Gửi mức sáng luôn, kể cả khi OFF
                            sendControlToBackend(
                              "brightness:${(v * 100).round()}",
                            );
                          },
                        ),
                      ),
                      const Icon(Icons.lightbulb, color: Colors.white),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
