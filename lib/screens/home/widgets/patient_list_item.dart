import 'package:flutter/material.dart';
import '../../../models/fhir_patient.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/design_system/design_tokens.dart';

/// Widget to display a patient in a list
class PatientListItem extends StatelessWidget {
  final FhirPatient patient;
  final VoidCallback? onTap;

  const PatientListItem({
    super.key,
    required this.patient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: DesignTokens.space12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.space16),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  _getInitials(patient.displayName),
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              
              const SizedBox(width: DesignTokens.space16),
              
              // Patient info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.displayName,
                      style: AppTextStyles.cardTitle,
                    ),
                    const SizedBox(height: DesignTokens.space4),
                    
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: DesignTokens.space4),
                        Text(
                          _formatGender(patient.gender),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        
                        if (patient.birthDate != null) ...[
                          const SizedBox(width: DesignTokens.space12),
                          Icon(
                            Icons.cake_outlined,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: DesignTokens.space4),
                          Text(
                            _formatAge(patient.birthDate!),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    
                    if (patient.telecom?.isNotEmpty == true) ...[
                      const SizedBox(height: DesignTokens.space4),
                      Row(
                        children: [
                          Icon(
                            _getContactIcon(patient.telecom!.first.system),
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: DesignTokens.space4),
                          Expanded(
                            child: Text(
                              patient.telecom!.first.value ?? '',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              
              // Status indicator
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignTokens.space8,
                  vertical: DesignTokens.space4,
                ),
                decoration: BoxDecoration(
                  color: patient.active == true 
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusSmall),
                ),
                child: Text(
                  patient.active == true ? 'Active' : 'Inactive',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: patient.active == true 
                        ? AppColors.success
                        : AppColors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              
              const SizedBox(width: DesignTokens.space8),
              
              // Arrow icon
              Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  String _formatGender(String? gender) {
    if (gender == null) return 'Unknown';
    return gender[0].toUpperCase() + gender.substring(1).toLowerCase();
  }

  String _formatAge(String birthDate) {
    try {
      final birth = DateTime.parse(birthDate);
      final now = DateTime.now();
      final age = now.year - birth.year;
      final hasHadBirthday = now.month > birth.month || 
          (now.month == birth.month && now.day >= birth.day);
      
      return '${hasHadBirthday ? age : age - 1} years';
    } catch (e) {
      return 'Unknown age';
    }
  }

  IconData _getContactIcon(String? system) {
    switch (system?.toLowerCase()) {
      case 'phone':
        return Icons.phone_outlined;
      case 'email':
        return Icons.email_outlined;
      case 'fax':
        return Icons.fax_outlined;
      default:
        return Icons.contact_phone_outlined;
    }
  }
}
