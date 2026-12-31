
import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/routes/page_transitions.dart';
import '../../../core/widgets/error_view.dart';

import '../../providers/capture_provider.dart';
import '../../widgets/glass_background.dart';
import '../../widgets/glass_card.dart';

import 'analysis_screen.dart';

class PhotoCaptureScreen extends StatefulWidget {
  const PhotoCaptureScreen({super.key});

  @override
  State<PhotoCaptureScreen> createState() =>
      _PhotoCaptureScreenState();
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
    CameraController? controller;

    try {
      setState(() {
        _busy = true;
        _error = null;
        _cameraReady = false;
      });

      await _cameraController?.dispose();
      _cameraController = null;

      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception(
          'No camera was found on this device.',
        );
      }

      final selectedCamera = cameras.firstWhere(
        (camera) =>
            camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      controller = CameraController(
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
    } catch (_) {
      await controller?.dispose();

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

    if (_busy ||
        controller == null ||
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

      context.read<CaptureProvider>().setImageBytes(
            imageBytes,
          );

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
    final hasPhoto = capture.capturedImageBytes != null;

    return Scaffold(
      backgroundColor: AppColors.primaryDark,

      // APP BAR

      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.textOnDark,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Capture Evidence',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnDark,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: _StepProgress(step: 2, total: 4),
        ),
      ),

      // MAIN BACKGROUND

      body: GlassBackground(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [

                    // STEP INFORMATION

                    GlassCard(
                      borderRadius: 14,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.glassGold,
                              borderRadius:
                                  BorderRadius.circular(11),
                              border: Border.all(
                                color:
                                    AppColors.glassGoldBorder,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              color: AppColors.accentLight,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'STEP 02 / 04',
                                  style: TextStyle(
                                    color:
                                        AppColors.accentLight,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Photographic Documentation',
                                  style: TextStyle(
                                    color: AppColors.textOnDark,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // SELECTED TEST KIT

                    if (kit != null)
                      GlassCard(
                        borderRadius: 12,
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(
                              kit.icon,
                              color: AppColors.accentLight,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'SELECTED TEST KIT',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: AppColors
                                          .textMutedOnDark,
                                      fontWeight:
                                          FontWeight.w700,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    kit.name,
                                    style: const TextStyle(
                                      fontWeight:
                                          FontWeight.w700,
                                      fontSize: 13,
                                      color:
                                          AppColors.textOnDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.check_circle_outline,
                              color: AppColors.successOnDark,
                              size: 20,
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),

                    // CAMERA STATUS

                    Row(
                      children: [
                        const Text(
                          'EVIDENCE CAMERA',
                          style: TextStyle(
                            color: AppColors.accentLight,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: hasPhoto || _cameraReady
                                ? AppColors.negative
                                    .withValues(alpha: 0.18)
                                : AppColors.glassSurface,
                            borderRadius:
                                BorderRadius.circular(20),
                            border: Border.all(
                              color: hasPhoto || _cameraReady
                                  ? AppColors.successOnDark
                                      .withValues(alpha: 0.35)
                                  : AppColors.glassBorder,
                            ),
                          ),
                          child: Text(
                            hasPhoto
                                ? 'PHOTO CAPTURED'
                                : _cameraReady
                                    ? 'CAMERA READY'
                                    : _busy
                                        ? 'INITIALIZING'
                                        : 'UNAVAILABLE',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: hasPhoto || _cameraReady
                                  ? AppColors.successOnDark
                                  : AppColors.textMutedOnDark,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // CAMERA PREVIEW

                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 520,
                        ),
                        child: AspectRatio(
                          aspectRatio: 1 / 1,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.navyDeep,
                              borderRadius:
                                  BorderRadius.circular(16),
                              border: Border.all(
                                color: hasPhoto
                                    ? AppColors.successOnDark
                                    : AppColors.glassBorder,
                                width: 1.5,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (hasPhoto)
                                  Image.memory(
                                    capture.capturedImageBytes!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  )
                                else if (_cameraReady &&
                                    _cameraController != null)
                                  SizedBox.expand(
                                    child: FittedBox(
                                      fit: BoxFit.cover,
                                      child: SizedBox(
                                        width: _cameraController!
                                                .value
                                                .previewSize
                                                ?.height ??
                                            1,
                                        height: _cameraController!
                                                .value
                                                .previewSize
                                                ?.width ??
                                            1,
                                        child: CameraPreview(
                                          _cameraController!,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  Center(
                                    child: Column(
                                      mainAxisSize:
                                          MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons
                                              .photo_camera_outlined,
                                          size: 48,
                                          color: AppColors
                                              .accentLight,
                                        ),
                                        const SizedBox(
                                          height: 12,
                                        ),
                                        Text(
                                          _busy
                                              ? 'Opening camera...'
                                              : 'Camera preview unavailable',
                                          textAlign:
                                              TextAlign.center,
                                          style: const TextStyle(
                                            color: AppColors
                                                .textMutedOnDark,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                if (_cameraReady && !hasPhoto)
                                  const IgnorePointer(
                                    child: Padding(
                                      padding:
                                          EdgeInsets.all(20),
                                      child: _CameraFrame(),
                                    ),
                                  ),

                                if (hasPhoto)
                                  Positioned(
                                    top: 12,
                                    right: 12,
                                    child: Container(
                                      padding:
                                          const EdgeInsets.all(
                                        8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors
                                            .primaryDark
                                            .withValues(
                                          alpha: 0.85,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check_circle,
                                        color: AppColors
                                            .successOnDark,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // CAPTURE GUIDANCE

                    GlassCard(
                      borderRadius: 12,
                      padding: const EdgeInsets.all(12),
                      child: const Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.accentLight,
                            size: 19,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Capture the test-kit readout and relevant evidence clearly. '
                              'This image documents the field procedure. '
                              'It does not establish chemical identity. '
                              'Laboratory confirmation is required.',
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    AppColors.textMutedOnDark,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ERROR HANDLING

                    if (_error != null) ...[
                      Card(
                        color: AppColors.surface,
                        child: InlineErrorBanner(
                          message: _error!,
                          onDismiss: () {
                            setState(() => _error = null);
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // CAMERA ACTIONS

                    if (_busy)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(
                            color: AppColors.accentLight,
                          ),
                        ),
                      )
                    else if (!_cameraReady)
                      _CaptureButton(
                        label: 'Retry Camera',
                        icon: Icons.refresh_rounded,
                        onPressed: _initializeCamera,
                      )
                    else
                      _CaptureButton(
                        label: hasPhoto
                            ? 'Retake Photo'
                            : 'Take Photo',
                        icon: Icons.camera_alt_outlined,
                        onPressed: _capturePhoto,
                      ),
                  ],
                ),
              ),
            ),

            // BOTTOM ACTION PANEL

            Container(
              decoration: const BoxDecoration(
                color: AppColors.primaryDark,
                border: Border(
                  top: BorderSide(
                    color: AppColors.glassBorder,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16, 12, 16, 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(
                            hasPhoto
                                ? Icons.check_circle_outline
                                : Icons.info_outline_rounded,
                            size: 16,
                            color: hasPhoto
                                ? AppColors.successOnDark
                                : AppColors.textMutedOnDark,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hasPhoto
                                  ? 'Evidence photograph captured'
                                  : 'Capture a photograph to continue',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: hasPhoto
                                    ? AppColors.successOnDark
                                    : AppColors.textMutedOnDark,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      _CaptureButton(
                        label: 'Continue to Evidence Review',
                        icon: Icons.arrow_forward_rounded,
                        gold: true,
                        onPressed:
                            capture.canProceedFromPhoto &&
                                    !_busy
                                ? () {
                                    Navigator.of(context).push(
                                      SlideFadeRoute(
                                        page:
                                            ChangeNotifierProvider
                                                .value(
                                          value: capture,
                                          child:
                                              const AnalysisScreen(),
                                        ),
                                      ),
                                    );
                                  }
                                : null,
                      ),
                    ],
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

// ======================================================
// CAMERA FRAME
// ======================================================

class _CameraFrame extends StatelessWidget {
  const _CameraFrame();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: _corner(top: true, left: true),
        ),
        Align(
          alignment: Alignment.topRight,
          child: _corner(top: true, left: false),
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: _corner(top: false, left: true),
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: _corner(top: false, left: false),
        ),
      ],
    );
  }

  Widget _corner({
    required bool top,
    required bool left,
  }) {
    const line = BorderSide(
      color: AppColors.accentLight,
      width: 3,
    );

    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        border: Border(
          top: top ? line : BorderSide.none,
          bottom: top ? BorderSide.none : line,
          left: left ? line : BorderSide.none,
          right: left ? BorderSide.none : line,
        ),
      ),
    );
  }
}

// ======================================================
// CAPTURE ACTION BUTTON
// ======================================================

class _CaptureButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool gold;

  const _CaptureButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.gold = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    final foreground = !enabled
        ? AppColors.textDisabled
        : gold
            ? AppColors.primaryDark
            : AppColors.accentLight;

    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: enabled
                ? gold
                    ? AppColors.goldGradient
                    : AppColors.glassGradient
                : null,
            color: enabled
                ? null
                : AppColors.glassSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: enabled
                  ? AppColors.accent
                  : AppColors.glassBorder,
            ),
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 21,
                    color: foreground,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// STEP PROGRESS
// ======================================================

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
            decoration: BoxDecoration(
              color: active
                  ? AppColors.accent
                  : AppColors.glassBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
