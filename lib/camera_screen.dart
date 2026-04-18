import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'preview_screen.dart';

class CameraScreen extends StatefulWidget {
  final List<CameraDescription> cameras;

  const CameraScreen({super.key, required this.cameras});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  CameraController? _controller;
  int _selectedCameraIndex = 0;
  FlashMode _flashMode = FlashMode.off;
  bool _isCapturing = false;
  bool _isCameraInitialized = false;

  late AnimationController _shutterAnimController;
  late Animation<double> _shutterAnimation;
  late AnimationController _flashIconAnimController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _shutterAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _shutterAnimation = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _shutterAnimController, curve: Curves.easeInOut),
    );

    _flashIconAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _initCamera(_selectedCameraIndex);
  }

  Future<void> _initCamera(int cameraIndex) async {
    final camera = widget.cameras[cameraIndex];
    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    _controller = controller;

    try {
      await controller.initialize();
      await controller.setFlashMode(_flashMode);
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } on CameraException catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _shutterAnimController.dispose();
    _flashIconAnimController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera(_selectedCameraIndex);
    }
  }

  /// Capture gambar
  Future<void> _captureImage() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (_isCapturing) return;

    setState(() => _isCapturing = true);

    // Animasi tombol shutter
    await _shutterAnimController.forward();
    await _shutterAnimController.reverse();

    try {
      final XFile imageFile = await _controller!.takePicture();

      // Simpan ke direktori lokal
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String dirPath = path.join(appDir.path, 'CameraApp', 'Photos');
      await Directory(dirPath).create(recursive: true);

      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String filePath = path.join(dirPath, 'IMG_$timestamp.jpg');

      await File(imageFile.path).copy(filePath);

      if (mounted) {
        setState(() => _isCapturing = false);
        // Navigasi ke preview
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (ctx, animation, secondaryAnimation) =>
                PreviewScreen(imagePath: filePath),
            transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                ),
                child: child,
              );
            },
          ),
        );
      }
    } on CameraException catch (e) {
      setState(() => _isCapturing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil foto: ${e.description}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Toggle flash mode
  Future<void> _toggleFlash() async {
    if (_controller == null) return;
    final modes = [FlashMode.off, FlashMode.auto, FlashMode.always];
    final nextIndex = (modes.indexOf(_flashMode) + 1) % modes.length;
    setState(() => _flashMode = modes[nextIndex]);
    await _controller!.setFlashMode(_flashMode);
    _flashIconAnimController.forward(from: 0);
  }

  /// Ganti kamera (depan/belakang)
  Future<void> _switchCamera() async {
    if (widget.cameras.length < 2) return;
    setState(() => _isCameraInitialized = false);
    _selectedCameraIndex =
        (_selectedCameraIndex + 1) % widget.cameras.length;
    await _controller?.dispose();
    await _initCamera(_selectedCameraIndex);
  }

  IconData get _flashIcon {
    switch (_flashMode) {
      case FlashMode.off:
        return Icons.flash_off_rounded;
      case FlashMode.auto:
        return Icons.flash_auto_rounded;
      case FlashMode.always:
        return Icons.flash_on_rounded;
      default:
        return Icons.flash_off_rounded;
    }
  }

  Color get _flashColor {
    switch (_flashMode) {
      case FlashMode.off:
        return Colors.white60;
      case FlashMode.auto:
        return const Color(0xFFFFD600);
      case FlashMode.always:
        return const Color(0xFFFFD600);
      default:
        return Colors.white60;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          if (_isCameraInitialized && _controller != null)
            _CameraPreviewWidget(controller: _controller!)
          else
            _buildLoadingView(),

          // UI Overlay
          _buildTopBar(),
          _buildBottomControls(),

          // Flash efek saat capture
          if (_isCapturing) _buildCaptureFlash(),
        ],
      ),
    );
  }

  Widget _buildLoadingView() {
    return Container(
      color: Colors.black,
      child: const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF6C63FF),
        ),
      ),
    );
  }

  Widget _buildCaptureFlash() {
    return AnimatedOpacity(
      opacity: _isCapturing ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 100),
      child: Container(color: Colors.white.withOpacity(0.3)),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              // Tombol kembali
              _CircleIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onPressed: () => Navigator.pop(context),
              ),
              const Spacer(),
              // Flash toggle
              RotationTransition(
                turns: Tween(begin: 0.0, end: 0.1)
                    .animate(_flashIconAnimController),
                child: _CircleIconButton(
                  icon: _flashIcon,
                  color: _flashColor,
                  onPressed: _toggleFlash,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withOpacity(0.85),
              Colors.transparent,
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(30, 30, 30, 40),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Placeholder kiri
                const SizedBox(width: 56),

                // Tombol Shutter (capture)
                ScaleTransition(
                  scale: _shutterAnimation,
                  child: GestureDetector(
                    onTap: _captureImage,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6C63FF).withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFFE040FB)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Tombol ganti kamera
                _CircleIconButton(
                  icon: Icons.flip_camera_ios_rounded,
                  onPressed: widget.cameras.length > 1 ? _switchCamera : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget untuk menampilkan preview kamera dengan aspect ratio yang benar
class _CameraPreviewWidget extends StatelessWidget {
  final CameraController controller;

  const _CameraPreviewWidget({required this.controller});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return SizedBox(
      width: size.width,
      height: size.height,
      child: FittedBox(
        fit: BoxFit.cover,
        alignment: Alignment.center,
        child: SizedBox(
          width: 100,
          height: 100 / controller.value.aspectRatio,
          child: CameraPreview(controller),
        ),
      ),
    );
  }
}

/// Tombol ikon dengan lingkaran semi-transparan
class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  const _CircleIconButton({
    required this.icon,
    this.color = Colors.white,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withOpacity(0.4),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Icon(icon, color: color, size: 26),
      ),
    );
  }
}
