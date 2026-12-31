
import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/routes/page_transitions.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/error_view.dart';
import '../../providers/capture_provider.dart';
import 'analysis_screen.dart';

class PhotoCaptureScreen extends StatefulWidget {
  const PhotoCaptureScreen({super.key});

  @override
  State<PhotoCaptureScreen> createState() => _PhotoCaptureScreenState();
}

class _PhotoCaptureScreenState extends State<PhotoCaptureScreen> {
  CameraController? _cameraController;
  bool _busy = false;
  bool _cameraReady = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      setState(() {
        _busy = true;
        _error = null;
      });

      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('No camera was found on this device.');
      }

      final selectedCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      _cameraController = controller;

      setState(() {
        _cameraReady = true;
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cameraReady = false;
        _busy = false;
        _error =
            'Unable to access the camera. Allow camera permission in your browser and try again.';
      });
    }
  }

  Future<void> _capturePhoto() async {
    final controller = _cameraController;

    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isTakingPicture) {
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final XFile photo = await controller.takePicture();
      final imageBytes = await photo.readAsBytes();

      if (!mounted) return;

      context.read<CaptureProvider>().setImageBytes(imageBytes);

      setState(() {
        _busy = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _busy = false;
        _error = 'Photo capture failed. Please try again.';
      });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final capture = context.watch<CaptureProvider>();
    final kit = capture.selectedKit;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Capture Evidence'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: _StepProgress(step: 2, total: 4),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (kit != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            kit.icon,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              kit.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),

                 AspectRatio(
  aspectRatio: 1 / 1,
  child: Container(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: capture.capturedImageBytes != null
        ? Image.memory(
            capture.capturedImageBytes!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          )
        : _cameraReady && _cameraController != null
            ? SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _cameraController!.value.previewSize?.height ?? 1,
                    height: _cameraController!.value.previewSize?.width ?? 1,
                    child: CameraPreview(_cameraController!),
                  ),
                ),
              )
            : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.photo_camera_outlined,
                      size: 48,
                      color: AppColors.textDisabled,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _busy
                          ? 'Opening camera...'
                          : 'Camera preview unavailable',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
  ),
),
                  const SizedBox(height: 12),

                  const Text(
                    'Capture the test-kit readout and relevant evidence clearly. '
                    'The photograph documents the field procedure; it does not '
                    'confirm the chemical identity of a substance.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (_error != null) ...[
                    InlineErrorBanner(
                      message: _error!,
                      onDismiss: () => setState(() => _error = null),
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (_busy)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (!_cameraReady)
                    SecondaryButton(
                      label: 'Retry Camera',
                      icon: Icons.refresh,
                      onPressed: _initializeCamera,
                    )
                  else
                    SecondaryButton(
                      label: capture.capturedImageBytes == null
                          ? 'Take Photo'
                          : 'Retake Photo',
                      icon: Icons.camera_alt_outlined,
                      onPressed: _capturePhoto,
                    ),
                ],
              ),
            ),
          ),

          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: PrimaryButton(
                label: 'Continue to Evidence Review',
                icon: Icons.arrow_forward_rounded,
                onPressed: capture.canProceedFromPhoto
                    ? () {
                        Navigator.of(context).push(
                          SlideFadeRoute(
                            page: ChangeNotifierProvider.value(
                              value: capture,
                              child: const AnalysisScreen(),
                            ),
                          ),
                        );
                      }
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  final int step;
  final int total;

  const _StepProgress({
    required this.step,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final active = i < step;

        return Expanded(
          child: Container(
            height: 3,
            margin: EdgeInsets.only(
              right: i == total - 1 ? 0 : 3,
            ),
            color: active ? AppColors.accent : Colors.white24,
          ),
        );
      }),
    );
  }
}
