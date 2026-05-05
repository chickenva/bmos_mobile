import 'package:flutter/material.dart';

class MonitorTab extends StatefulWidget {
  final bool isConnected;
  final Map<int, List<Map<String, dynamic>>> packsData;

  const MonitorTab({
    Key? key,
    required this.isConnected,
    required this.packsData,
  }) : super(key: key);

  @override
  State<MonitorTab> createState() => _MonitorTabState();
}

class _MonitorTabState extends State<MonitorTab> {
  int selectedPack = 1;

  // Dịch chuẩn logic updateCellUI (Màu xanh cho BẬT, xám cho TẮT)
  Widget _buildStatusCell(dynamic value) {
    if (value == null)
      return const Center(
        child: Text('--', style: TextStyle(color: Colors.grey)),
      );

    bool isTurnOn = (value == 1 || value == true || value == "ON");
    bool isTurnOff = (value == 0 || value == false || value == "OFF");

    if (!isTurnOn && !isTurnOff) return Center(child: Text('$value'));

    Color bgColor = isTurnOn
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
          isTurnOn ? "BẬT" : "TẮT",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Cột text thường, có thêm Đơn vị (V, A, °C...)
  Widget _buildTextCell(dynamic value) {
    if (value == null)
      return const Text('--', style: TextStyle(color: Colors.grey));
    return Text('$value', style: const TextStyle(fontSize: 13));
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> currentCells =
        widget.packsData[selectedPack] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // THANH TRẠNG THÁI (Chỉ hiện khi mất kết nối)
        if (!widget.isConnected)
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

        // THANH CHỌN KHỐI (1 ĐẾN 7)
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
          ),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            itemCount: 7,
            itemBuilder: (context, index) {
              int packId = index + 1;
              bool isSelected = selectedPack == packId;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(
                    'Khối $packId',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isSelected ? Colors.white : Colors.blueGrey,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: Colors.blue[700],
                  backgroundColor: Colors.grey[100],
                  onSelected: (bool selected) {
                    if (selected) setState(() => selectedPack = packId);
                  },
                ),
              );
            },
          ),
        ),

        // TIÊU ĐỀ BẢNG GIÁM SÁT
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Icon(Icons.bolt, color: Colors.orange[700], size: 24),
              const SizedBox(width: 8),
              Text(
                'Giám Sát Trạm Pin BMS4CAR (Trạng Thái 16 Cell)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900],
                ),
              ),
            ],
          ),
        ),

        // BẢNG DỮ LIỆU CHUẨN DESKTOP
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
                  // ĐỊNH NGHĨA 12 CỘT Y HỆT WEB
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
                  // NẠP 16 DÒNG DỮ LIỆU
                  rows: currentCells.map((cell) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            '${cell['time']}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        // Chữ Cell màu xanh biển đậm
                        DataCell(
                          Text(
                            'Cell ${cell['cell_id']}',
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
