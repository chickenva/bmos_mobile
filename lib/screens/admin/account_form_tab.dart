// lib/screens/admin/account_form_tab.dart

import 'package:flutter/material.dart';

class AccountFormTab extends StatelessWidget {
  final String? editId;
  final TextEditingController userCtrl,
      passCtrl,
      nameCtrl,
      descCtrl,
      phoneCtrl,
      mailCtrl,
      addrCtrl;
  final String? selectedRole;
  final List<String> availableRoles;
  final Function(String?) onRoleChanged;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const AccountFormTab({
    Key? key,
    this.editId,
    required this.userCtrl,
    required this.passCtrl,
    required this.nameCtrl,
    required this.descCtrl,
    required this.phoneCtrl,
    required this.mailCtrl,
    required this.addrCtrl,
    required this.selectedRole,
    required this.availableRoles,
    required this.onRoleChanged,
    required this.onSave,
    required this.onCancel,
  }) : super(key: key);

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.blueGrey[400]),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.blue[400]!, width: 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = editId != null;
    if (availableRoles.isEmpty)
      return const Center(
        child: Text(
          "Tài khoản không có quyền cấp Role.",
          style: TextStyle(color: Colors.grey),
        ),
      );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isEdit ? "Sửa: ${userCtrl.text}" : "Thêm Mới",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.blue[800],
                    ),
                  ),
                ),
                if (isEdit)
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        color: Colors.red[400],
                        size: 20,
                      ),
                    ),
                    onPressed: onCancel,
                    tooltip: "Hủy sửa",
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    userCtrl,
                    'Tên đăng nhập *',
                    Icons.person_outline,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    passCtrl,
                    'Mật khẩu *',
                    Icons.lock_outline,
                    isPassword: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTextField(nameCtrl, 'Họ và tên', Icons.badge_outlined),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedRole,
              decoration: InputDecoration(
                labelText: 'Vai trò *',
                prefixIcon: const Icon(Icons.admin_panel_settings_outlined),
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              items: availableRoles
                  .map(
                    (r) => DropdownMenuItem(
                      value: r,
                      child: Text(
                        r.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onRoleChanged,
            ),
            const SizedBox(height: 16),
            _buildTextField(descCtrl, 'Mô tả', Icons.description_outlined),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    phoneCtrl,
                    'Số điện thoại',
                    Icons.phone_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    mailCtrl,
                    'Email',
                    Icons.email_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTextField(addrCtrl, 'Địa chỉ', Icons.location_on_outlined),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isEdit ? Colors.orange[600] : Colors.blue[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 2,
              ),
              icon: Icon(isEdit ? Icons.save_as : Icons.person_add_alt_1),
              label: Text(
                isEdit ? 'LƯU THAY ĐỔI' : 'TẠO TÀI KHOẢN',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: onSave,
            ),
          ],
        ),
      ),
    );
  }
}
