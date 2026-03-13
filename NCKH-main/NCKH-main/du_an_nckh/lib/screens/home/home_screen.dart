import 'package:du_an_nckh/screens/login/login_screen.dart';
import 'package:du_an_nckh/screens/monthly_registration/monthly_list_screen.dart';
import 'package:du_an_nckh/screens/monthly_registration/monthly_registration_screen.dart';
import 'package:du_an_nckh/screens/scan/scan_in_screen.dart';
import 'package:du_an_nckh/screens/scan/scan_out_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:du_an_nckh/config.dart';

class HomeScreen extends StatelessWidget {
  final String accessToken;
  const HomeScreen({super.key, required this.accessToken});

  Future<void> _logout(BuildContext context) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.endpoint}/logout'),
        headers: <String, String>{
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (Route<dynamic> route) => false,
        );
      } else {
        String errorMessage = 'Logout failed: ${response.reasonPhrase} (Code: ${response.statusCode})';
        if (response.body.isNotEmpty) {
          errorMessage += '\nResponse: ${response.body}';
        }
        if (ScaffoldMessenger.of(context).mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage)),
          );
        }
      }
    } catch (e) {
      if (ScaffoldMessenger.of(context).mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An error occurred during logout: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang chủ'),
        backgroundColor: Colors.blueAccent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              // Navigate to Profile Screen
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Container(
        color: const Color(0xFFE0F7FA),
        child: GridView.count(
          crossAxisCount: 2,
          padding: const EdgeInsets.all(16.0),
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          children: <Widget>[
            _buildGridItem(context, Icons.qr_code_scanner, 'Quét xe vào', () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        ScanInScreen(accessToken: accessToken)),
              );
            }),
            _buildGridItem(
                context, Icons.qr_code_scanner_outlined, 'Quét xe ra', () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        ScanOutScreen(accessToken: accessToken)),
              );
            }),
            _buildGridItem(context, Icons.app_registration, 'Đăng kí tháng', () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        MonthlyRegistrationScreen(accessToken: accessToken)),
              );
            }),
            _buildGridItem(context, Icons.list_alt, 'DS Đăng kí tháng', () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        MonthlyListScreen(accessToken: accessToken)),
              );
            }),
            _buildGridItem(context, Icons.bar_chart, 'Báo cáo', () {
              // Navigate to Report Screen
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 50, color: Colors.blueAccent),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}