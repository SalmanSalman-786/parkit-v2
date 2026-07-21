import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../models/scan_result.dart';
import 'package:guard_app/utils/app_logger.dart';

class ScanVehicleScreen extends StatefulWidget {
  const ScanVehicleScreen({super.key});

  @override
  State<ScanVehicleScreen> createState() => _ScanVehicleScreenState();
}

class _ScanVehicleScreenState extends State<ScanVehicleScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;

  bool _isInitialized = false;
  bool _isCapturing = false;
  bool _flashEnabled = false;

  late List<CameraDescription> _cameras;

  final GlobalKey _previewKey = GlobalKey();

  final GlobalKey _guideKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();

      final backCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );

      _controller = CameraController(
        backCamera,
        ResolutionPreset.max,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();

      await _controller!.setFlashMode(FlashMode.off);

      try {
        await _controller!.setFocusMode(FocusMode.auto);
      } catch (_) {}

      if (!mounted) return;

      setState(() {
        _isInitialized = true;
      });
    } catch (e, stackTrace) {
      AppLogger.error("Camera initialization failed", e, stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Unable to open camera")));
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null) return;

    try {
      _flashEnabled = !_flashEnabled;

      await _controller!.setFlashMode(
        _flashEnabled ? FlashMode.torch : FlashMode.off,
      );

      if (!mounted) return;

      setState(() {});
    } catch (_) {}
  }

  Future<void> _captureImage() async {
    if (_controller == null) return;

    if (_isCapturing) return;

    try {
      setState(() {
        _isCapturing = true;
      });

      final image = await _controller!.takePicture();

      final previewBox =
          _previewKey.currentContext!.findRenderObject() as RenderBox;

      final guideBox =
          _guideKey.currentContext!.findRenderObject() as RenderBox;

      final previewOffset = previewBox.localToGlobal(Offset.zero);

      final guideOffset = guideBox.localToGlobal(Offset.zero);

      final guideRect = Rect.fromLTWH(
        guideOffset.dx - previewOffset.dx,
        guideOffset.dy - previewOffset.dy,
        guideBox.size.width,
        guideBox.size.height,
      );

      if (!mounted) return;

      Navigator.pop(
        context,
        ScanResult(
          imagePath: image.path,
          guideRect: guideRect,
          previewSize: previewBox.size,
        ),
      );
    } catch (e, stackTrace) {
      AppLogger.error("Image capture failed", e, stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to capture image")));
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
        });
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null) return;

    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _controller?.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: !_isInitialized
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : SafeArea(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Camera Preview
                  SizedBox.expand(
                    key: _previewKey,
                    child: CameraPreview(_controller!),
                  ),

                  // Dark Overlay
                  IgnorePointer(
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        Colors.black.withValues(alpha: 0.45),
                        BlendMode.srcOut,
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              backgroundBlendMode: BlendMode.dstOut,
                            ),
                          ),
                          Center(
                            child: Container(
                              key: _guideKey,
                              width: 320,
                              height: 120,
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Green Guide Rectangle
                  Center(
                    child: Container(
                      width: 320,
                      height: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.greenAccent, width: 3),
                      ),
                    ),
                  ),

                  // Close Button
                  Positioned(
                    top: 20,
                    left: 20,
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),

                  // Flash Button
                  Positioned(
                    top: 20,
                    right: 20,
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: Icon(
                          _flashEnabled ? Icons.flash_on : Icons.flash_off,
                          color: Colors.amber,
                        ),
                        onPressed: _toggleFlash,
                      ),
                    ),
                  ),

                  // Title
                  const Positioned(
                    top: 85,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Text(
                        "Vehicle Number Scanner",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  // Instruction
                  Positioned(
                    bottom: 170,
                    left: 30,
                    right: 30,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        "Align the vehicle number plate completely inside the green rectangle before capturing.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 15),
                      ),
                    ),
                  ),

                  // Capture Button
                  Positioned(
                    bottom: 45,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: GestureDetector(
                        onTap: _isCapturing ? null : _captureImage,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 82,
                          height: 82,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isCapturing ? Colors.grey : Colors.white,
                            border: Border.all(color: Colors.green, width: 5),
                          ),
                          child: _isCapturing
                              ? const Padding(
                                  padding: EdgeInsets.all(22),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    color: Colors.green,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt,
                                  color: Colors.green,
                                  size: 36,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
