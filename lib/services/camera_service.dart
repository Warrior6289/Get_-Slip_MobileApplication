import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraService {
  CameraService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  List<CameraDescription> _cameras = [];
  CameraController? _controller;

  CameraController? get controller => _controller;

  Future<bool> requestPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final photosStatus = await Permission.photos.request();
    return cameraStatus.isGranted ||
        photosStatus.isGranted ||
        photosStatus.isLimited;
  }

  Future<void> initializeCamera() async {
    _cameras = await availableCameras();
    if (_cameras.isEmpty) return;

    final backCamera = _cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => _cameras.first,
    );

    _controller = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );
    await _controller!.initialize();
  }

  Future<XFile?> takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return null;
    }
    return _controller!.takePicture();
  }

  Future<void> toggleFlash() async {
    if (_controller == null) return;
    final current = _controller!.value.flashMode;
    await _controller!.setFlashMode(
      current == FlashMode.off ? FlashMode.torch : FlashMode.off,
    );
  }

  Future<XFile?> pickFromGallery() {
    return _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
  }

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }
}
