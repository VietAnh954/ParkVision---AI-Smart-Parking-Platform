import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:du_an_nckh/config.dart';

class MonthlyRegistrationScreen extends StatefulWidget {
  final String accessToken;

  const MonthlyRegistrationScreen({super.key, required this.accessToken});

  @override
  _MonthlyRegistrationScreenState createState() =>
      _MonthlyRegistrationScreenState();
}

class _MonthlyRegistrationScreenState extends State<MonthlyRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bienSoXeController = TextEditingController();
  final _tenXeController = TextEditingController();
  final _cccdController = TextEditingController();
  final _soCavetController = TextEditingController();
  final _diaChiController = TextEditingController();
  final _emailController = TextEditingController();
  final _soDienThoaiController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedVehicleType = 'LX001';
  int _selectedMonths = 1;
  bool _enableFaceRecognition = false;
  String? _faceImageBase64;
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  int _cameraIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    _cameras = await availableCameras();
    if (_cameras != null && _cameras!.isNotEmpty) {
      _cameraController = CameraController(_cameras![_cameraIndex], ResolutionPreset.high);
      await _cameraController!.initialize();
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras != null && _cameras!.length > 1) {
      _cameraIndex = (_cameraIndex + 1) % _cameras!.length;
      _cameraController = CameraController(_cameras![_cameraIndex], ResolutionPreset.high);
      await _cameraController!.initialize();
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _captureFace() async {
    if (_cameraController != null && _cameraController!.value.isInitialized) {
      try {
        final XFile imageFile = await _cameraController!.takePicture();
        final bytes = await imageFile.readAsBytes();
        setState(() {
          _faceImageBase64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi chụp ảnh: $e')),
        );
      }
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (_enableFaceRecognition && _faceImageBase64 == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng chụp ảnh khuôn mặt')),
        );
        return;
      }

      try {
        final Uri uri = _enableFaceRecognition
            ? Uri.parse('${ApiConfig.endpoint}/dang-ky-thang/with-face')
            : Uri.parse('${ApiConfig.endpoint}/dang-ky-thang');

        final Map<String, dynamic> body = {
          'bienSoXe': _bienSoXeController.text,
          'tenXe': _tenXeController.text,
          'maNhanVien': 'NV001',
          'maLoaiXe': _selectedVehicleType,
          'soThang': _selectedMonths,
          'cccd': _cccdController.text,
          'soCavet': _soCavetController.text,
          'diaChi': _diaChiController.text,
          'email': _emailController.text,
          'soDienThoai': _soDienThoaiController.text,
          'password': _passwordController.text,
          'enableFaceRecognition': _enableFaceRecognition,
        };

        if (_enableFaceRecognition) {
          body['faceImageBase64'] = _faceImageBase64!;
        }

        final response = await http.post(
          uri,
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'Authorization': 'Bearer ${widget.accessToken}',
          },
          body: jsonEncode(body),
        );

        if (response.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đăng ký thành công')),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi: ${response.body}')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi kết nối: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng kiểm tra lại thông tin đã nhập')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đăng ký tháng'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _bienSoXeController,
                decoration: const InputDecoration(labelText: 'Biển số xe'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập biển số xe';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _tenXeController,
                decoration: const InputDecoration(labelText: 'Tên xe'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập tên xe';
                  }
                  return null;
                },
              ),
              DropdownButtonFormField<String>(
                value: _selectedVehicleType,
                decoration: const InputDecoration(labelText: 'Loại xe'),
                items: const [
                  DropdownMenuItem(
                    value: 'LX001',
                    child: Text('Xe máy'),
                  ),
                  DropdownMenuItem(
                    value: 'LX002',
                    child: Text('Ô tô'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedVehicleType = value!;
                  });
                },
              ),
              DropdownButtonFormField<int>(
                value: _selectedMonths,
                decoration: const InputDecoration(labelText: 'Số tháng đăng ký'),
                items: List.generate(12, (index) {
                  return DropdownMenuItem(
                    value: index + 1,
                    child: Text('${index + 1} tháng'),
                  );
                }),
                onChanged: (value) {
                  setState(() {
                    _selectedMonths = value!;
                  });
                },
              ),
              TextFormField(
                controller: _cccdController,
                decoration: const InputDecoration(labelText: 'CCCD'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập CCCD';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _soCavetController,
                decoration: const InputDecoration(labelText: 'Số cà vẹt'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số cà vẹt';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _diaChiController,
                decoration: const InputDecoration(labelText: 'Địa chỉ'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập địa chỉ';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập email';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _soDienThoaiController,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số điện thoại';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                title: const Text('Bật nhận diện khuôn mặt'),
                value: _enableFaceRecognition,
                onChanged: (bool value) {
                  setState(() {
                    _enableFaceRecognition = value;
                  });
                },
              ),
              if (_enableFaceRecognition)
                Column(
                  children: [
                    const SizedBox(height: 20),
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        SizedBox(
                          height: 300,
                          width: double.infinity,
                          child: (_cameraController != null &&
                                  _cameraController!.value.isInitialized)
                              ? CameraPreview(_cameraController!)
                              : Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                  ),
                                  child: const Center(
                                      child: Text('Đang tải camera...')),
                                ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ElevatedButton(
                            onPressed: _switchCamera,
                            child: const Icon(Icons.switch_camera),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _captureFace,
                      child: const Text('Chụp ảnh'),
                    ),
                    if (_faceImageBase64 != null)
                      const Text('Đã chụp ảnh khuôn mặt'),
                  ],
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Đăng ký'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}