// lib/screens/admin/charge_discharge_tab.dart

import 'package:flutter/material.dart';
import 'control_tab.dart';

class ChargeDischargeTab extends StatefulWidget {
  final bool isSocketConnected;
  final bool isMcuConnected;
  final bool isSystemRunning;
  final String? currentRunningAction;
  final String? mcuId;
  final List<ConsoleLog> consoleLogs;

  final VoidCallback onChargeManual;
  final VoidCallback onDischargeManual;
  final VoidCallback onStop;
  final ValueChanged<int> onChargeAuto;

  const ChargeDischargeTab({
    Key? key,
    required this.isSocketConnected,
    required this.isMcuConnected,
    required this.isSystemRunning,
    required this.currentRunningAction,
    required this.mcuId,
    required this.consoleLogs,
    required this.onChargeManual,
    required this.onDischargeManual,
    required this.onStop,
    required this.onChargeAuto,
  }) : super(key: key);

  @override
  State<ChargeDischargeTab> createState() => _ChargeDischargeTabState();
}

class _ChargeDischargeTabState extends State<ChargeDischargeTab> {
  final TextEditingController _minutesCtrl = TextEditingController(text: '5');

  bool get canSendCommand => widget.isSocketConnected && widget.isMcuConnected;

  bool get isCharging =>
      widget.isSystemRunning && widget.currentRunningAction == 'CHARGE';

  bool get isDischarging =>
      widget.isSystemRunning && widget.currentRunningAction == 'DISCHARGE';

  Color _statusColor() {
    if (!widget.isSocketConnected) return Colors.red;
    if (!widget.isMcuConnected) return Colors.deepOrange;
    if (!widget.isSystemRunning) return Colors.grey;
    if (widget.currentRunningAction == 'CHARGE') return Colors.green;
    if (widget.currentRunningAction == 'DISCHARGE') return Colors.orange;
    return Colors.grey;
  }

  String _statusText() {
    if (!widget.isSocketConnected) return 'Mất kết nối Socket.IO với Server';
    if (!widget.isMcuConnected) return 'Server chưa kết nối với MCU';
    if (!widget.isSystemRunning) return 'Hệ thống đang DỪNG';
    if (widget.currentRunningAction == 'CHARGE') return 'ĐANG SẠC';
    if (widget.currentRunningAction == 'DISCHARGE') return 'ĐANG XẢ';
    return 'Không xác định';
  }

  String _subStatusText() {
    if (!widget.isSocketConnected) {
      return 'Kiểm tra app có kết nối server port 1111 chưa';
    }

    if (!widget.isMcuConnected) {
      return 'Kiểm tra phần cứng có kết nối TCP vào port 2222 chưa';
    }

    if (widget.mcuId == null || widget.mcuId!.isEmpty) {
      return 'MCU đã kết nối';
    }

    return 'MCU: ${widget.mcuId}';
  }

  void _handleAutoCharge() {
    final int? minutes = int.tryParse(_minutesCtrl.text.trim());

    if (minutes == null || minutes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập số phút hợp lệ'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    widget.onChargeAuto(minutes);
  }

  @override
  void dispose() {
    _minutesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Sạc/Xả Tự Động BMOS',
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
            child: ListTile(
              leading: Icon(
                canSendCommand ? Icons.cloud_done : Icons.cloud_off,
                color: _statusColor(),
              ),
              title: Text(
                _statusText(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _statusColor(),
                ),
              ),
              subtitle: Text(_subStatusText()),
            ),
          ),

          const SizedBox(height: 16),

          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Chế độ thủ công',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: !canSendCommand || isCharging
                              ? null
                              : widget.onChargeManual,
                          icon: const Icon(Icons.battery_charging_full),
                          label: const Text('SẠC'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey[300],
                            disabledForegroundColor: Colors.grey[600],
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: !canSendCommand || isDischarging
                              ? null
                              : widget.onDischargeManual,
                          icon: const Icon(Icons.bolt),
                          label: const Text('XẢ'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey[300],
                            disabledForegroundColor: Colors.grey[600],
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Chế độ tự động',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: _minutesCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Thời gian sạc',
                      suffixText: 'phút',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed: !canSendCommand || isCharging
                        ? null
                        : _handleAutoCharge,
                    icon: const Icon(Icons.timer),
                    label: const Text('SẠC TỰ ĐỘNG'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey[300],
                      disabledForegroundColor: Colors.grey[600],
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: !canSendCommand || !widget.isSystemRunning
                ? null
                : widget.onStop,
            icon: const Icon(Icons.stop_circle),
            label: const Text('DỪNG'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey[300],
              disabledForegroundColor: Colors.grey[600],
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Lịch sử Sạc/Xả:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: widget.consoleLogs.isEmpty
                  ? const Center(
                      child: Text(
                        'Chưa có log...',
                        style: TextStyle(
                          color: Colors.white38,
                          fontFamily: 'monospace',
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: widget.consoleLogs.length,
                      itemBuilder: (context, index) {
                        final log = widget.consoleLogs[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '[${log.time}] ',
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
