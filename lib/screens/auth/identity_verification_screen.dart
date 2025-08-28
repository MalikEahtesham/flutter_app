import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/camera_screen.dart';
import '../../services/camera_service.dart';
import '../../services/profile_matching_service.dart';
import '../../core/navigation/custom_page_routes.dart';
import 'manual_data_entry_screen.dart';

class IdentityVerificationScreen extends StatefulWidget {
  const IdentityVerificationScreen({super.key});

  @override
  State<IdentityVerificationScreen> createState() =>
      _IdentityVerificationScreenState();
}

enum DocumentType { idCard, passport, driverLicense }

enum VerificationStep {
  selectDocument,
  scanFront,
  scanBack,
  processing,
  review,
  complete,
}

class DocumentData {
  final String? frontImagePath;
  final String? backImagePath;
  final String? selfiePath;
  final Map<String, String> extractedInfo;
  final DocumentType type;

  DocumentData({
    this.frontImagePath,
    this.backImagePath,
    this.selfiePath,
    this.extractedInfo = const {},
    required this.type,
  });

  DocumentData copyWith({
    String? frontImagePath,
    String? backImagePath,
    String? selfiePath,
    Map<String, String>? extractedInfo,
    DocumentType? type,
  }) {
    return DocumentData(
      frontImagePath: frontImagePath ?? this.frontImagePath,
      backImagePath: backImagePath ?? this.backImagePath,
      selfiePath: selfiePath ?? this.selfiePath,
      extractedInfo: extractedInfo ?? this.extractedInfo,
      type: type ?? this.type,
    );
  }
}

class _IdentityVerificationScreenState
    extends State<IdentityVerificationScreen> {
  VerificationStep _currentStep = VerificationStep.selectDocument;
  DocumentType? _selectedDocumentType;
  DocumentData? _documentData;
  bool _isProcessing = false;
  String? _processingMessage;
  ProfileMatchResult? _profileMatchResult;

  @override
  void initState() {
    super.initState();
    _checkAuthenticationStatus();
  }

  void _checkAuthenticationStatus() {
    // Check if user is properly authenticated when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final authState = context.read<AuthBloc>().state;
      if (authState is! AuthAuthenticated && authState is! AuthKycPending) {
        // User is not in a valid state for identity verification
        // Try to refresh the session
        context.read<AuthBloc>().add(const CheckAuthStatus());

        // Show a message to the user
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Verifying your session...'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void _handleSessionError() {
    // Handle session errors by redirecting to sign-in
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session expired. Please sign in again.'),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 3),
        ),
      );

      // Navigate back to sign-in screen
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/sign-in', (route) => false);
        }
      });
    }
  }

  void _showExtractionFailedDialog(
    Map<String, String> extractedInfo,
    bool isFront,
  ) {
    final errorMessage =
        extractedInfo['message'] ??
        'Document processing failed. Please try again.';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Document Processing Failed'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(errorMessage),
              const SizedBox(height: 16),
              const Text(
                'What would you like to do?',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _startDocumentScan(isFront); // Retry scanning
              },
              child: const Text('Retry Scan'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _openManualDataEntry(extractedInfo, isFront);
              },
              child: const Text('Enter Manually'),
            ),
          ],
        );
      },
    );
  }

  void _openManualDataEntry(Map<String, String> extractedInfo, bool isFront) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ManualDataEntryScreen(
          extractedData: extractedInfo,
          onDataEntered: (manualData) {
            _handleManualDataEntry(manualData, isFront);
          },
        ),
      ),
    );
  }

  void _handleManualDataEntry(Map<String, String> manualData, bool isFront) {
    setState(() {
      if (isFront) {
        if (_documentData == null) {
          _documentData = DocumentData(
            type: _selectedDocumentType!,
            frontImagePath: 'manual_entry',
            extractedInfo: manualData,
          );
        } else {
          _documentData = _documentData!.copyWith(
            frontImagePath: 'manual_entry',
            extractedInfo: manualData,
          );
        }

        // For ID Card and Driver's License, we need back scan too
        if (_selectedDocumentType == DocumentType.idCard ||
            _selectedDocumentType == DocumentType.driverLicense) {
          _currentStep = VerificationStep.scanBack;
        } else {
          // Skip selfie, go directly to processing
          _currentStep = VerificationStep.processing;
          _processVerification();
        }
      } else {
        _documentData = _documentData!.copyWith(
          backImagePath: 'manual_entry',
          extractedInfo: {..._documentData!.extractedInfo, ...manualData},
        );

        // Skip selfie, go directly to processing
        _currentStep = VerificationStep.processing;
        _processVerification();
      }

      _isProcessing = false;
      _processingMessage = null;
    });
  }

  void _selectDocumentType(DocumentType type) {
    try {
      setState(() {
        _selectedDocumentType = type;
        _documentData = DocumentData(type: type);
        _currentStep = VerificationStep.scanFront;
      });
      print('DEBUG: Document type selected: $type');
    } catch (e) {
      print('ERROR: Failed to select document type: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting document type: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _startDocumentScan(bool isFront) async {
    // Check if document type is selected
    if (_selectedDocumentType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a document type first'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    try {
      // Initialize camera service
      await CameraService.instance.initialize();

      if (!mounted) return;

      // Navigate to camera screen with smooth slide transition
      SmoothNavigator.slideToPage(
        context,
        CameraScreen(
          title: isFront ? 'Scan Front of Document' : 'Scan Back of Document',
          instruction:
              'Position your ${_getDocumentTypeName(_selectedDocumentType!).toLowerCase()} in the frame and tap the capture button',
          onImageCaptured: (imagePath) =>
              _onDocumentCaptured(imagePath, isFront),
        ),
        direction: SlideDirection.rightToLeft,
        duration: const Duration(milliseconds: 350),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Camera error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _onDocumentCaptured(String imagePath, bool isFront) async {
    setState(() {
      _isProcessing = true;
      _processingMessage = 'Analyzing document...';
    });

    try {
      // Show progress updates
      setState(() {
        _processingMessage = 'Reading document text...';
      });

      // Extract document information based on document type
      Map<String, String> extractedInfo;

      if (_selectedDocumentType == DocumentType.passport) {
        extractedInfo = await DocumentExtractionService.extractPassportData(
          imagePath,
        );
      } else {
        extractedInfo = await DocumentExtractionService.extractDocumentData(
          imagePath,
        );
      }

      if (!mounted) return;

      // Check if extraction had errors
      if (extractedInfo.containsKey('error')) {
        setState(() {
          _isProcessing = false;
          _processingMessage = null;
        });

        // Show options for retry or manual entry
        _showExtractionFailedDialog(extractedInfo, isFront);
        return;
      }

      // Show validation progress
      setState(() {
        _processingMessage = 'Validating document quality...';
      });

      // Validate document (with timeout)
      final isValid =
          await DocumentExtractionService.validateDocument(imagePath).timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              print('⏰ Document validation timed out, proceeding anyway');
              return true; // Proceed if validation times out
            },
          );

      if (!mounted) return;

      if (!isValid && !extractedInfo.containsKey('rawText')) {
        setState(() {
          _isProcessing = false;
          _processingMessage = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Document quality is poor. Please try again with better lighting and focus.',
            ),
            backgroundColor: AppColors.warning,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _startDocumentScan(isFront),
            ),
          ),
        );
        return;
      }

      setState(() {
        if (isFront) {
          // Initialize document data if null
          if (_documentData == null) {
            _documentData = DocumentData(
              type: _selectedDocumentType!,
              frontImagePath: imagePath,
              extractedInfo: extractedInfo,
            );
          } else {
            _documentData = _documentData!.copyWith(
              frontImagePath: imagePath,
              extractedInfo: extractedInfo,
            );
          }
          // For ID Card and Driver's License, we need back scan too
          if (_selectedDocumentType == DocumentType.idCard ||
              _selectedDocumentType == DocumentType.driverLicense) {
            _currentStep = VerificationStep.scanBack;
          } else {
            // Skip selfie, go directly to processing
            _currentStep = VerificationStep.processing;
            _processVerification();
          }
        } else {
          // Ensure document data exists before updating
          if (_documentData != null) {
            _documentData = _documentData!.copyWith(backImagePath: imagePath);
          }
          // Skip selfie, go directly to processing
          _currentStep = VerificationStep.processing;
          _processVerification();
        }
        _isProcessing = false;
        _processingMessage = null;
      });

      // Show success message with extraction method
      if (extractedInfo.containsKey('extractionMethod')) {
        final method = extractedInfo['extractionMethod'];
        String message = 'Document processed successfully';

        if (method == 'basic_ocr') {
          message = 'Document scanned. Please verify extracted information.';
        } else if (method == 'failed_ocr') {
          message = 'OCR failed. Manual verification required.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: method == 'failed_ocr'
                ? AppColors.warning
                : AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _processingMessage = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing document: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _processVerification() async {
    setState(() {
      _isProcessing = true;
      _processingMessage = 'Verifying your identity...';
    });

    try {
      // Get current user for profile matching
      final authState = context.read<AuthBloc>().state;

      User user;
      if (authState is AuthAuthenticated) {
        user = authState.user;
      } else if (authState is AuthKycPending) {
        user = authState.user;
      } else {
        // Try to refresh the session
        context.read<AuthBloc>().add(const CheckAuthStatus());
        _handleSessionError();
        return;
      }
      final extractedData = _documentData?.extractedInfo ?? {};

      // Perform profile matching
      setState(() {
        _processingMessage = 'Matching profile data...';
      });

      await Future.delayed(const Duration(seconds: 2));

      _profileMatchResult = ProfileMatchingService.matchProfile(
        user,
        extractedData,
      );

      if (!mounted) return;

      setState(() {
        _processingMessage = 'Finalizing verification...';
      });

      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
        _processingMessage = null;
        _currentStep = VerificationStep.review;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
        _processingMessage = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Verification failed: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case VerificationStep.selectDocument:
        return 'Select Document Type';
      case VerificationStep.scanFront:
        return 'Scan Front of Document';
      case VerificationStep.scanBack:
        return 'Scan Back of Document';
      case VerificationStep.processing:
        return 'Processing...';
      case VerificationStep.review:
        return 'Review Information';
      case VerificationStep.complete:
        return 'Verification Complete';
    }
  }

  String _getDocumentTypeName(DocumentType type) {
    switch (type) {
      case DocumentType.idCard:
        return 'ID Card';
      case DocumentType.passport:
        return 'Passport';
      case DocumentType.driverLicense:
        return 'Driver\'s License';
    }
  }

  void _completeVerification() {
    // Check if profile matching was successful
    if (_profileMatchResult?.isVerified == true) {
      setState(() {
        _currentStep = VerificationStep.complete;
      });

      // Complete the KYC process with extracted document data
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          final extractedData = _documentData?.extractedInfo ?? {};
          context.read<AuthBloc>().add(
            CompleteKycRequested(
              idDocument: _getDocumentTypeName(_selectedDocumentType!),
              personalInfo: extractedData,
            ),
          );
        }
      });
    } else {
      // Show error if verification failed
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _profileMatchResult?.summary ??
                'Identity verification failed. Please try again.',
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  void _restartProcess() {
    setState(() {
      _currentStep = VerificationStep.selectDocument;
      _selectedDocumentType = null;
      _documentData = null;
      _isProcessing = false;
      _processingMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _getStepTitle(),
          style: AppTextStyles.h5.copyWith(color: AppColors.textPrimary),
        ),
        centerTitle: true,
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated &&
              state.status == AuthStatus.fullyVerified) {
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil('/main', (route) => false);
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: _buildStepContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    if (_isProcessing) {
      return _buildProcessingScreen();
    }

    switch (_currentStep) {
      case VerificationStep.selectDocument:
        return _buildDocumentSelection();
      case VerificationStep.scanFront:
        return _buildDocumentScan(true);
      case VerificationStep.scanBack:
        return _buildDocumentScan(false);
      case VerificationStep.processing:
        return _buildProcessingScreen();
      case VerificationStep.review:
        return _buildReviewScreen();
      case VerificationStep.complete:
        return _buildCompleteScreen();
    }
  }

  Widget _buildProcessingScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.space24),
        child: Column(
          mainAxisSize:
              MainAxisSize.min, // CRITICAL: Fix for ScrollView + Expanded
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
            const SizedBox(height: DesignTokens.space24),
            Text(
              _processingMessage ?? 'Processing...',
              style: AppTextStyles.h6.copyWith(color: AppColors.textPrimary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentSelection() {
    return Padding(
      padding: const EdgeInsets.all(DesignTokens.space24),
      child: Column(
        mainAxisSize:
            MainAxisSize.min, // CRITICAL: Fix for ScrollView + Expanded
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: DesignTokens.space32),

          // Header
          Text(
            'Select Document Type',
            style: AppTextStyles.h3,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space16),

          Text(
            'Choose the type of government-issued ID you\'d like to use for verification.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space40),

          // Document type options
          _buildDocumentTypeOption(
            DocumentType.idCard,
            Icons.credit_card,
            'National ID Card',
            'Government-issued identification card',
          ),

          const SizedBox(height: DesignTokens.space16),

          _buildDocumentTypeOption(
            DocumentType.passport,
            Icons.book,
            'Passport',
            'International travel document',
          ),

          const SizedBox(height: DesignTokens.space16),

          _buildDocumentTypeOption(
            DocumentType.driverLicense,
            Icons.directions_car,
            'Driver\'s License',
            'Driving permit with photo ID',
          ),

          const SizedBox(height: DesignTokens.space32),

          // Security note
          Container(
            padding: const EdgeInsets.all(DesignTokens.space16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(DesignTokens.borderRadius8),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.security,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: DesignTokens.space8),
                Flexible(
                  child: Text(
                    'Your documents are encrypted and processed securely. We comply with healthcare privacy regulations.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentTypeOption(
    DocumentType type,
    IconData icon,
    String title,
    String description,
  ) {
    return GestureDetector(
      onTap: () => _selectDocumentType(type),
      child: Container(
        padding: const EdgeInsets.all(DesignTokens.space20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: DesignTokens.space16),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space4),
                  Text(
                    description,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppColors.textSecondary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentScan(bool isFront) {
    // Safety check for null document type
    if (_selectedDocumentType == null) {
      return const Center(child: Text('Error: No document type selected'));
    }

    final documentName = _getDocumentTypeName(_selectedDocumentType!);
    final side = isFront ? 'front' : 'back';

    return Padding(
      padding: const EdgeInsets.all(DesignTokens.space24),
      child: Column(
        mainAxisSize:
            MainAxisSize.min, // CRITICAL: Fix for ScrollView + Expanded
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: DesignTokens.space32),

          // Header
          Text(
            'Scan ${isFront ? 'Front' : 'Back'} of $documentName',
            style: AppTextStyles.h3,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space16),

          Text(
            'Position your $documentName in the frame and tap the camera button to capture.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space40),

          // Camera preview placeholder
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(DesignTokens.borderRadius16),
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.camera_alt,
                  size: 64,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: DesignTokens.space16),
                Text(
                  'Position $side of $documentName here',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: DesignTokens.space40),

          // Capture button
          CustomButton(
            text: 'Capture $side',
            onPressed: () => _startDocumentScan(isFront),
            icon: const Icon(Icons.camera_alt),
            variant: ButtonVariant.primary,
          ),

          const SizedBox(height: DesignTokens.space16),

          // Tips
          Container(
            padding: const EdgeInsets.all(DesignTokens.space16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(DesignTokens.borderRadius8),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tips for best results:',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: DesignTokens.space8),
                Text(
                  '• Ensure good lighting\n• Keep document flat and straight\n• Make sure all text is visible\n• Avoid shadows and glare',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewScreen() {
    return Padding(
      padding: const EdgeInsets.all(DesignTokens.space24),
      child: Column(
        mainAxisSize:
            MainAxisSize.min, // CRITICAL: Fix for ScrollView + Expanded
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: DesignTokens.space32),

          // Header
          Text(
            'Identity Verification Results',
            style: AppTextStyles.h3,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space16),

          Text(
            'We have matched your document with your profile information.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space40),

          // Profile Matching Results
          if (_profileMatchResult != null) ...[
            _buildProfileMatchingCard(),
            const SizedBox(height: DesignTokens.space24),
          ],

          // Extracted information
          Container(
            padding: const EdgeInsets.all(DesignTokens.space20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Document Information',
                  style: AppTextStyles.h6.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: DesignTokens.space16),

                if (_documentData?.extractedInfo != null)
                  ..._documentData!.extractedInfo.entries
                      .where(
                        (entry) => ![
                          'extractionMethod',
                          'error',
                          'rawText',
                        ].contains(entry.key),
                      )
                      .map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: DesignTokens.space12,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 120,
                                child: Text(
                                  '${_formatFieldName(entry.key)}:',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  entry.value.isEmpty
                                      ? 'Not detected'
                                      : entry.value,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: entry.value.isEmpty
                                        ? AppColors.textSecondary
                                        : AppColors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                    fontStyle: entry.value.isEmpty
                                        ? FontStyle.italic
                                        : FontStyle.normal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                // Show raw text if OCR failed to extract structured data
                if (_documentData?.extractedInfo != null &&
                    _documentData!.extractedInfo['rawText'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: DesignTokens.space16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Raw OCR Text:',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space8),
                        Container(
                          padding: const EdgeInsets.all(DesignTokens.space12),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(
                              DesignTokens.borderRadius8,
                            ),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            _documentData!.extractedInfo['rawText']!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: DesignTokens.space24),

          // Verification status
          Container(
            padding: const EdgeInsets.all(DesignTokens.space16),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(DesignTokens.borderRadius8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 24,
                ),
                const SizedBox(width: DesignTokens.space12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Verification Successful',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Your identity has been successfully verified.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: DesignTokens.space32),

          // Action buttons
          Row(
            children: [
              Flexible(
                child: CustomButton(
                  text: 'Restart',
                  onPressed: _restartProcess,
                  variant: ButtonVariant.secondary,
                ),
              ),
              const SizedBox(width: DesignTokens.space16),
              Flexible(
                flex: 2,
                child: CustomButton(
                  text: 'Complete Verification',
                  onPressed: _completeVerification,
                  variant: ButtonVariant.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteScreen() {
    return Padding(
      padding: const EdgeInsets.all(DesignTokens.space24),
      child: Column(
        mainAxisSize:
            MainAxisSize.min, // CRITICAL: Fix for ScrollView + Expanded
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Success icon
          Center(
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(60),
              ),
              child: const Icon(
                Icons.verified_user,
                size: 60,
                color: AppColors.success,
              ),
            ),
          ),

          const SizedBox(height: DesignTokens.space32),

          // Success message
          Text(
            'Identity Verified!',
            style: AppTextStyles.h2.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space16),

          Text(
            'Your identity has been successfully verified. You now have full access to all healthcare services.',
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space40),

          // Features unlocked
          Container(
            padding: const EdgeInsets.all(DesignTokens.space20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You can now:',
                  style: AppTextStyles.h6.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: DesignTokens.space16),

                _buildFeatureItem(
                  Icons.medical_services,
                  'Access your medical records',
                ),
                _buildFeatureItem(
                  Icons.calendar_today,
                  'Book appointments with GPs',
                ),
                _buildFeatureItem(Icons.local_pharmacy, 'Order prescriptions'),
                _buildFeatureItem(
                  Icons.health_and_safety,
                  'Access all healthcare services',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.space12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.success, size: 20),
          const SizedBox(width: DesignTokens.space12),
          Flexible(
            child: Text(
              text,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatFieldName(String fieldName) {
    switch (fieldName) {
      case 'dateOfBirth':
        return 'Date of Birth';
      case 'documentNumber':
        return 'Document Number';
      case 'expiryDate':
        return 'Expiry Date';
      case 'firstName':
        return 'First Name';
      case 'lastName':
        return 'Last Name';
      default:
        // Convert camelCase to Title Case
        return fieldName
            .replaceAll(RegExp(r'([A-Z])'), ' \$1')
            .trim()
            .split(' ')
            .map(
              (word) => word.isEmpty
                  ? ''
                  : word[0].toUpperCase() + word.substring(1).toLowerCase(),
            )
            .join(' ');
    }
  }

  Widget _buildProfileMatchingCard() {
    final result = _profileMatchResult!;
    final isVerified = result.isVerified;

    return Container(
      padding: const EdgeInsets.all(DesignTokens.space20),
      decoration: BoxDecoration(
        color: isVerified
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
        border: Border.all(
          color: isVerified ? AppColors.success : AppColors.error,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with status
          Row(
            children: [
              Icon(
                isVerified ? Icons.check_circle : Icons.error,
                color: isVerified ? AppColors.success : AppColors.error,
                size: 24,
              ),
              const SizedBox(width: DesignTokens.space12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isVerified
                          ? 'Profile Match Successful'
                          : 'Profile Match Failed',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: isVerified ? AppColors.success : AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Match Score: ${result.matchPercentage}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: isVerified ? AppColors.success : AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: DesignTokens.space16),

          // Match details
          ...result.matches.entries.map((entry) {
            final fieldName = _formatFieldName(entry.key);
            final isMatched = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: DesignTokens.space8),
              child: Row(
                children: [
                  Icon(
                    isMatched ? Icons.check : Icons.close,
                    color: isMatched ? AppColors.success : AppColors.error,
                    size: 16,
                  ),
                  const SizedBox(width: DesignTokens.space8),
                  Text(
                    fieldName,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }),

          // Issues if any
          if (result.issues.isNotEmpty) ...[
            const SizedBox(height: DesignTokens.space16),
            Text(
              'Issues Found:',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: DesignTokens.space8),
            ...result.issues.map(
              (issue) => Padding(
                padding: const EdgeInsets.only(bottom: DesignTokens.space4),
                child: Text(
                  '• $issue',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
