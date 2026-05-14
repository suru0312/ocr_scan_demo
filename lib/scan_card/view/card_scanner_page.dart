import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/scan_card_controller.dart';

class CardScannerPage extends StatefulWidget {
  const CardScannerPage({super.key});

  @override
  State<CardScannerPage> createState() => _CardScannerPageState();
}

class _CardScannerPageState extends State<CardScannerPage> {
  ScanCardController controller = Get.put(ScanCardController());

  @override
  void initState() {
    super.initState();
    controller.initializeCamera();
  }

  @override
  void dispose() {
    controller.cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Card Scanner')),
      body: GetBuilder<ScanCardController>(
        builder: (controller) {
          return !controller.isInitialized
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          CameraPreview(controller.cameraController!),
                          Center(
                            child: Container(
                              width: 320,
                              height: 200,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.green,
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: controller.isScanning
                          ? null
                          : controller.scanCard,
                      child: Text(
                        controller.isScanning ? 'Scanning...' : 'Scan Card',
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                );
        },
      ),
    );
  }
}
