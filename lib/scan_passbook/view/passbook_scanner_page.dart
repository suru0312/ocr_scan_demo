import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ocr_scan_demo/scan_passbook/view/passbook_preview.dart';
import '../../scan_card/view/ocr_service.dart';
import 'passbook_parser.dart';

class PassbookScannerPage extends StatefulWidget {
  const PassbookScannerPage({super.key});

  @override
  State<PassbookScannerPage> createState() =>
      _PassbookScannerPageState();
}

class _PassbookScannerPageState
    extends State<PassbookScannerPage> {
  CameraController? cameraController;

  bool isInitialized = false;
  bool isScanning = false;

  @override
  void initState() {
    super.initState();
    initializeCamera();
  }

  Future<void> initializeCamera() async {
    final cameras = await availableCameras();

    cameraController = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await cameraController!.initialize();

    setState(() {
      isInitialized = true;
    });
  }

  Future<void> scanPassbook() async {
    if (cameraController == null) return;

    setState(() {
      isScanning = true;
    });

    try {
      final image =
      await cameraController!.takePicture();

      final file = File(image.path);

      final rawText =
      await OCRService.extractTextPassbook(file);

      debugPrint('PASSBOOK OCR:\n$rawText');

      final details =
      PassbookParser.parse(rawText);

      Get.to(
            () => PassbookPreview(
          passbookDetails: details,
        ),
      );
    } catch (e) {
      debugPrint('Scan error: $e');
    }

    setState(() {
      isScanning = false;
    });
  }

  @override
  void dispose() {
    cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan Passbook'),
      ),
      body: !isInitialized
          ? const Center(
        child:
        CircularProgressIndicator(),
      )
          : Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                CameraPreview(
                  cameraController!,
                ),


              ],
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: isScanning
                ? null
                : scanPassbook,
            child: Text(
              isScanning
                  ? 'Scanning...'
                  : 'Scan Passbook',
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}