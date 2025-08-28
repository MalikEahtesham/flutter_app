import 'dart:io';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'ml_kit_ocr_service.dart';

class CameraService {
  static CameraService? _instance;
  static CameraService get instance => _instance ??= CameraService._();

  CameraService._();

  List<CameraDescription>? _cameras;
  CameraController? _controller;
  final ImagePicker _imagePicker = ImagePicker();

  // Initialize cameras
  Future<void> initialize() async {
    try {
      _cameras = await availableCameras();
    } catch (e) {
      print('Error initializing cameras: $e');
    }
  }

  // Get available cameras
  List<CameraDescription>? get cameras => _cameras;

  // Initialize camera controller
  Future<CameraController?> initializeCamera({
    CameraLensDirection direction = CameraLensDirection.back,
  }) async {
    if (_cameras == null || _cameras!.isEmpty) {
      await initialize();
      if (_cameras == null || _cameras!.isEmpty) {
        throw Exception('No cameras available');
      }
    }

    // Find camera with specified direction
    CameraDescription? camera;
    try {
      camera = _cameras!.firstWhere((cam) => cam.lensDirection == direction);
    } catch (e) {
      // If specified direction not found, use first available camera
      camera = _cameras!.first;
    }

    _controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await _controller!.initialize();
    return _controller;
  }

  // Take picture with camera
  Future<String?> takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      throw Exception('Camera not initialized');
    }

    try {
      final XFile picture = await _controller!.takePicture();

      // Save to app documents directory
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileName =
          'document_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String filePath = '${appDir.path}/$fileName';

      await picture.saveTo(filePath);
      return filePath;
    } catch (e) {
      print('Error taking picture: $e');
      return null;
    }
  }

  // Pick image from gallery
  Future<String?> pickFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        // Copy to app documents directory
        final Directory appDir = await getApplicationDocumentsDirectory();
        final String fileName =
            'document_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final String filePath = '${appDir.path}/$fileName';

        await image.saveTo(filePath);
        return filePath;
      }
      return null;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  // Dispose camera controller
  void dispose() {
    _controller?.dispose();
    _controller = null;
  }

  // Check if camera is available
  bool get isCameraAvailable => _cameras != null && _cameras!.isNotEmpty;

  // Get camera controller
  CameraController? get controller => _controller;
}

// Document scanning result
class DocumentScanResult {
  final String imagePath;
  final Map<String, String> extractedData;
  final double confidence;

  DocumentScanResult({
    required this.imagePath,
    this.extractedData = const {},
    this.confidence = 0.0,
  });
}

// Enhanced document data extraction service with better error handling
class DocumentExtractionService {
  static Future<Map<String, String>> extractDocumentData(
    String imagePath,
  ) async {
    try {
      print('📄 DOC SERVICE: Starting document extraction for: $imagePath');

      // Check if file exists and is readable
      final file = File(imagePath);
      if (!await file.exists()) {
        throw Exception('Image file not found');
      }

      final fileSize = await file.length();
      print('📄 DOC SERVICE: Image file size: ${fileSize} bytes');

      if (fileSize == 0) {
        throw Exception('Image file is empty');
      }

      // Use ML Kit OCR to extract text from the document with timeout
      final extractedData = await MLKitOCRService.extractIDData(imagePath)
          .timeout(
            const Duration(seconds: 45),
            onTimeout: () {
              print('⏰ DOC SERVICE: ML Kit extraction timed out');
              return <String, String>{
                'error': 'OCR processing timed out',
                'extractionMethod': 'timeout',
              };
            },
          );

      print('📄 DOC SERVICE: ML Kit returned ${extractedData.length} fields');

      // Check if extraction was successful (not an error)
      if (extractedData.isNotEmpty && !extractedData.containsKey('error')) {
        print('✅ DOC SERVICE: Structured extraction successful');
        return extractedData;
      }

      print('⚠️ DOC SERVICE: Structured extraction failed, trying basic OCR');

      // Fallback to basic text extraction if structured extraction fails
      final rawText = await MLKitOCRService.extractTextFromImage(imagePath)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              print('⏰ DOC SERVICE: Basic OCR timed out');
              return '';
            },
          );

      if (rawText.isNotEmpty) {
        print(
          '✅ DOC SERVICE: Basic OCR successful, ${rawText.length} characters extracted',
        );

        // Try to extract basic info from raw text
        final basicInfo = _extractBasicInfoFromText(rawText);
        basicInfo['rawText'] = rawText;
        basicInfo['extractionMethod'] = 'basic_ocr';
        return basicInfo;
      }

      print('❌ DOC SERVICE: All OCR methods failed');

      // Return helpful fallback data
      return {
        'name': 'Please enter manually',
        'dateOfBirth': 'Please enter manually',
        'documentNumber': 'Please enter manually',
        'extractionMethod': 'manual_entry_required',
        'message':
            'Document could not be read automatically. Please enter details manually.',
      };
    } catch (e) {
      print('❌ DOC SERVICE: Error in document extraction: $e');

      // Return user-friendly error
      return {
        'error': 'Document processing failed',
        'extractionMethod': 'error',
        'message':
            'Unable to process document. Please try again with better lighting.',
        'technicalError': e.toString(),
      };
    }
  }

  // Extract basic information from raw text
  static Map<String, String> _extractBasicInfoFromText(String text) {
    final result = <String, String>{};
    final lines = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    // Look for common patterns
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].toUpperCase();

      // Look for name patterns
      if ((line.contains('NAME') ||
              line.contains('GIVEN') ||
              line.contains('SURNAME')) &&
          i + 1 < lines.length &&
          result['name'] == null) {
        result['name'] = lines[i + 1];
      }

      // Look for date patterns (DD/MM/YYYY, DD-MM-YYYY, etc.)
      final dateRegex = RegExp(r'\b\d{1,2}[/-]\d{1,2}[/-]\d{4}\b');
      final dateMatch = dateRegex.firstMatch(line);
      if (dateMatch != null && result['dateOfBirth'] == null) {
        result['dateOfBirth'] = dateMatch.group(0) ?? '';
      }

      // Look for document number patterns
      if (line.contains('NO') || line.contains('NUMBER')) {
        final numberRegex = RegExp(r'\b[A-Z0-9]{6,}\b');
        final numberMatch = numberRegex.firstMatch(line);
        if (numberMatch != null && result['documentNumber'] == null) {
          result['documentNumber'] = numberMatch.group(0) ?? '';
        }
      }
    }

    return result;
  }

  static Future<Map<String, String>> extractPassportData(
    String imagePath,
  ) async {
    try {
      return await MLKitOCRService.extractPassportData(imagePath);
    } catch (e) {
      print('Error in passport extraction: $e');
      return {
        'error': 'Passport OCR processing failed: $e',
        'extractionMethod': 'error',
      };
    }
  }

  static Future<bool> validateDocument(String imagePath) async {
    try {
      // Extract text to check if document is readable
      final text = await MLKitOCRService.extractTextFromImage(imagePath);

      // Basic validation: document should have some readable text
      if (text.length < 10) {
        return false;
      }

      // Check for common document indicators
      final upperText = text.toUpperCase();
      final hasDocumentIndicators =
          upperText.contains('ID') ||
          upperText.contains('PASSPORT') ||
          upperText.contains('LICENSE') ||
          upperText.contains('NAME') ||
          upperText.contains('DATE');

      return hasDocumentIndicators;
    } catch (e) {
      print('Error validating document: $e');
      return false;
    }
  }
}

// Selfie verification service
class SelfieVerificationService {
  static Future<bool> verifySelfie({
    required String selfiePath,
    required String documentPath,
  }) async {
    // Simulate face matching delay
    await Future.delayed(const Duration(seconds: 3));

    // Mock face matching - in a real app, this would use face recognition ML
    return true;
  }

  static Future<double> calculateSimilarity({
    required String selfiePath,
    required String documentPath,
  }) async {
    // Simulate similarity calculation
    await Future.delayed(const Duration(seconds: 2));

    // Mock similarity score (0.0 to 1.0)
    return 0.85 + (DateTime.now().millisecondsSinceEpoch % 100) / 1000;
  }
}
