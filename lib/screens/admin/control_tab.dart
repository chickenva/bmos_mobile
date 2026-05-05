// lib/screens/admin/control_tab.dart

import 'package:flutter/material.dart';

// Đưa Class ConsoleLog vào đây để dùng nội bộ, bỏ file models.dart
class ConsoleLog {
  final String time;
  final String message;
  final Color color;
  ConsoleLog(this.time, this.message, this.color);
}

class ControlTab extends StatelessWidget {
  final bool isRelayOn;
  final List<ConsoleLog> consoleLogs;
  final ValueChanged<bool> onToggleRelay;

  const ControlTab({
    Key? key,
    required this.isRelayOn,
    required this.consoleLogs,
    required this.onToggleRelay,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Bảng Điều Khiển Thiết Bị",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: SwitchListTile(
              title: const Text(
                "Phát lệnh [LED_TEST]",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                isRelayOn ? "Trạng thái: ĐANG BẬT" : "Trạng thái: ĐANG TẮT",
                style: TextStyle(color: isRelayOn ? Colors.green : Colors.grey),
              ),
              value: isRelayOn,
              activeColor: Colors.green,
              onChanged: onToggleRelay,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Lịch sử lệnh (Terminal Log):",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: ListView.builder(
                itemCount: consoleLogs.length,
                itemBuilder: (context, index) {
                  var log = consoleLogs[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "[${log.time}] ",
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                              fontFamily: 'monospace',
                            ),
                          ),
                          TextSpan(
                            text: log.message,
                            style: TextStyle(
                              color: log.color,
                              fontSize: 12,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
