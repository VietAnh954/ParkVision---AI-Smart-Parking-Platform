import 'dart:convert';
import 'package:du_an_nckh/screens/monthly_registration/monthly_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:du_an_nckh/config.dart';

class MonthlyListScreen extends StatefulWidget {
  final String accessToken;

  const MonthlyListScreen({super.key, required this.accessToken});

  @override
  State<MonthlyListScreen> createState() => _MonthlyListScreenState();
}

class _MonthlyListScreenState extends State<MonthlyListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _registrations = [];
  List<dynamic> _searchResults = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchRegistrations();
    _searchController.addListener(() {
      _searchByPlate(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchRegistrations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.endpoint}/dang-ky-thang'),
        headers: <String, String>{
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(utf8.decode(response.bodyBytes));
        setState(() {
          _registrations = responseData['data'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Tải danh sách thất bại: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Đã xảy ra lỗi: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _searchByPlate(String plate) async {
    if (plate.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.endpoint}/dang-ky-thang/bien-so-xe/$plate'),
        headers: <String, String>{
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(utf8.decode(response.bodyBytes));
        setState(() {
          _searchResults = responseData['data'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _searchResults = [];
          _errorMessage = 'Không tìm thấy đăng ký cho biển số: $plate';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Đã xảy ra lỗi khi tìm kiếm: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _updatePaymentStatus(int registrationId) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.endpoint}/dang-ky-thang/$registrationId/payment'),
        headers: <String, String>{
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        _fetchRegistrations(); // Refresh the list
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật thanh toán thành công')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cập nhật thanh toán thất bại: ${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã xảy ra lỗi: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayList = _searchController.text.isEmpty && _searchResults.isEmpty
        ? _registrations
        : _searchResults;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách đăng kí tháng'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Tìm kiếm theo biển số xe',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (value) => _searchByPlate(value),
            ),
          ),
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_errorMessage != null)
            Expanded(child: Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red, fontSize: 16))))
          else
            Expanded(
              child: ListView.builder(
                itemCount: displayList.length,
                itemBuilder: (context, index) {
                  final item = displayList[index];
                  final paymentStatus = item['trangThaiThanhToan'];
                  final isPending = paymentStatus == 'PENDING';
                  final isExpired = item['expired'] ?? false;

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    child: ListTile(
                      title: Text(item['bienSoXe'] ?? 'N/A'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isExpired ? Colors.red : Colors.blue,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isExpired ? 'EXPIRED' : 'ACTIVE',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: isPending
                                ? () => _updatePaymentStatus(item['id'])
                                : null,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: isPending ? Colors.orange : Colors.green,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                paymentStatus ?? 'N/A',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MonthlyDetailScreen(
                              accessToken: widget.accessToken,
                              registrationDetails: item,
                            ),
                          ),
                        ).then((_) => _fetchRegistrations());
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}