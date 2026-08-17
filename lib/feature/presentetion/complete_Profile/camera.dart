import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:ganiea/feature/presentetion/complete_Profile/nid_capture.dart';
import 'package:google_fonts/google_fonts.dart';

class NidCameraPage extends StatefulWidget {
  final NidSide side;

  const NidCameraPage({super.key, required this.side});

  @override
  State<NidCameraPage> createState() => _NidCameraPageState();
}

class _NidCameraPageState extends State<NidCameraPage>
    with WidgetsBindingObserver {
  CameraController? _controller;

  bool _isLoading = true;
  bool _isCapturing = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('No camera available');
      }

      final camera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      _controller = controller;

      await controller.initialize();

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    } on CameraException catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = e.description ?? e.code;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _capture() async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized || _isCapturing) {
      return;
    }

    try {
      setState(() {
        _isCapturing = true;
      });

      final image = await controller.takePicture();

      if (!mounted) return;

      Navigator.pop(context, image);
    } on CameraException catch (e) {
      if (!mounted) return;

      setState(() {
        _isCapturing = false;
        _error = e.description ?? e.code;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      _controller = null;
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
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(controller),

        _cameraOverlay(),

        _topBar(),

        _captureButton(),
      ],
    );
  }

  Widget _cameraOverlay() {
    return Center(
      child: Container(
        width: 340,
        height: 215,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _topBar() {
    final isFront = widget.side == NidSide.front;

    return Positioned(
      top: 20,
      left: 20,
      right: 20,
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.black, size: 20),
                ),
              ),

              const Spacer(),

              Text(
                isFront ? 'Capture Front Side' : 'Capture Back Side',
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const Spacer(),

              const SizedBox(width: 36),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            isFront
                ? 'Position the front of your NID inside the frame'
                : 'Position the back of your NID inside the frame',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(color: Colors.white, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _captureButton() {
    return Positioned(
      bottom: 35,
      left: 0,
      right: 0,
      child: GestureDetector(
        onTap: _capture,
        child: Container(
          width: 70,
          height: 70,
          margin: const EdgeInsets.symmetric(horizontal: 140),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 5),
          ),
          child: _isCapturing
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                )
              : const Icon(
                  Icons.camera_alt,
                  color: Color(0xFF080B91),
                  size: 28,
                ),
        ),
      ),
    );
  }
}
