import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class ManualDataEntryScreen extends StatefulWidget {
  final Map<String, String> extractedData;
  final Function(Map<String, String>) onDataEntered;

  const ManualDataEntryScreen({
    super.key,
    required this.extractedData,
    required this.onDataEntered,
  });

  @override
  State<ManualDataEntryScreen> createState() => _ManualDataEntryScreenState();
}

class _ManualDataEntryScreenState extends State<ManualDataEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  final _documentNumberController = TextEditingController();
  final _nationalityController = TextEditingController();
  
  String _selectedGender = 'Male';
  final List<String> _genderOptions = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    _prefillData();
  }

  void _prefillData() {
    // Pre-fill with any extracted data
    _nameController.text = widget.extractedData['name'] ?? '';
    _dobController.text = widget.extractedData['dateOfBirth'] ?? '';
    _documentNumberController.text = widget.extractedData['documentNumber'] ?? '';
    _nationalityController.text = widget.extractedData['nationality'] ?? '';
    
    // Set gender if available
    final extractedGender = widget.extractedData['gender'];
    if (extractedGender != null && _genderOptions.contains(extractedGender)) {
      _selectedGender = extractedGender;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _documentNumberController.dispose();
    _nationalityController.dispose();
    super.dispose();
  }

  void _submitData() {
    if (_formKey.currentState?.validate() ?? false) {
      final manualData = {
        'name': _nameController.text.trim(),
        'dateOfBirth': _dobController.text.trim(),
        'gender': _selectedGender,
        'documentNumber': _documentNumberController.text.trim(),
        'nationality': _nationalityController.text.trim(),
        'extractionMethod': 'manual_entry',
      };
      
      widget.onDataEntered(manualData);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Enter Document Details',
          style: AppTextStyles.h5.copyWith(color: AppColors.textPrimary),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.space24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info message
                Container(
                  padding: const EdgeInsets.all(DesignTokens.space16),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
                    border: Border.all(color: AppColors.info.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.info, size: 20),
                      const SizedBox(width: DesignTokens.space8),
                      Expanded(
                        child: Text(
                          'Please enter your document details manually. This information will be used for verification.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.info,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: DesignTokens.space24),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Full Name
                        Text(
                          'Full Name *',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space8),
                        CustomTextField(
                          controller: _nameController,
                          hintText: 'Enter your full name as shown on document',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Full name is required';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: DesignTokens.space20),

                        // Date of Birth
                        Text(
                          'Date of Birth *',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space8),
                        CustomTextField(
                          controller: _dobController,
                          hintText: 'DD/MM/YYYY',
                          keyboardType: TextInputType.datetime,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Date of birth is required';
                            }
                            // Basic date format validation
                            final dateRegex = RegExp(r'^\d{1,2}[/-]\d{1,2}[/-]\d{4}$');
                            if (!dateRegex.hasMatch(value.trim())) {
                              return 'Please enter date in DD/MM/YYYY format';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: DesignTokens.space20),

                        // Gender
                        Text(
                          'Gender *',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignTokens.space16,
                            vertical: DesignTokens.space4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedGender,
                              isExpanded: true,
                              items: _genderOptions.map((String gender) {
                                return DropdownMenuItem<String>(
                                  value: gender,
                                  child: Text(gender),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    _selectedGender = newValue;
                                  });
                                }
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: DesignTokens.space20),

                        // Document Number
                        Text(
                          'Document Number',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space8),
                        CustomTextField(
                          controller: _documentNumberController,
                          hintText: 'Enter document number (optional)',
                        ),

                        const SizedBox(height: DesignTokens.space20),

                        // Nationality
                        Text(
                          'Nationality',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space8),
                        CustomTextField(
                          controller: _nationalityController,
                          hintText: 'Enter nationality (optional)',
                        ),

                        const SizedBox(height: DesignTokens.space32),
                      ],
                    ),
                  ),
                ),

                // Submit Button
                CustomButton(
                  text: 'Continue with Manual Entry',
                  onPressed: _submitData,
                  variant: ButtonVariant.primary,
                ),

                const SizedBox(height: DesignTokens.space16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
