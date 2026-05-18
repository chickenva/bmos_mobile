// lib/screens/admin/dashboard.dart

import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../config/constants.dart';
import '../login.dart';

import 'account_list_tab.dart';
import 'account_form_tab.dart';
import 'monitor_tab.dart';
import 'control_tab.dart';
import 'single_pack_monitor_tab.dart';
import 'charge_discharge_tab.dart';

class AdminDashboard extends StatefulWidget {
  final String userRole;
  const AdminDashboard({Key? key, required this.userRole}) : super(key: key);

  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  final Map<String, int> ROLE_RANK = {
    'admin': 1,
    'admin1': 2,
    'admin2': 3,
    'monitor1': 4,
    'monitor2': 5,
  };
  int get myRank => ROLE_RANK[widget.userRole] ?? 99;

  // Trạng thái chung
  late IO.Socket socket;
  bool isConnected = false;
  String serverTime = "--:--:--";

  // Khởi tạo 7 khối, mỗi khối 16 cell trống
  Map<int, List<Map<String, dynamic>>> packsData = {
    for (int i = 1; i <= 7; i++)
      i: List.generate(
        16,
        (index) => {'cell_id': index + 1, 'time': '--:--:--'},
      ),
  };

  // Dữ liệu riêng cho tab giám sát 1 khối
  List<Map<String, dynamic>> singlePackCellsData = List.generate(
    16,
    (index) => {
      'cell_id': index + 1,
      'time': '--:--:--',
      'voltage': null,
      'current': null,
      'temperature': null,
      'noi_tro': null,
      'dien_tro_tx': null,
      'bypass': null,
      'cb_chu_dong': null,
      'cb_thu_dong': null,
      'cb_tinh': null,
      'cb_dien_ap': null,
    },
  );

  bool isRelayOn = false;

  // Trạng thái dành riêng cho tab Sạc/Xả
  bool isMcuConnected = false;
  String? mcuId;
  bool isSystemRunning = false;
  String? currentRunningAction;

  List<ConsoleLog> consoleLogs = []; // Lấy Class từ control_tab.dart

  // Trạng thái Quản lý Account
  List<dynamic> accountList = [];
  bool isLoadingAccounts = false;
  String? _editId;
  final _userCtrl = TextEditingController(),
      _passCtrl = TextEditingController(),
      _nameCtrl = TextEditingController(),
      _descCtrl = TextEditingController(),
      _addrCtrl = TextEditingController(),
      _phoneCtrl = TextEditingController(),
      _mailCtrl = TextEditingController();
  String? _selectedRole;

  @override
  void initState() {
    super.initState();
    _initSocket();
    _fetchAccounts();
    _setDefaultRole();
  }

  void _setDefaultRole() {
    List<String> available = _getAvailableRoles();
    if (available.isNotEmpty) _selectedRole = available.first;
  }

  List<String> _getAvailableRoles() =>
      ROLE_RANK.keys.where((role) => (ROLE_RANK[role] ?? 99) > myRank).toList();
  String _getCurrentTime() {
    final now = DateTime.now();
    return "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
  }

  void _showMsg(String text, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  void _logout() {
    socket.disconnect();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  // LOGIC ĐIỀU KHIỂN & SOCKET
  void _addLog(String msg, Color color) {
    if (mounted)
      setState(() {
        consoleLogs.add(ConsoleLog(_getCurrentTime(), msg, color));
        if (consoleLogs.length > 50) consoleLogs.removeAt(0);
      });
  }

  void _toggleRelay(bool val) {
    setState(() => isRelayOn = val);
    _addLog(
      "📤 Phát lệnh: [LED_TEST] | Trạng thái: ${val ? 'BẬT (1)' : 'TẮT (0)'}",
      Colors.greenAccent,
    );
    if (isConnected)
      socket.emit("send-command-to-hardware", {
        "device": "LED_TEST",
        "action": val ? 1 : 0,
      });
    else
      _addLog("❌ ERROR: Mất kết nối Socket!", Colors.redAccent);
  }

  void _sendMcuCommand(Map<String, dynamic> payload) {
    if (!isConnected) {
      _addLog(
        '❌ Không gửi được: Mobile mất kết nối Socket.IO với Server.',
        Colors.redAccent,
      );
      return;
    }

    if (!isMcuConnected) {
      _addLog(
        '❌ Không gửi được: Server chưa kết nối với MCU.',
        Colors.redAccent,
      );
      return;
    }

    socket.emit('manual-mcu-command', payload);
    _addLog('📤 Đã gửi lệnh Sạc/Xả xuống MCU: $payload', Colors.greenAccent);
  }

  void _startChargeManual() {
    if (isSystemRunning && currentRunningAction == 'CHARGE') {
      _addLog('⚠️ Đang SẠC rồi, bỏ qua lệnh trùng.', Colors.orangeAccent);
      return;
    }

    _sendMcuCommand({'action': 'CHARGE'});
    _addLog('⏳ Chờ MCU xác nhận status: CHARGING...', Colors.amber);
  }

  void _startDischargeManual() {
    if (isSystemRunning && currentRunningAction == 'DISCHARGE') {
      _addLog('⚠️ Đang XẢ rồi, bỏ qua lệnh trùng.', Colors.orangeAccent);
      return;
    }

    _sendMcuCommand({'action': 'DISCHARGE'});
    _addLog('⏳ Chờ MCU xác nhận status: DISCHARGING...', Colors.amber);
  }

  void _startAutoCharge(int minutes) {
    if (isSystemRunning && currentRunningAction == 'CHARGE') {
      _addLog('⚠️ Đang SẠC rồi, bỏ qua lệnh trùng.', Colors.orangeAccent);
      return;
    }

    _sendMcuCommand({'action': 'CHARGE', 'minutes': minutes.toString()});

    _addLog(
      '⏳ Đã gửi SẠC TỰ ĐỘNG $minutes phút, chờ MCU xác nhận CHARGING...',
      Colors.amber,
    );
  }

  void _stopChargeDischarge() {
    if (!isSystemRunning) {
      _addLog('⚠️ Hệ thống đang DỪNG, bỏ qua STOP.', Colors.orangeAccent);
      return;
    }

    _sendMcuCommand({'action': 'STOP'});
    _addLog('⏳ Đã gửi STOP, chờ MCU xác nhận STOP/IDLE/DONE...', Colors.amber);
  }

  void _initSocket() {
    socket = IO.io(SOCKET_URL, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });
    socket.onConnect((_) => setState(() => isConnected = true));
    socket.onDisconnect((_) => setState(() => isConnected = false));

    socket.on('mcu-connection-status', (data) {
      if (!mounted) return;

      final bool connected = data is Map && data['connected'] == true;
      final String? id = data is Map ? data['mcu_id']?.toString() : null;

      setState(() {
        isMcuConnected = connected;
        mcuId = id;

        if (!connected) {
          isSystemRunning = false;
          currentRunningAction = null;
        }
      });

      if (connected) {
        _addLog('🔌 MCU đã kết nối: ${id ?? 'unknown'}', Colors.greenAccent);
      } else {
        _addLog('🔴 MCU đã ngắt kết nối.', Colors.redAccent);
      }
    });

    socket.on('mcu-ack-received', (data) {
      if (!mounted) return;

      final String status = data is Map
          ? '${data['status'] ?? ''}'.toUpperCase()
          : data.toString().toUpperCase();

      setState(() {
        if (status == 'CHARGING') {
          isSystemRunning = true;
          currentRunningAction = 'CHARGE';

          consoleLogs.add(
            ConsoleLog(
              _getCurrentTime(),
              '✅ MCU xác nhận: ĐANG SẠC',
              Colors.greenAccent,
            ),
          );
        } else if (status == 'DISCHARGING') {
          isSystemRunning = true;
          currentRunningAction = 'DISCHARGE';

          consoleLogs.add(
            ConsoleLog(
              _getCurrentTime(),
              '✅ MCU xác nhận: ĐANG XẢ',
              Colors.orangeAccent,
            ),
          );
        }

        if (consoleLogs.length > 50) {
          consoleLogs.removeAt(0);
        }
      });
    });

    socket.on('mcu-status-idle', (_) {
      if (!mounted) return;

      setState(() {
        isSystemRunning = false;
        currentRunningAction = null;

        consoleLogs.add(
          ConsoleLog(
            _getCurrentTime(),
            '🛑 MCU báo đã DỪNG / IDLE / DONE',
            Colors.redAccent,
          ),
        );

        if (consoleLogs.length > 50) {
          consoleLogs.removeAt(0);
        }
      });
    });

    socket.on('mcu-physical-button', (data) {
      if (!mounted) return;

      _addLog('🔘 Tín hiệu vật lý từ MCU: $data', Colors.cyanAccent);
    });

    socket.on('server-time', (time) {
      if (mounted) setState(() => serverTime = time);
    });

    socket.on(
      "system-log",
      (msg) => _addLog("📢 HỆ THỐNG: $msg", Colors.amber),
    );

    socket.on(
      "hardware-ack",
      (msg) => _addLog("✅ MẠCH PHẢN HỒI: $msg", Colors.blueAccent),
    );

    socket.on('hardware-update', (payload) {
      if (!mounted) return;

      debugPrint('BMOS hardware-update: $payload');

      List<dynamic>? danhSachCell;
      int packId = 1; // Trước mắt test 1 khối thì mặc định là Khối 1

      if (payload is Map<String, dynamic>) {
        danhSachCell = payload['cells'];

        if (payload.containsKey('pack_id')) {
          final dynamic rawPackId = payload['pack_id'];
          packId = int.tryParse(rawPackId.toString()) ?? 1;
        }
      } else if (payload is List) {
        danhSachCell = payload;
      }

      if (danhSachCell == null) return;

      setState(() {
        for (var cellData in danhSachCell!) {
          if (cellData is Map<String, dynamic>) {
            final int cellId =
                int.tryParse(
                  '${cellData['cell_id'] ?? cellData['cellId'] ?? cellData['id'] ?? 0}',
                ) ??
                0;

            if (cellId >= 1 && cellId <= 16) {
              final Map<String, dynamic> newCellData = {
                'cell_id': cellId,
                'time': _getCurrentTime(),
                'voltage': cellData['voltage'],
                'current': cellData['current'],
                'temperature': cellData['temperature'],
                'noi_tro': cellData['noi_tro'],
                'dien_tro_tx': cellData['dien_tro_tx'],
                'bypass': cellData['bypass'],
                'cb_chu_dong': cellData['cb_chu_dong'],
                'cb_thu_dong': cellData['cb_thu_dong'],
                'cb_tinh': cellData['cb_tinh'],
                'cb_dien_ap': cellData['cb_dien_ap'],
              };

              // Cập nhật tab 1 khối
              singlePackCellsData[cellId - 1] = {
                ...singlePackCellsData[cellId - 1],
                ...newCellData,
              };

              // Đồng thời đổ vào Khối 1 hoặc packId tương ứng cho tab 7 khối
              if (packsData.containsKey(packId)) {
                packsData[packId]![cellId - 1] = {
                  ...packsData[packId]![cellId - 1],
                  ...newCellData,
                };
              }
            }
          }
        }
      });
    });

    socket.on('user_added', (_) => _fetchAccounts());
    socket.on('user_updated', (_) => _fetchAccounts());
    socket.on('user_deleted', (_) => _fetchAccounts());
  }

  // LOGIC ACCOUNT
  Future<void> _fetchAccounts() async {
    setState(() => isLoadingAccounts = true);
    try {
      final res = await http.get(
        Uri.parse('http://$SERVER_IP:$SOCKET_PORT/api/users'),
      );
      if (res.statusCode == 200)
        setState(() => accountList = jsonDecode(res.body));
    } catch (e) {}
    setState(() => isLoadingAccounts = false);
  }

  Future<void> _handleSaveUser() async {
    if (_userCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      _showMsg('Nhập Username/Password', Colors.orange);
      return;
    }
    Map<String, dynamic> bodyData = {
      'username': _userCtrl.text,
      'password': _passCtrl.text,
      'fullname': _nameCtrl.text,
      'role': _selectedRole,
      'description': _descCtrl.text,
      'address': _addrCtrl.text,
      'phone': _phoneCtrl.text,
      'mail': _mailCtrl.text,
    };
    String url = 'http://$SERVER_IP:$SOCKET_PORT/api/users';
    try {
      final res = _editId == null
          ? await http.post(
              Uri.parse(url),
              headers: {
                'Content-Type': 'application/json',
                'x-role': widget.userRole,
              },
              body: jsonEncode(bodyData),
            )
          : await http.put(
              Uri.parse('$url/$_editId'),
              headers: {
                'Content-Type': 'application/json',
                'x-role': widget.userRole,
              },
              body: jsonEncode(bodyData),
            );
      var data = jsonDecode(res.body);
      if (data['success'] == true) {
        _showMsg(data['msg'], Colors.green);
        _resetForm();
        _fetchAccounts();
      } else
        _showMsg(data['msg'], Colors.red);
    } catch (e) {
      _showMsg('Lỗi kết nối Server', Colors.red);
    }
  }

  Future<void> _deleteAccount(String id) async {
    try {
      final res = await http.delete(
        Uri.parse('http://$SERVER_IP:$SOCKET_PORT/api/users/$id'),
        headers: {'x-role': widget.userRole},
      );
      var data = jsonDecode(res.body);
      if (data['success'] == true) {
        _showMsg(data['msg'], Colors.green);
        _fetchAccounts();
      } else
        _showMsg(data['msg'], Colors.red);
    } catch (e) {}
  }

  void _startEdit(Map<String, dynamic> user) {
    setState(() {
      _editId = user['id'];
      _userCtrl.text = user['username'] ?? '';
      _passCtrl.text = user['password'] ?? '';
      _nameCtrl.text = user['fullname'] ?? '';
      _descCtrl.text = user['description'] ?? '';
      _addrCtrl.text = user['address'] ?? '';
      _phoneCtrl.text = user['phone'] ?? '';
      _mailCtrl.text = user['mail'] ?? '';
      if (_getAvailableRoles().contains(user['role']))
        _selectedRole = user['role'];
      else
        _setDefaultRole();
      _currentIndex = 1;
    });
  }

  void _resetForm() {
    setState(() {
      _editId = null;
      _userCtrl.clear();
      _passCtrl.clear();
      _nameCtrl.clear();
      _descCtrl.clear();
      _addrCtrl.clear();
      _phoneCtrl.clear();
      _mailCtrl.clear();
      _setDefaultRole();
      _currentIndex = 0;
    });
  }

  @override
  void dispose() {
    socket.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      AccountListTab(
        accountList: accountList,
        isLoading: isLoadingAccounts,
        myRank: myRank,
        onEdit: _startEdit,
        onDelete: _deleteAccount,
      ),
      AccountFormTab(
        editId: _editId,
        userCtrl: _userCtrl,
        passCtrl: _passCtrl,
        nameCtrl: _nameCtrl,
        descCtrl: _descCtrl,
        phoneCtrl: _phoneCtrl,
        mailCtrl: _mailCtrl,
        addrCtrl: _addrCtrl,
        selectedRole: _selectedRole,
        availableRoles: _getAvailableRoles(),
        onRoleChanged: (val) {
          if (val != null) setState(() => _selectedRole = val);
        },
        onSave: _handleSaveUser,
        onCancel: _resetForm,
      ),

      MonitorTab(isConnected: isConnected, packsData: packsData),

      SinglePackMonitorTab(
        isConnected: isConnected,
        cellsData: singlePackCellsData,
      ),

      ChargeDischargeTab(
        isSocketConnected: isConnected,
        isMcuConnected: isMcuConnected,
        isSystemRunning: isSystemRunning,
        currentRunningAction: currentRunningAction,
        mcuId: mcuId,
        consoleLogs: consoleLogs,
        onChargeManual: _startChargeManual,
        onDischargeManual: _startDischargeManual,
        onStop: _stopChargeDischarge,
        onChargeAuto: _startAutoCharge,
      ),

      ControlTab(
        isRelayOn: isRelayOn,
        consoleLogs: consoleLogs,
        onToggleRelay: _toggleRelay,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        title: const Text(
          'BMOS Admin',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
        ),
        actions: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 14,
                    color: Colors.white70,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    serverTime,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              showDialog(
                context: context,
                builder: (c) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: const Text('Đăng xuất?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Hủy'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[800],
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.pop(c);
                        _logout();
                      },
                      child: const Text('Đăng xuất'),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue[700],
        unselectedItemColor: Colors.grey[400],
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
        onTap: (index) {
          if (index == 0 && _editId != null)
            _resetForm();
          else
            setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.people_alt_outlined),
            activeIcon: Icon(Icons.people_alt),
            label: 'Tài khoản',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_document),
            activeIcon: Icon(Icons.edit_document),
            label: 'Thêm/Sửa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.speed_outlined),
            activeIcon: Icon(Icons.speed),
            label: 'Giám sát (7 khối)',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.battery_charging_full_outlined),
            activeIcon: Icon(Icons.battery_charging_full),
            label: 'Giám sát (1 khối)',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.terminal_outlined),
            activeIcon: Icon(Icons.terminal),
            label: 'Điều khiển',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.terminal_outlined),
            activeIcon: Icon(Icons.terminal),
            label: 'Điều khiển',
          ),
        ],
      ),
    );
  }
}
