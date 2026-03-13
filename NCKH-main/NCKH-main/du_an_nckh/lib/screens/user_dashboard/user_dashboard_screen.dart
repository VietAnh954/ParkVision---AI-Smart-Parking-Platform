import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:du_an_nckh/config.dart';

class UserDashboardScreen extends StatefulWidget {
  final String accessToken;

  const UserDashboardScreen({super.key, required this.accessToken});

  @override
  _UserDashboardScreenState createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.endpoint}/user/dashboard'),
        headers: <String, String>{
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
        if (responseBody['data'] != null && responseBody['data']['data'] != null) {
          setState(() {
            _dashboardData = responseBody['data']['data'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to parse dashboard data.')),
            );
          }
        }
      } else {
        setState(() {
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text('Failed to load dashboard data: ${response.body}')),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An error occurred: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Dashboard'),
        backgroundColor: Colors.blueAccent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _dashboardData == null
              ? const Center(child: Text('Failed to load data.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_dashboardData!['userInfo'] != null)
                        _buildUserInfoCard(_dashboardData!['userInfo']),
                      const SizedBox(height: 16),
                      if (_dashboardData!['vehicles'] != null)
                        _buildVehiclesCard(_dashboardData!['vehicles']),
                      const SizedBox(height: 16),
                      if (_dashboardData!['dangKyThangs'] != null)
                        _buildMonthlyRegistrationsCard(
                            _dashboardData!['dangKyThangs']),
                      const SizedBox(height: 16),
                      if (_dashboardData!['summary'] != null)
                        _buildSummaryCard(_dashboardData!['summary']),
                    ],
                  ),
                ),
    );
  }

  Widget _buildUserInfoCard(Map<String, dynamic> userInfo) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'User Info',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildDataRow('Name', userInfo['name']?.toString() ?? 'N/A'),
            _buildDataRow('Email', userInfo['email']?.toString() ?? 'N/A'),
            _buildDataRow('CCCD', userInfo['cccd']?.toString() ?? 'N/A'),
            _buildDataRow('Phone', userInfo['sdt']?.toString() ?? 'N/A'),
            _buildDataRow('Address', userInfo['diaChi']?.toString() ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildVehiclesCard(List<dynamic> vehicles) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Vehicles',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...vehicles.asMap().entries.map((entry) {
              int idx = entry.key;
              var vehicle = entry.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDataRow(
                      'License Plate', vehicle['bienSoXe']?.toString() ?? 'N/A'),
                  _buildDataRow(
                      'Vehicle Name', vehicle['tenXe']?.toString() ?? 'N/A'),
                  _buildDataRow('Vehicle Type',
                      vehicle['tenLoaiXe']?.toString() ?? 'N/A'),
                  _buildDataRow('Active Registration',
                      vehicle['hasActiveDangKy']?.toString() ?? 'N/A'),
                  _buildDataRow(
                      'Expiry Date', vehicle['dangKyExpiry']?.toString() ?? 'N/A'),
                  if (idx < vehicles.length - 1) const Divider(height: 20),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyRegistrationsCard(List<dynamic> registrations) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monthly Registrations',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...registrations.asMap().entries.map((entry) {
              int idx = entry.key;
              var reg = entry.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDataRow(
                      'License Plate', reg['bienSoXe']?.toString() ?? 'N/A'),
                  _buildDataRow('Months', reg['soThang']?.toString() ?? 'N/A'),
                  _buildDataRow('Amount Paid',
                      reg['soTienThanhToan']?.toString() ?? 'N/A'),
                  _buildDataRow(
                      'Start Date', reg['thoiGianBatDau']?.toString() ?? 'N/A'),
                  _buildDataRow(
                      'End Date', reg['thoiGianHetHan']?.toString() ?? 'N/A'),
                  _buildDataRow('Status', reg['trangThai']?.toString() ?? 'N/A'),
                  if (idx < registrations.length - 1) const Divider(height: 20),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(Map<String, dynamic> summary) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Summary',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildDataRow('Total Vehicles',
                summary['totalVehicles']?.toString() ?? 'N/A'),
            _buildDataRow('Active Registrations',
                summary['activeRegistrations']?.toString() ?? 'N/A'),
            _buildDataRow('Expired Registrations',
                summary['expiredRegistrations']?.toString() ?? 'N/A'),
            _buildDataRow('Total Amount Paid',
                summary['totalAmountPaid']?.toString() ?? 'N/A'),
            _buildDataRow('Next Expiry Date',
                summary['nextExpiryDate']?.toString() ?? 'N/A'),
            _buildDataRow('Next Expiry Vehicle',
                summary['nextExpiryVehicle']?.toString() ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$key: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}