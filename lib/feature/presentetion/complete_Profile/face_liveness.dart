import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ganiea/feature/widgets/appbar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceLivenessPage extends StatefulWidget {
  const FaceLivenessPage({super.key});

  @override
  State<FaceLivenessPage> createState() => _FaceLivenessPageState();
}

enum VerificationStep {
  positioning,
  stabilizing,
  waitingForBlink,
  blinkCompleted,
  lookingLeft,
  returningFromLeft,
  lookingRight,
  returningFromRight,
  completed,
}

class _FaceLivenessPageState extends State<FaceLivenessPage> {
  CameraController? _cameraController;
  late final FaceDetector _faceDetector;

  bool _isInitialized = false;
  bool _isProcessing = false;
  bool _isCompleted = false;
  bool _isCameraStarting = true;

  VerificationStep _currentStep = VerificationStep.positioning;

  String _instruction = 'Center your face inside the oval frame.';

  bool _faceDetected = false;
  bool _faceCentered = false;
  bool _faceStable = false;

  bool _eyesWereOpen = false;
  bool _eyesWereClosed = false;
  bool _blinkDetected = false;

  DateTime? _eyesClosedAt;
  DateTime? _lastBlinkAt;

  bool _lookLeftDetected = false;
  bool _returnedFromLeft = false;

  bool _lookRightDetected = false;
  bool _returnedFromRight = false;

  Rect? _previousFaceBounds;

  DateTime? _faceStableSince;

  int _stableFrameCount = 0;

  Timer? _verificationTimeoutTimer;

  static const double _eyeOpenThreshold = 0.60;
  static const double _eyeClosedThreshold = 0.35;

  static const double _leftYawThreshold = -15.0;
  static const double _rightYawThreshold = 15.0;

  static const double _centerYawTolerance = 8.0;

  static const double _minimumFaceWidthRatio = 0.18;
  static const double _maximumFaceWidthRatio = 0.75;

  static const double _stableMovementTolerance = 35.0;

  static const int _requiredStableFrames = 4;

  static const Duration _requiredStableDuration = Duration(milliseconds: 400);

  static const Duration _maximumBlinkDuration = Duration(milliseconds: 1500);

  static const Duration _blinkCooldown = Duration(milliseconds: 1200);

  @override
  void initState() {
    super.initState();

    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        enableTracking: true,
        performanceMode: FaceDetectorMode.fast,
        minFaceSize: 0.15,
      ),
    );

    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        debugPrint('No camera found');
        return;
      }

      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      // IMPORTANT: assign BEFORE starting stream
      _cameraController = controller;

      setState(() {
        _isInitialized = true;
      });

      await controller.startImageStream(_processCameraImage);
    } catch (e, stackTrace) {
      debugPrint('Camera initialization error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void _startVerificationTimeout() {
    _verificationTimeoutTimer?.cancel();

    _verificationTimeoutTimer = Timer(const Duration(seconds: 60), () {
      if (_isCompleted) return;

      _setInstruction('Verification timed out. Please try again.');
    });
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessing || _isCompleted) return;

    _isProcessing = true;

    try {
      final inputImage = _createInputImage(image);

      if (inputImage == null) {
        return;
      }

      final faces = await _faceDetector.processImage(inputImage);

      debugPrint("Face Count : ${faces.length}");

      if (faces.isEmpty) {
        _setInstruction("Center your face insite the oval frame");
        // _handleNoFace();
        return;
      }

      if (faces.length > 1) {
        _setInstruction("Please keep only one face inthe frame.");

        // _handleMultipleFaces();
        return;
      }

      final face = faces.first;

      debugPrint(
        'yaw=${face.headEulerAngleY}, '
        'leftEye=${face.leftEyeOpenProbability}, '
        'rightEye=${face.rightEyeOpenProbability}',
      );

      _faceDetected = true;

      await _handleFace(face, image);
    } catch (e) {
      debugPrint('Face detection error: $e');
    } finally {
      _isProcessing = false;
    }
  }

  Future<void> _handleFace(Face face, CameraImage image) async {
    if (_isCompleted) return;

    final faceBounds = face.boundingBox;

    final imageWidth = image.width.toDouble();
    final imageHeight = image.height.toDouble();

    final faceCenterX = faceBounds.center.dx;
    final faceCenterY = faceBounds.center.dy;

    final imageCenterX = imageWidth / 2;
    final imageCenterY = imageHeight / 2;

    final normalizedCenterX = (faceCenterX - imageCenterX).abs() / imageWidth;

    final normalizedCenterY = (faceCenterY - imageCenterY).abs() / imageHeight;

    final isCentered = normalizedCenterX < 0.16 && normalizedCenterY < 0.20;

    final faceWidthRatio = faceBounds.width / imageWidth;

    final isCorrectDistance =
        faceWidthRatio >= _minimumFaceWidthRatio &&
        faceWidthRatio <= _maximumFaceWidthRatio;

    if (!isCentered || !isCorrectDistance) {
      _faceCentered = false;
      _faceStable = false;

      _resetStability();

      if (!isCentered) {
        if (normalizedCenterX >= 0.16) {
          if (faceCenterX < imageCenterX) {
            _setInstruction('Move your face slightly to the right.');
          } else {
            _setInstruction('Move your face slightly to the left.');
          }
        } else {
          if (faceCenterY < imageCenterY) {
            _setInstruction('Move your face slightly down.');
          } else {
            _setInstruction('Move your face slightly up.');
          }
        }
      } else if (!isCorrectDistance) {
        if (faceWidthRatio < _minimumFaceWidthRatio) {
          _setInstruction('Move closer to the camera.');
        } else {
          _setInstruction('Move slightly away from the camera.');
        }
      }

      if (_currentStep != VerificationStep.positioning) {
        _currentStep = VerificationStep.positioning;
      }

      return;
    }

    _faceCentered = true;

    if (_currentStep == VerificationStep.positioning) {
      _currentStep = VerificationStep.stabilizing;

      _resetStability();

      _setInstruction('Hold still. Keep your face inside the frame.');
    }

    final stable = _updateFaceStability(faceBounds);

    if (!stable) {
      if (_currentStep == VerificationStep.stabilizing) {
        _setInstruction('Hold still. Keep your face steady.');
      }

      return;
    }

    _faceStable = true;

    if (_currentStep == VerificationStep.stabilizing) {
      _currentStep = VerificationStep.waitingForBlink;

      _setInstruction('Great. Blink once slowly.');
    }

    await _checkLiveness(face);
  }

  bool _updateFaceStability(Rect currentBounds) {
    if (_previousFaceBounds == null) {
      _previousFaceBounds = currentBounds;
      _stableFrameCount = 1;
      _faceStableSince = DateTime.now();

      return false;
    }

    final previous = _previousFaceBounds!;

    final movementX = (currentBounds.center.dx - previous.center.dx).abs();

    final movementY = (currentBounds.center.dy - previous.center.dy).abs();

    final sizeChange = (currentBounds.width - previous.width).abs();

    final isStableFrame =
        movementX <= _stableMovementTolerance &&
        movementY <= _stableMovementTolerance &&
        sizeChange <= _stableMovementTolerance;

    if (isStableFrame) {
      _stableFrameCount++;

      _faceStableSince ??= DateTime.now();
    } else {
      _stableFrameCount = 0;
      _faceStableSince = null;
    }

    _previousFaceBounds = currentBounds;

    final durationStable =
        _faceStableSince != null &&
        DateTime.now().difference(_faceStableSince!) >= _requiredStableDuration;

    return _stableFrameCount >= _requiredStableFrames && durationStable;
  }

  void _resetStability() {
    _previousFaceBounds = null;
    _stableFrameCount = 0;
    _faceStableSince = null;
  }

  Future<void> _checkLiveness(Face face) async {
    if (_isCompleted) return;

    switch (_currentStep) {
      case VerificationStep.positioning:
        return;

      case VerificationStep.stabilizing:
        return;

      case VerificationStep.waitingForBlink:
        _detectBlink(face);
        return;

      case VerificationStep.blinkCompleted:
        return;

      case VerificationStep.lookingLeft:
        _detectLookingLeft(face);
        return;

      case VerificationStep.returningFromLeft:
        _detectReturnFromLeft(face);
        return;

      case VerificationStep.lookingRight:
        _detectLookingRight(face);
        return;

      case VerificationStep.returningFromRight:
        _detectReturnFromRight(face);
        return;

      case VerificationStep.completed:
        return;
    }
  }

  void _detectBlink(Face face) {
    final leftEye = face.leftEyeOpenProbability;
    final rightEye = face.rightEyeOpenProbability;

    if (leftEye == null || rightEye == null) {
      _setInstruction('Keep your face visible and blink once slowly.');
      return;
    }

    final eyesOpen =
        leftEye >= _eyeOpenThreshold && rightEye >= _eyeOpenThreshold;

    final eyesClosed =
        leftEye <= _eyeClosedThreshold && rightEye <= _eyeClosedThreshold;

    if (!_eyesWereOpen) {
      if (eyesOpen) {
        _eyesWereOpen = true;

        _setInstruction('Good. Now blink once slowly.');
      }

      return;
    }

    if (!_eyesWereClosed) {
      if (eyesClosed) {
        _eyesWereClosed = true;
        _eyesClosedAt = DateTime.now();

        _setInstruction('Blink detected. Open your eyes.');
      }

      return;
    }

    if (eyesOpen) {
      final closedAt = _eyesClosedAt;

      if (closedAt == null) {
        _resetBlinkTracking();
        return;
      }

      final blinkDuration = DateTime.now().difference(closedAt);

      if (blinkDuration > _maximumBlinkDuration) {
        _resetBlinkTracking();

        _setInstruction('That was too long. Blink once normally.');

        return;
      }

      if (_lastBlinkAt != null &&
          DateTime.now().difference(_lastBlinkAt!) < _blinkCooldown) {
        return;
      }

      _lastBlinkAt = DateTime.now();

      _blinkDetected = true;

      _resetBlinkTracking();

      _currentStep = VerificationStep.lookingLeft;

      _setInstruction('Perfect. Slowly turn your head to the left.');
    }
  }

  void _resetBlinkTracking() {
    _eyesWereOpen = false;
    _eyesWereClosed = false;
    _eyesClosedAt = null;
  }

  void _detectLookingLeft(Face face) {
    final yaw = face.headEulerAngleY;

    if (yaw == null) {
      _setInstruction('Slowly turn your head to the left.');
      return;
    }

    if (yaw < _leftYawThreshold) {
      _lookLeftDetected = true;

      _currentStep = VerificationStep.returningFromLeft;

      _setInstruction('Good. Now return your face to the center.');
    } else {
      _setInstruction('Slowly turn your head to the left.');
    }
  }

  void _detectReturnFromLeft(Face face) {
    final yaw = face.headEulerAngleY;

    if (yaw == null) {
      _setInstruction('Return your face to the center.');
      return;
    }

    final isCenter = yaw.abs() <= _centerYawTolerance;

    if (isCenter) {
      _returnedFromLeft = true;

      _currentStep = VerificationStep.lookingRight;

      _setInstruction('Excellent. Slowly turn your head to the right.');
    } else {
      _setInstruction('Return your face to the center.');
    }
  }

  void _detectLookingRight(Face face) {
    final yaw = face.headEulerAngleY;

    if (yaw == null) {
      _setInstruction('Slowly turn your head to the right.');
      return;
    }

    if (yaw > _rightYawThreshold) {
      _lookRightDetected = true;

      _currentStep = VerificationStep.returningFromRight;

      _setInstruction('Good. Now return your face to the center.');
    } else {
      _setInstruction('Slowly turn your head to the right.');
    }
  }

  void _detectReturnFromRight(Face face) {
    final yaw = face.headEulerAngleY;

    if (yaw == null) {
      _setInstruction('Return your face to the center.');
      return;
    }

    final isCenter = yaw.abs() <= _centerYawTolerance;

    if (isCenter) {
      _returnedFromRight = true;

      _currentStep = VerificationStep.completed;

      _completeVerification();
    } else {
      _setInstruction('Return your face to the center.');
    }
  }

  void _handleNoFace() {
    if (_isCompleted) return;

    _faceDetected = false;
    _faceCentered = false;
    _faceStable = false;

    _resetStability();

    _setInstruction('Position your face inside the oval frame.');

    if (_currentStep != VerificationStep.positioning &&
        _currentStep != VerificationStep.stabilizing) {
      _currentStep = VerificationStep.positioning;

      _resetLivenessProgress();
    }
  }

  void _handleMultipleFaces() {
    if (_isCompleted) return;

    _setInstruction('Please keep only one face in the frame.');
  }

  void _resetLivenessProgress() {
    _blinkDetected = false;

    _lookLeftDetected = false;
    _returnedFromLeft = false;

    _lookRightDetected = false;
    _returnedFromRight = false;

    _resetBlinkTracking();
  }

  Future<void> _completeVerification() async {
    if (_isCompleted) return;

    _isCompleted = true;

    _verificationTimeoutTimer?.cancel();

    _setInstruction('Face verification completed successfully.');

    try {
      await _cameraController?.stopImageStream();
    } catch (e) {
      debugPrint('Could not stop image stream: $e');
    }

    if (!mounted) return;

    setState(() {});
  }

  void _continueAfterVerification() {
    if (!_isCompleted) return;

    Navigator.pop(context, true);
  }

  InputImage? _createInputImage(CameraImage image) {
    final controller = _cameraController;

    if (controller == null) {
      return null;
    }

    final rotation = InputImageRotationValue.fromRawValue(
      controller.description.sensorOrientation,
    );

    if (rotation == null) {
      return null;
    }

    if (image.format.group != ImageFormatGroup.yuv420) {
      debugPrint('Unsupported camera format: ${image.format.group}');
      return null;
    }

    final WriteBuffer allBytes = WriteBuffer();

    for (final plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }

    final bytes = allBytes.done().buffer.asUint8List();

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: InputImageFormat.yuv420,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  // ===========================================================================
  // INSTRUCTION
  // ===========================================================================

  void _setInstruction(String text) {
    if (!mounted || _instruction == text) return;

    setState(() {
      _instruction = text;
    });
  }

  void _showCameraError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _verificationTimeoutTimer?.cancel();

    _cameraController?.dispose();

    _faceDetector.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              AppHeader(),

              const SizedBox(height: 15),

              Text(
                'Face Verification',
                style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF182033),
                ),
              ),

              const SizedBox(height: 3),

              Text(
                _isCompleted
                    ? 'Your face has been successfully verified.'
                    : 'Follow the instructions to complete\nface verification.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 10,
                  height: 1.35,
                  color: const Color(0xFF697386),
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: Column(
                  children: [
                    _faceCamera(),

                    const SizedBox(height: 28),

                    _isCompleted ? _completedChip() : _instructionChip(),
                  ],
                ),
              ),

              _bottomStatus(),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _faceCamera() {
    if (!_isInitialized || _cameraController == null) {
      return SizedBox(
        width: 210,
        height: 300,
        child: Center(
          child: _isCameraStarting
              ? const CircularProgressIndicator()
              : const Icon(
                  Icons.camera_alt_outlined,
                  size: 40,
                  color: Color(0xFF697386),
                ),
        ),
      );
    }

    return Container(
      width: 200,
      height: 290,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(110),
        border: Border.all(
          color: _isCompleted
              ? const Color(0xFF20C86B)
              : _faceCentered
              ? const Color(0xFF080B91)
              : Colors.white,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(110),
        child: CameraPreview(_cameraController!),
      ),
    );
  }

  Widget _instructionChip() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF080B91),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, size: 7, color: Colors.white),

          const SizedBox(width: 8),

          Flexible(
            child: Text(
              _instruction,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _completedChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF20C86B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 13, color: Colors.white),

          const SizedBox(width: 7),

          Text(
            'Verification Completed',
            style: GoogleFonts.montserrat(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomStatus() {
    return GestureDetector(
      onTap: _isCompleted ? _continueAfterVerification : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: _isCompleted
              ? const Color(0xFF080B91)
              : const Color(0xFF515C6B),
          borderRadius: BorderRadius.circular(7),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!_isCompleted) ...[
              const SizedBox(
                width: 13,
                height: 13,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),

              const SizedBox(width: 9),
            ],

            if (_isCompleted) ...[
              const Icon(
                Icons.check_circle_outline,
                size: 15,
                color: Colors.white,
              ),

              const SizedBox(width: 7),
            ],

            Text(
              _isCompleted ? 'Continue' : 'Scanning Face',
              style: GoogleFonts.montserrat(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
