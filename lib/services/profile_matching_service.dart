import 'dart:math';
import '../blocs/auth/auth_state.dart';

/// Service for matching extracted document data with user profile data
class ProfileMatchingService {
  /// Match extracted document data with user profile
  static ProfileMatchResult matchProfile(
    User user,
    Map<String, String> extractedData,
  ) {
    print('🔍 PROFILE MATCH: Starting profile matching');
    print('🔍 PROFILE MATCH: User - ${user.firstName} ${user.lastName}');
    print('🔍 PROFILE MATCH: DOB - ${user.dateOfBirth}');
    print('🔍 PROFILE MATCH: Extracted data: $extractedData');

    final matches = <String, bool>{};
    final issues = <String>[];
    double totalScore = 0.0;
    int totalChecks = 0;

    // Match First Name
    final extractedFirstName = _extractFirstName(extractedData);
    if (extractedFirstName.isNotEmpty) {
      final nameMatch = _matchNames(user.firstName, extractedFirstName);
      matches['firstName'] = nameMatch;
      totalScore += nameMatch ? 1.0 : 0.0;
      totalChecks++;
      
      if (!nameMatch) {
        issues.add('First name mismatch: Profile "${user.firstName}" vs Document "$extractedFirstName"');
      }
      print('🔍 PROFILE MATCH: First name - Profile: "${user.firstName}", Document: "$extractedFirstName", Match: $nameMatch');
    }

    // Match Last Name
    final extractedLastName = _extractLastName(extractedData);
    if (extractedLastName.isNotEmpty) {
      final nameMatch = _matchNames(user.lastName, extractedLastName);
      matches['lastName'] = nameMatch;
      totalScore += nameMatch ? 1.0 : 0.0;
      totalChecks++;
      
      if (!nameMatch) {
        issues.add('Last name mismatch: Profile "${user.lastName}" vs Document "$extractedLastName"');
      }
      print('🔍 PROFILE MATCH: Last name - Profile: "${user.lastName}", Document: "$extractedLastName", Match: $nameMatch');
    }

    // Match Date of Birth
    final extractedDob = _extractDateOfBirth(extractedData);
    if (extractedDob != null && user.dateOfBirth != null) {
      final dobMatch = _matchDateOfBirth(user.dateOfBirth!, extractedDob);
      matches['dateOfBirth'] = dobMatch;
      totalScore += dobMatch ? 1.0 : 0.0;
      totalChecks++;
      
      if (!dobMatch) {
        issues.add('Date of birth mismatch: Profile "${_formatDate(user.dateOfBirth!)}" vs Document "${_formatDate(extractedDob)}"');
      }
      print('🔍 PROFILE MATCH: DOB - Profile: "${_formatDate(user.dateOfBirth!)}", Document: "${_formatDate(extractedDob)}", Match: $dobMatch');
    }

    // Calculate overall match score
    final matchScore = totalChecks > 0 ? totalScore / totalChecks : 0.0;
    final isVerified = matchScore >= 0.8 && issues.isEmpty; // 80% match threshold

    print('🔍 PROFILE MATCH: Total score: $totalScore/$totalChecks = ${(matchScore * 100).toStringAsFixed(1)}%');
    print('🔍 PROFILE MATCH: Verification result: $isVerified');

    return ProfileMatchResult(
      isVerified: isVerified,
      matchScore: matchScore,
      matches: matches,
      issues: issues,
      extractedData: extractedData,
    );
  }

  /// Extract first name from document data
  static String _extractFirstName(Map<String, String> data) {
    // Try different field names that might contain first name
    final possibleFields = ['firstName', 'givenName', 'name', 'fullName'];
    
    for (final field in possibleFields) {
      final value = data[field];
      if (value != null && value.isNotEmpty) {
        // If it's a full name, extract first part
        if (field == 'name' || field == 'fullName') {
          final parts = value.trim().split(' ');
          return parts.isNotEmpty ? parts.first : '';
        }
        return value.trim();
      }
    }
    
    return '';
  }

  /// Extract last name from document data
  static String _extractLastName(Map<String, String> data) {
    // Try different field names that might contain last name
    final possibleFields = ['lastName', 'surname', 'familyName'];
    
    for (final field in possibleFields) {
      final value = data[field];
      if (value != null && value.isNotEmpty) {
        return value.trim();
      }
    }
    
    // Try to extract from full name
    final fullName = data['name'] ?? data['fullName'];
    if (fullName != null && fullName.isNotEmpty) {
      final parts = fullName.trim().split(' ');
      return parts.length > 1 ? parts.last : '';
    }
    
    return '';
  }

  /// Extract date of birth from document data
  static DateTime? _extractDateOfBirth(Map<String, String> data) {
    final possibleFields = ['dateOfBirth', 'birthDate', 'dob'];
    
    for (final field in possibleFields) {
      final value = data[field];
      if (value != null && value.isNotEmpty) {
        return _parseDate(value);
      }
    }
    
    return null;
  }

  /// Parse date string into DateTime
  static DateTime? _parseDate(String dateStr) {
    try {
      // Remove any extra whitespace
      dateStr = dateStr.trim();
      
      // Try different date formats
      final formats = [
        RegExp(r'(\d{4})-(\d{2})-(\d{2})'), // YYYY-MM-DD
        RegExp(r'(\d{2})/(\d{2})/(\d{4})'), // MM/DD/YYYY
        RegExp(r'(\d{2})-(\d{2})-(\d{4})'), // MM-DD-YYYY
        RegExp(r'(\d{4})/(\d{2})/(\d{2})'), // YYYY/MM/DD
      ];
      
      for (final format in formats) {
        final match = format.firstMatch(dateStr);
        if (match != null) {
          if (format.pattern.startsWith(r'(\d{4})')) {
            // Year first format
            final year = int.parse(match.group(1)!);
            final month = int.parse(match.group(2)!);
            final day = int.parse(match.group(3)!);
            return DateTime(year, month, day);
          } else {
            // Month/Day first format
            final month = int.parse(match.group(1)!);
            final day = int.parse(match.group(2)!);
            final year = int.parse(match.group(3)!);
            return DateTime(year, month, day);
          }
        }
      }
      
      // Try parsing as ISO string
      return DateTime.parse(dateStr);
    } catch (e) {
      print('🔍 PROFILE MATCH: Failed to parse date "$dateStr": $e');
      return null;
    }
  }

  /// Match two names with fuzzy matching
  static bool _matchNames(String profileName, String documentName) {
    // Normalize names (remove extra spaces, convert to lowercase)
    final profile = profileName.toLowerCase().trim();
    final document = documentName.toLowerCase().trim();
    
    // Exact match
    if (profile == document) return true;
    
    // Check if one contains the other (for middle names, etc.)
    if (profile.contains(document) || document.contains(profile)) return true;
    
    // Simple fuzzy matching based on character similarity
    final similarity = _calculateStringSimilarity(profile, document);
    return similarity >= 0.8; // 80% similarity threshold
  }

  /// Match dates of birth
  static bool _matchDateOfBirth(DateTime profileDob, DateTime documentDob) {
    // Exact match
    if (profileDob.year == documentDob.year &&
        profileDob.month == documentDob.month &&
        profileDob.day == documentDob.day) {
      return true;
    }
    
    // Allow for small differences (OCR errors)
    final dayDiff = (profileDob.day - documentDob.day).abs();
    final monthDiff = (profileDob.month - documentDob.month).abs();
    final yearDiff = (profileDob.year - documentDob.year).abs();
    
    // Allow 1 day difference, same month and year
    if (dayDiff <= 1 && monthDiff == 0 && yearDiff == 0) return true;
    
    // Allow 1 month difference, same year (for month parsing errors)
    if (dayDiff == 0 && monthDiff <= 1 && yearDiff == 0) return true;
    
    return false;
  }

  /// Calculate string similarity using Levenshtein distance
  static double _calculateStringSimilarity(String s1, String s2) {
    if (s1.isEmpty && s2.isEmpty) return 1.0;
    if (s1.isEmpty || s2.isEmpty) return 0.0;
    
    final distance = _levenshteinDistance(s1, s2);
    final maxLength = max(s1.length, s2.length);
    return 1.0 - (distance / maxLength);
  }

  /// Calculate Levenshtein distance between two strings
  static int _levenshteinDistance(String s1, String s2) {
    final matrix = List.generate(
      s1.length + 1,
      (i) => List.generate(s2.length + 1, (j) => 0),
    );

    for (int i = 0; i <= s1.length; i++) {
      matrix[i][0] = i;
    }
    for (int j = 0; j <= s2.length; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= s1.length; i++) {
      for (int j = 1; j <= s2.length; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        matrix[i][j] = [
          matrix[i - 1][j] + 1, // deletion
          matrix[i][j - 1] + 1, // insertion
          matrix[i - 1][j - 1] + cost, // substitution
        ].reduce(min);
      }
    }

    return matrix[s1.length][s2.length];
  }

  /// Format date for display
  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

/// Result of profile matching
class ProfileMatchResult {
  final bool isVerified;
  final double matchScore;
  final Map<String, bool> matches;
  final List<String> issues;
  final Map<String, String> extractedData;

  const ProfileMatchResult({
    required this.isVerified,
    required this.matchScore,
    required this.matches,
    required this.issues,
    required this.extractedData,
  });

  /// Get match percentage as string
  String get matchPercentage => '${(matchScore * 100).toStringAsFixed(1)}%';

  /// Check if specific field matches
  bool isFieldMatched(String field) => matches[field] ?? false;

  /// Get summary of verification result
  String get summary {
    if (isVerified) {
      return 'Identity verified successfully ($matchPercentage match)';
    } else {
      return 'Identity verification failed ($matchPercentage match) - ${issues.length} issue(s) found';
    }
  }
}
