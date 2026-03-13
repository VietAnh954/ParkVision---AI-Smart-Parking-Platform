import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:du_an_nckh/config.dart';

class MonthlyDetailScreen extends StatefulWidget {
  final Map<String, dynamic> registrationDetails;
  final String accessToken;

  const MonthlyDetailScreen({
    super.key,
    required this.registrationDetails,
    required this.accessToken,
  });

  @override
  State<MonthlyDetailScreen> createState() => _MonthlyDetailScreenState();
}

class _MonthlyDetailScreenState extends State<MonthlyDetailScreen> {
  late Map<String, dynamic> _registrationDetails;

  @override
  void initState() {
    super.initState();
    _registrationDetails = widget.registrationDetails;
  }

  Future<void> _extendRegistration() async {
    final monthsController = TextEditingController();
    final registrationId = _registrationDetails['id'];

    if (registrationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tìm thấy ID đăng ký.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gia hạn đăng ký'),
        content: TextField(
          controller: monthsController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Nhập số tháng cần gia hạn',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final months = int.tryParse(monthsController.text);
              if (months == null || months <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Vui lòng nhập một số tháng hợp lệ.')),
                );
                return;
              }

              try {
                final response = await http.post(
                  Uri.parse(
                      '${ApiConfig.endpoint}/dang-ky-thang/$registrationId/extend'),
                  headers: <String, String>{
                    'Authorization': 'Bearer ${widget.accessToken}',
                    'Content-Type': 'application/json; charset=UTF-8',
                  },
                  body: jsonEncode({
                    'newMonths': months,
                    'maNhanVien': 'NV001' // Cần thay thế bằng mã nhân viên thực tế
                  }),
                );

                if (response.statusCode == 201) {
                  final responseData = jsonDecode(utf8.decode(response.bodyBytes));
                  setState(() {
                    _registrationDetails = responseData['data'];
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Gia hạn thành công!')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gia hạn thất bại: ${response.statusCode}'),
                    ),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Đã xảy ra lỗi: $e')),
                );
              }
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chi tiết đăng ký: ${_registrationDetails['bienSoXe']}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: <Widget>[
            _buildDetailRow('Biển số xe', _registrationDetails['bienSoXe'] ?? 'N/A'),
            _buildDetailRow('Tên xe', _registrationDetails['vehicle']?['tenXe'] ?? 'N/A'),
            _buildDetailRow('Loại xe', _registrationDetails['loaiXe']?['tenLoaiXe'] ?? 'N/A'),
            _buildDetailRow('Trạng thái', _registrationDetails['trangThai'] ?? 'N/A'),
            _buildDetailRow('Trạng thái thanh toán', _registrationDetails['trangThaiThanhToan'] ?? 'N/A'),
            _buildDetailRow('Ngày bắt đầu', _registrationDetails['thoiGianBatDau'] ?? 'N/A'),
            _buildDetailRow('Ngày hết hạn', _registrationDetails['thoiGianHetHan'] ?? 'N/A'),
            _buildDetailRow('Số tháng đăng ký', _registrationDetails['soThang']?.toString() ?? 'N/A'),
            _buildDetailRow('Số tiền', _registrationDetails['soTienThanhToan']?.toString() ?? 'N/A'),
            _buildDetailRow('Nhân viên tạo', _registrationDetails['nhanVienTao']?['hoTen'] ?? 'N/A'),
            _buildDetailRow('Chủ xe', _registrationDetails['vehicle']?['owner']?['name'] ?? 'N/A'),
            _buildDetailRow('CCCD', _registrationDetails['cccd'] ?? 'N/A'),
            _buildDetailRow('Số cavet', _registrationDetails['soCavet'] ?? 'N/A'),
            _buildDetailRow('Địa chỉ', _registrationDetails['diaChi'] ?? 'N/A'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _extendRegistration,
              child: const Text('Gia hạn'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$title: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}