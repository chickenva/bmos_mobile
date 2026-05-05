// lib/screens/admin/account_list_tab.dart

import 'package:flutter/material.dart';

class AccountListTab extends StatelessWidget {
  final List<dynamic> accountList;
  final bool isLoading;
  final int myRank;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String) onDelete;

  const AccountListTab({
    Key? key,
    required this.accountList,
    required this.isLoading,
    required this.myRank,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  Color _getRoleColor(String role) {
    if (role == 'admin') return Colors.red[700]!;
    if (role == 'admin1') return Colors.orange[700]!;
    if (role == 'admin2') return Colors.amber[600]!;
    if (role == 'monitor1') return Colors.teal[600]!;
    return Colors.blueGrey[600]!;
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.blueGrey[400]),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (accountList.isEmpty)
      return const Center(
        child: Text("Không có dữ liệu", style: TextStyle(color: Colors.grey)),
      );

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: accountList.length,
      itemBuilder: (context, index) {
        var u = accountList[index];
        bool canEdit =
            (u['role'] != 'admin' &&
            myRank <
                (u['role'] == 'admin'
                    ? 1
                    : (u['role'] == 'admin1'
                          ? 2
                          : (u['role'] == 'admin2'
                                ? 3
                                : (u['role'] == 'monitor1' ? 4 : 5)))));

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ExpansionTile(
            shape: const Border(),
            leading: CircleAvatar(
              radius: 22,
              backgroundColor: _getRoleColor(u['role']).withOpacity(0.15),
              child: Text(
                u['role'].toString().substring(0, 1).toUpperCase(),
                style: TextStyle(
                  color: _getRoleColor(u['role']),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            title: Text(
              '${u['username']}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            subtitle: Text(
              u['fullname'] != "" ? u['fullname'] : "No Name",
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _getRoleColor(u['role']).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                u['role'].toUpperCase(),
                style: TextStyle(
                  color: _getRoleColor(u['role']),
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.tag, 'ID:', u['id']),
                    _buildInfoRow(Icons.phone, 'SĐT:', u['phone'] ?? '---'),
                    _buildInfoRow(Icons.email, 'Email:', u['mail'] ?? '---'),
                    _buildInfoRow(
                      Icons.location_on,
                      'Địa chỉ:',
                      u['address'] ?? '---',
                    ),
                    _buildInfoRow(
                      Icons.info_outline,
                      'Mô tả:',
                      u['description'] ?? '---',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: canEdit
                          ? [
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.blue[700],
                                  side: BorderSide(color: Colors.blue[200]!),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: const Icon(Icons.edit, size: 18),
                                label: const Text('Sửa'),
                                onPressed: () => onEdit(u),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red[50],
                                  foregroundColor: Colors.red[700],
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: const Icon(Icons.delete, size: 18),
                                label: const Text('Xóa'),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      title: const Text('Xác nhận xóa'),
                                      content: Text(
                                        'Xóa user "${u['username']}"?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(c),
                                          child: Text(
                                            'Hủy',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.redAccent,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () {
                                            Navigator.pop(c);
                                            onDelete(u['id']);
                                          },
                                          child: const Text('Xóa ngay'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ]
                          : [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.lock_outline,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      "Khóa (Không đủ quyền)",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
