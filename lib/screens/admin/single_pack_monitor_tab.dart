import 'package:flutter/material.dart';

class SinglePackMonitorTab extends StatelessWidget {
  final bool isConnected;
  final List<Map<String, dynamic>> cellsData;

  const SinglePackMonitorTab({
    Key? key,
    required this.isConnected,
    required this.cellsData,
  }) : super(key: key);

  Widget _buildStatusCell(dynamic value) {
    if (value == null) {
      return const Center(
        child: Text('--', style: TextStyle(color: Colors.grey)),
      );
    }

    final bool isTurnOn = value == 1 || value == true || value == 'ON';
    final bool isTurnOff = value == 0 || value == false || value == 'OFF';

    if (!isTurnOn && !isTurnOff) {
      return Center(child: Text('$value'));
    }

    final Color bgColor = isTurnOn
        ? const Color(0xFF2ecc71)
        : const Color(0xFFbdc3c7);

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          isTurnOn ? 'BẬT' : 'TẮT',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildTextCell(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return const Text('--', style: TextStyle(color: Colors.grey));
    }

    return Text('$value', style: const TextStyle(fontSize: 13));
  }

  List<Map<String, dynamic>> _default16Cells() {
    return List.generate(16, (index) {
      return {
        'time': '--:--:--',
        'cell_id': index + 1,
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
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentCells = cellsData.isNotEmpty ? cellsData : _default16Cells();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isConnected)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: Colors.red[600],
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi_off, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Text(
                  'Mất kết nối với Server BMOS!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                Icons.battery_charging_full,
                color: Colors.green[700],
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Giám Sát 1 Khối Pin BMS4CAR (16 Cell)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[900],
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: Container(
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
                  columnSpacing: 26,
                  horizontalMargin: 16,
                  dataRowMinHeight: 45,
                  dataRowMaxHeight: 45,
                  border: TableBorder(
                    horizontalInside: BorderSide(
                      color: Colors.grey[200]!,
                      width: 1,
                    ),
                  ),
                  columns: const [
                    DataColumn(
                      label: Text(
                        'THỜI GIAN',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'CELL PIN',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'ĐIỆN ÁP (V)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'DÒNG ĐIỆN (A)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'NHIỆT ĐỘ (°C)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'NỘI TRỞ (mΩ)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'ĐIỆN TRỞ TX (mΩ)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'BY-PASS',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'CB CHỦ ĐỘNG',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'CB THỤ ĐỘNG',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'CB TĨNH',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'CB ĐIỆN ÁP',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                  rows: currentCells.map((cell) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            '${cell['time'] ?? '--:--:--'}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            'Cell ${cell['cell_id'] ?? '--'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2980b9),
                            ),
                          ),
                        ),
                        DataCell(_buildTextCell(cell['voltage'])),
                        DataCell(_buildTextCell(cell['current'])),
                        DataCell(_buildTextCell(cell['temperature'])),
                        DataCell(_buildTextCell(cell['noi_tro'])),
                        DataCell(_buildTextCell(cell['dien_tro_tx'])),
                        DataCell(_buildStatusCell(cell['bypass'])),
                        DataCell(_buildStatusCell(cell['cb_chu_dong'])),
                        DataCell(_buildStatusCell(cell['cb_thu_dong'])),
                        DataCell(_buildStatusCell(cell['cb_tinh'])),
                        DataCell(_buildStatusCell(cell['cb_dien_ap'])),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
