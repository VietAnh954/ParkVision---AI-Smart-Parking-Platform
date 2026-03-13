import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:du_an_nckh/config.dart';

class ScanInScreen extends StatefulWidget {
  final String accessToken;
  const ScanInScreen({super.key, required this.accessToken});

  @override
  State<ScanInScreen> createState() => _ScanInScreenState();
}

class _ScanInScreenState extends State<ScanInScreen> {
  late TextRecognizer _textRecognizer;
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  final TextEditingController _plateController = TextEditingController();
  String? _entryTime;
  bool _isProcessing = false;
  String _selectedVehicleType = 'LX001'; // Default to Xe máy
  bool _isPlateScanned = false;
  String? _faceImageBase64;
  int _cameraIndex = 0;

  @override
  void initState() {
    super.initState();
    _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    _initializeCamera();
  }

  void _refreshScreen() {
    setState(() {
      _plateController.clear();
      _entryTime = null;
      _selectedVehicleType = 'LX001';
      _isPlateScanned = false;
      _faceImageBase64 = null;
    });
    if (_cameraController != null && !_cameraController!.value.isStreamingImages) {
      _cameraController!.startImageStream((CameraImage image) {
        if (!_isProcessing) {
          _isProcessing = true;
          _processCameraImage(image);
        }
      });
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras != null && _cameras!.length > 1) {
      _cameraIndex = (_cameraIndex + 1) % _cameras!.length;
      _cameraController = CameraController(_cameras![_cameraIndex], ResolutionPreset.high);
      await _cameraController!.initialize();
      if (mounted) {
        setState(() {});
        _cameraController!.startImageStream((CameraImage image) {
          if (!_isProcessing) {
            _isProcessing = true;
            if (!_isPlateScanned) {
              _processCameraImage(image);
            }
          }
        });
      }
    }
  }

  Future<void> _continueToFaceScan() async {
    if (_plateController.text.isNotEmpty) {
      setState(() {
        _isPlateScanned = true;
      });
      _cameraController?.stopImageStream();
      // Restart camera for face detection
      _cameraController = CameraController(_cameras![_cameraIndex], ResolutionPreset.high);
      await _cameraController!.initialize();
      if (mounted) {
        setState(() {});
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Biển số xe không được để trống')),
      );
    }
  }

  Future<void> _captureFace() async {
    if (_cameraController != null && _cameraController!.value.isInitialized) {
      final XFile imageFile = await _cameraController!.takePicture();
      final bytes = await imageFile.readAsBytes();
      setState(() {
        _faceImageBase64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      });
    }
  }

  Future<void> _confirmEntry() async {
    if (_plateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Biển số xe không được để trống')),
      );
      return;
    }

    if (_isPlateScanned && _faceImageBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chụp ảnh khuôn mặt')),
      );
      return;
    }

    String maBaiDo = _selectedVehicleType == 'LX001' ? 'P001' : 'P002';

    final Uri uri = _isPlateScanned
        ? Uri.parse('${ApiConfig.endpoint}/parking-transactions/direct-entry-with-face')
        : Uri.parse('${ApiConfig.endpoint}/parking-transactions/direct-entry');

    final Map<String, String> body = {
      'bienSoXe': _plateController.text,
      'maBaiDo': maBaiDo,
      'maLoaiXe': _selectedVehicleType,
      'ghiChu': 'Scan từ camera',
    };

    if (_isPlateScanned) {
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
        const SnackBar(content: Text('Xác nhận thành công')),
      );
      _refreshScreen();
    } else {
      final responseBody = jsonDecode(response.body);
      if (response.statusCode == 400 &&
          responseBody['message'] == 'Vehicle is already in the parking lot') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Xe đã có trong bãi')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: ${response.body}')),
        );
      }
    }
  }

  Future<void> _initializeCamera() async {
    _cameras = await availableCameras();
    if (_cameras != null && _cameras!.isNotEmpty) {
      _cameraController = CameraController(_cameras![_cameraIndex], ResolutionPreset.high);
      await _cameraController!.initialize();
      if (mounted) {
        setState(() {});
        _cameraController!.startImageStream((CameraImage image) {
          if (!_isProcessing) {
            _isProcessing = true;
            if (!_isPlateScanned) {
              _processCameraImage(image);
            }
          }
        });
      }
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    final inputImage = _inputImageFromCameraImage(image);

    final RecognizedText recognizedText =
        await _textRecognizer.processImage(inputImage);

    final RegExp plateRegExp = RegExp(
      r'([0-9]{2}[- ]?[A-Z][A-Z0-9]?)\s*([0-9]{4,5})',
      caseSensitive: false,
      multiLine: true,
    );

    final Match? match =
        plateRegExp.firstMatch(recognizedText.text.replaceAll('\n', ' '));

    if (match != null) {
      String part1 = match.group(1) ?? '';
      String part2 = match.group(2) ?? '';

      String formattedPlate = '${part1.replaceAll(RegExp(r'[- ]'), '')} $part2';

      if (mounted) {
        setState(() {
          _plateController.text = formattedPlate;
          _entryTime = DateTime.now().toIso8601String().substring(11, 19);
        });
        _cameraController?.stopImageStream();
      }
    } else {
      final RegExp singleLineRegExp = RegExp(
          r'([0-9]{2}[- ]?[A-Z]{1}[A-Z0-9]{0,1}[- ]?[0-9]{3,5}\.?[0-9]{0,2})');
      final Match? singleLineMatch =
          singleLineRegExp.firstMatch(recognizedText.text.replaceAll('\n', ' '));
      if (singleLineMatch != null) {
        if (mounted) {
          setState(() {
            _plateController.text = singleLineMatch.group(0)!;
            _entryTime = DateTime.now().toIso8601String().substring(11, 19);
          });
          _cameraController?.stopImageStream();
        }
      }
    }

    _isProcessing = false;
  }

  InputImage _inputImageFromCameraImage(CameraImage image) {
    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final Size imageSize = Size(image.width.toDouble(), image.height.toDouble());

    final InputImageRotation imageRotation =
        InputImageRotationValue.fromRawValue(_cameras![0].sensorOrientation) ??
            InputImageRotation.rotation0deg;

    final InputImageFormat inputImageFormat =
        InputImageFormatValue.fromRawValue(image.format.raw) ??
            InputImageFormat.nv21;

    final inputImageData = InputImageMetadata(
      size: imageSize,
      rotation: imageRotation,
      format: inputImageFormat,
      bytesPerRow: image.planes[0].bytesPerRow,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: inputImageData);
  }

  @override
  void dispose() {
    _isProcessing = true;
    _cameraController?.stopImageStream();
    _textRecognizer.close();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quét xe vào'),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedVehicleType = 'LX001';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _selectedVehicleType == 'LX001' ? Colors.blueAccent : Colors.grey,
                        ),
                        child: const Text('Xe máy'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedVehicleType = 'LX002';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _selectedVehicleType == 'LX002' ? Colors.blueAccent : Colors.grey,
                        ),
                        child: const Text('Ô tô'),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: _refreshScreen,
                    child: const Text('Làm mới'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _plateController,
                decoration: const InputDecoration(
                  labelText: 'Biển số xe',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              if (_entryTime != null)
                Text(
                  'Giờ vào: $_entryTime',
                  style: const TextStyle(fontSize: 18),
                ),
              const SizedBox(height: 20),
              if (!_isPlateScanned)
                ElevatedButton(
                  onPressed: _continueToFaceScan,
                  child: const Text('Tiếp tục'),
                ),
              if (_isPlateScanned)
                ElevatedButton(
                  onPressed: _captureFace,
                  child: const Text('Chụp ảnh khuôn mặt'),
                ),
              if (_faceImageBase64 != null)
                const Text('Đã chụp ảnh khuôn mặt'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _confirmEntry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 50, vertical: 15),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: const Text('Xác nhận cho vào'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}