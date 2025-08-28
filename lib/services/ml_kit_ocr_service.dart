import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class MLKitOCRService {
  static final TextRecognizer _textRecognizer = TextRecognizer();

  /// Extract text from image using ML Kit OCR with timeout and better error handling
  static Future<String> extractTextFromImage(String imagePath) async {
    try {
      print('🔍 OCR: Starting text extraction from: $imagePath');

      // Check if file exists
      final file = File(imagePath);
      if (!await file.exists()) {
        throw Exception('Image file not found: $imagePath');
      }

      final inputImage = InputImage.fromFilePath(imagePath);

      // Add timeout to prevent hanging
      final RecognizedText recognizedText = await _textRecognizer
          .processImage(inputImage)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception('OCR processing timed out after 30 seconds');
            },
          );

      print(
        '📝 OCR: Raw text extracted (${recognizedText.text.length} chars):',
      );
      print('📝 OCR: "${recognizedText.text}"');
      print('📝 OCR: Text blocks found: ${recognizedText.blocks.length}');

      // Log each text block for detailed analysis
      for (int i = 0; i < recognizedText.blocks.length; i++) {
        final block = recognizedText.blocks[i];
        print(
          '📝 OCR: Block $i: "${block.text}" (confidence: ${block.recognizedLanguages})',
        );
      }

      return recognizedText.text;
    } catch (e) {
      print('❌ OCR: Error extracting text: $e');
      return '';
    }
  }

  /// Extract structured data from ID document with enhanced parsing
  static Future<Map<String, String>> extractIDData(String imagePath) async {
    try {
      print('🆔 ID OCR: Starting ID document extraction from: $imagePath');
      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await _textRecognizer.processImage(
        inputImage,
      );

      final extractedData = <String, String>{};

      // Apply character correction before processing
      final correctedText = _applyCharacterCorrection(recognizedText.text);
      final text = correctedText.toUpperCase();
      final lines = text
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .toList();

      print('🆔 ID OCR: Processing ${lines.length} lines of text');
      print('🆔 ID OCR: Original text: "${recognizedText.text}"');
      print('🆔 ID OCR: Corrected text: "$correctedText"');
      print('🆔 ID OCR: Lines found:');
      for (int i = 0; i < lines.length; i++) {
        print('🆔 ID OCR: Line $i: "${lines[i]}"');
      }

      // Extract common ID document fields with enhanced parsing
      for (int i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        print('🔍 ID OCR: Analyzing line $i: "$line"');

        // Extract name (usually appears after "NAME" or similar)
        if (_containsNameKeyword(line) && i + 1 < lines.length) {
          final name = _cleanName(lines[i + 1]);
          extractedData['name'] = name;
          print(
            '✅ ID OCR: Found NAME: "$name" (from line ${i + 1}: "${lines[i + 1]}")',
          );
        }

        // Extract date of birth using enhanced regex
        final dobMatch = _extractDateOfBirth(line);
        if (dobMatch.isNotEmpty) {
          extractedData['dateOfBirth'] = dobMatch;
          print(
            '✅ ID OCR: Found DATE OF BIRTH: "$dobMatch" (from line: "$line")',
          );
        } else {
          // Try enhanced date extraction
          final enhancedDate = _extractDateWithRegex(line);
          if (enhancedDate.isNotEmpty) {
            extractedData['dateOfBirth'] = enhancedDate;
            print(
              '✅ ID OCR: Found DATE OF BIRTH (enhanced): "$enhancedDate" (from line: "$line")',
            );
          }
        }

        // Extract document number
        final docNumber = _extractDocumentNumber(line);
        if (docNumber.isNotEmpty) {
          extractedData['documentNumber'] = docNumber;
          print(
            '✅ ID OCR: Found DOCUMENT NUMBER: "$docNumber" (from line: "$line")',
          );
        }

        // Extract expiry date
        final expiryDate = _extractExpiryDate(line);
        if (expiryDate.isNotEmpty) {
          extractedData['expiryDate'] = expiryDate;
          print(
            '✅ ID OCR: Found EXPIRY DATE: "$expiryDate" (from line: "$line")',
          );
        }

        // Extract nationality
        if (_containsNationalityKeyword(line) && i + 1 < lines.length) {
          final nationality = _cleanText(lines[i + 1]);
          extractedData['nationality'] = nationality;
          print(
            '✅ ID OCR: Found NATIONALITY: "$nationality" (from line ${i + 1}: "${lines[i + 1]}")',
          );
        }

        // Extract address (usually multi-line) using enhanced method
        if (_containsAddressKeyword(line)) {
          final address = _extractFullAddress(lines, i + 1);
          if (address.isNotEmpty) {
            extractedData['address'] = address;
            print('✅ ID OCR: Found ADDRESS: "$address" (from line $i onwards)');
          }
        }
      }

      // If no name found in structured way, try to find it as first meaningful text
      if (!extractedData.containsKey('name')) {
        final possibleName = _findPossibleName(lines);
        if (possibleName.isNotEmpty) {
          extractedData['name'] = possibleName;
          print(
            '✅ ID OCR: Found POSSIBLE NAME: "$possibleName" (fallback method)',
          );
        }
      }

      print('🎯 ID OCR: Raw extraction results:');
      if (extractedData.isEmpty) {
        print('❌ ID OCR: No data extracted from document');
      } else {
        extractedData.forEach((key, value) {
          print('🎯 ID OCR: $key: "$value"');
        });
      }

      // Convert to structured JSON format
      final structuredData = _createStructuredOutput(extractedData);

      print('📋 ID OCR: Structured JSON output:');
      structuredData.forEach((key, value) {
        print('📋 ID OCR: "$key": "$value"');
      });

      return structuredData;
    } catch (e) {
      print('❌ ID OCR: Error extracting ID data: $e');
      return {};
    }
  }

  /// Extract structured data from passport
  static Future<Map<String, String>> extractPassportData(
    String imagePath,
  ) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await _textRecognizer.processImage(
        inputImage,
      );

      final extractedData = <String, String>{};
      final text = recognizedText.text.toUpperCase();
      final lines = text
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .toList();

      // Look for MRZ (Machine Readable Zone) in passport
      final mrzLines = lines
          .where((line) => line.length >= 30 && _isMRZLine(line))
          .toList();

      if (mrzLines.isNotEmpty) {
        // Parse MRZ data
        final mrzData = _parseMRZ(mrzLines);
        extractedData.addAll(mrzData);
      } else {
        // Fallback to general text extraction
        final generalData = await extractIDData(imagePath);
        extractedData.addAll(generalData);
      }

      return extractedData;
    } catch (e) {
      print('Error extracting passport data: $e');
      return {};
    }
  }

  // Helper methods for text processing
  static bool _containsNameKeyword(String line) {
    final nameKeywords = [
      'NAME',
      'FULL NAME',
      'GIVEN NAME',
      'SURNAME',
      'FIRST NAME',
      'LAST NAME',
    ];
    return nameKeywords.any((keyword) => line.contains(keyword));
  }

  static bool _containsNationalityKeyword(String line) {
    final nationalityKeywords = ['NATIONALITY', 'CITIZEN', 'COUNTRY'];
    return nationalityKeywords.any((keyword) => line.contains(keyword));
  }

  static bool _containsAddressKeyword(String line) {
    final addressKeywords = ['ADDRESS', 'RESIDENCE', 'DOMICILE'];
    return addressKeywords.any((keyword) => line.contains(keyword));
  }

  static String _extractDateOfBirth(String line) {
    // Look for date patterns (DD/MM/YYYY, DD-MM-YYYY, DD.MM.YYYY)
    final dateRegex = RegExp(r'\b(\d{1,2})[\/\-\.](\d{1,2})[\/\-\.](\d{4})\b');
    final match = dateRegex.firstMatch(line);
    if (match != null) {
      return '${match.group(3)}-${match.group(2)?.padLeft(2, '0')}-${match.group(1)?.padLeft(2, '0')}';
    }

    // Look for DOB keyword followed by date
    if (line.contains('DOB') || line.contains('DATE OF BIRTH')) {
      final dobMatch = dateRegex.firstMatch(line);
      if (dobMatch != null) {
        return '${dobMatch.group(3)}-${dobMatch.group(2)?.padLeft(2, '0')}-${dobMatch.group(1)?.padLeft(2, '0')}';
      }
    }

    return '';
  }

  static String _extractDocumentNumber(String line) {
    // Look for document number patterns
    if (line.contains('ID') ||
        line.contains('NUMBER') ||
        line.contains('NO.')) {
      final numberRegex = RegExp(r'\b([A-Z0-9]{6,15})\b');
      final match = numberRegex.firstMatch(line);
      if (match != null) {
        return match.group(1) ?? '';
      }
    }
    return '';
  }

  static String _extractExpiryDate(String line) {
    if (line.contains('EXPIRY') ||
        line.contains('EXPIRES') ||
        line.contains('VALID UNTIL')) {
      final dateRegex = RegExp(
        r'\b(\d{1,2})[\/\-\.](\d{1,2})[\/\-\.](\d{4})\b',
      );
      final match = dateRegex.firstMatch(line);
      if (match != null) {
        return '${match.group(3)}-${match.group(2)?.padLeft(2, '0')}-${match.group(1)?.padLeft(2, '0')}';
      }
    }
    return '';
  }

  static String _cleanName(String name) {
    return name.replaceAll(RegExp(r'[^a-zA-Z\s]'), '').trim();
  }

  static String _cleanText(String text) {
    return text.trim();
  }

  static String _extractAddress(List<String> lines, int startIndex) {
    final addressLines = <String>[];
    for (int i = startIndex + 1; i < lines.length && i < startIndex + 4; i++) {
      final line = lines[i].trim();
      if (line.isNotEmpty &&
          !_containsNameKeyword(line) &&
          !_containsNationalityKeyword(line)) {
        addressLines.add(line);
      } else {
        break;
      }
    }
    return addressLines.join(', ');
  }

  static String _findPossibleName(List<String> lines) {
    for (final line in lines) {
      final cleaned = _cleanName(line);
      if (cleaned.length > 3 && cleaned.split(' ').length >= 2) {
        // Likely a name if it has at least 2 words and reasonable length
        return cleaned;
      }
    }
    return '';
  }

  static bool _isMRZLine(String line) {
    // MRZ lines typically contain only uppercase letters, numbers, and < symbols
    return RegExp(r'^[A-Z0-9<]+$').hasMatch(line);
  }

  static Map<String, String> _parseMRZ(List<String> mrzLines) {
    final data = <String, String>{};

    if (mrzLines.length >= 2) {
      final line1 = mrzLines[0];
      final line2 = mrzLines[1];

      // Parse passport number (positions 0-8 in line 2)
      if (line2.length > 8) {
        final passportNumber = line2.substring(0, 9).replaceAll('<', '');
        if (passportNumber.isNotEmpty) {
          data['documentNumber'] = passportNumber;
        }
      }

      // Parse nationality (positions 10-12 in line 2)
      if (line2.length > 12) {
        final nationality = line2.substring(10, 13).replaceAll('<', '');
        if (nationality.isNotEmpty) {
          data['nationality'] = nationality;
        }
      }

      // Parse date of birth (positions 13-18 in line 2)
      if (line2.length > 18) {
        final dobString = line2.substring(13, 19);
        if (dobString.length == 6) {
          final year = '20${dobString.substring(0, 2)}';
          final month = dobString.substring(2, 4);
          final day = dobString.substring(4, 6);
          data['dateOfBirth'] = '$year-$month-$day';
        }
      }

      // Parse expiry date (positions 21-26 in line 2)
      if (line2.length > 26) {
        final expiryString = line2.substring(21, 27);
        if (expiryString.length == 6) {
          final year = '20${expiryString.substring(0, 2)}';
          final month = expiryString.substring(2, 4);
          final day = expiryString.substring(4, 6);
          data['expiryDate'] = '$year-$month-$day';
        }
      }

      // Parse name from line 1 (positions 5 onwards)
      if (line1.length > 5) {
        final nameString = line1.substring(5).replaceAll('<', ' ').trim();
        if (nameString.isNotEmpty) {
          data['name'] = nameString;
        }
      }
    }

    return data;
  }

  /// Apply character correction for better OCR accuracy
  static String _applyCharacterCorrection(String text) {
    String corrected = text;

    // Character corrections for common OCR mistakes
    corrected = corrected.replaceAll('0', 'O'); // Zero to O
    corrected = corrected.replaceAll('1', 'I'); // One to I
    corrected = corrected.replaceAll('5', 'S'); // Five to S (common in names)
    corrected = corrected.replaceAll('8', 'B'); // Eight to B (common in names)
    corrected = corrected.replaceAll('6', 'G'); // Six to G (common in names)
    corrected = corrected.replaceAll('|', 'I'); // Pipe to I
    corrected = corrected.replaceAll('`', ''); // Remove backticks
    corrected = corrected.replaceAll("'", ''); // Remove single quotes
    corrected = corrected.replaceAll('"', ''); // Remove double quotes

    // Clean up extra spaces
    corrected = corrected.replaceAll(RegExp(r'\s+'), ' ').trim();

    return corrected;
  }

  /// Enhanced name extraction with first/last name separation
  static Map<String, String> _extractNameParts(String fullName) {
    final cleanName = fullName.trim().replaceAll(RegExp(r'\s+'), ' ');
    final nameParts = cleanName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .toList();

    if (nameParts.isEmpty) {
      return {'first_name': '', 'last_name': ''};
    } else if (nameParts.length == 1) {
      return {'first_name': nameParts[0], 'last_name': ''};
    } else if (nameParts.length == 2) {
      return {'first_name': nameParts[0], 'last_name': nameParts[1]};
    } else {
      // More than 2 parts: first name is first part, last name is last part
      return {'first_name': nameParts.first, 'last_name': nameParts.last};
    }
  }

  /// Enhanced date extraction with multiple formats
  static String _extractDateWithRegex(String text) {
    // Try different date patterns
    final patterns = [
      RegExp(r'\b(\d{1,2})[\/\-\.](\d{1,2})[\/\-\.](\d{4})\b'), // DD/MM/YYYY
      RegExp(r'\b(\d{4})[\/\-\.](\d{1,2})[\/\-\.](\d{1,2})\b'), // YYYY/MM/DD
      RegExp(
        r'\b(\d{1,2})\s+(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)\s+(\d{4})\b',
      ), // DD MMM YYYY
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text.toUpperCase());
      if (match != null) {
        if (pattern == patterns[0]) {
          // DD/MM/YYYY format
          return '${match.group(3)}-${match.group(2)?.padLeft(2, '0')}-${match.group(1)?.padLeft(2, '0')}';
        } else if (pattern == patterns[1]) {
          // YYYY/MM/DD format
          return '${match.group(1)}-${match.group(2)?.padLeft(2, '0')}-${match.group(3)?.padLeft(2, '0')}';
        } else if (pattern == patterns[2]) {
          // DD MMM YYYY format
          final monthMap = {
            'JAN': '01',
            'FEB': '02',
            'MAR': '03',
            'APR': '04',
            'MAY': '05',
            'JUN': '06',
            'JUL': '07',
            'AUG': '08',
            'SEP': '09',
            'OCT': '10',
            'NOV': '11',
            'DEC': '12',
          };
          final month = monthMap[match.group(2)] ?? '01';
          return '${match.group(3)}-$month-${match.group(1)?.padLeft(2, '0')}';
        }
      }
    }
    return '';
  }

  /// Enhanced address extraction with multi-line support
  static String _extractFullAddress(List<String> lines, int startIndex) {
    final addressLines = <String>[];
    final addressKeywords = [
      'ADDRESS',
      'ADDR',
      'RESIDENCE',
      'DOMICILE',
      'STREET',
      'ROAD',
      'AVE',
      'AVENUE',
    ];

    // Look for address starting from the keyword line
    for (int i = startIndex; i < lines.length && i < startIndex + 5; i++) {
      final line = lines[i].trim();

      // Skip if line contains other field keywords
      if (_containsNameKeyword(line) ||
          _containsNationalityKeyword(line) ||
          line.contains('DOB') ||
          line.contains('EXPIRY')) {
        break;
      }

      // Add line if it looks like address content
      if (line.isNotEmpty &&
          (i == startIndex || // First line after keyword
              line.contains(RegExp(r'\d')) || // Contains numbers
              line.length > 10)) {
        // Reasonable length
        addressLines.add(line);
      }
    }

    return addressLines.join(', ');
  }

  /// Create structured JSON output
  static Map<String, String> _createStructuredOutput(
    Map<String, String> rawData,
  ) {
    final output = <String, String>{};

    // Extract and separate name
    if (rawData.containsKey('name') && rawData['name']!.isNotEmpty) {
      final nameParts = _extractNameParts(rawData['name']!);
      output['first_name'] = nameParts['first_name'] ?? '';
      output['last_name'] = nameParts['last_name'] ?? '';
    } else {
      output['first_name'] = '';
      output['last_name'] = '';
    }

    // Date of birth
    output['date_of_birth'] = rawData['dateOfBirth'] ?? '';

    // Address
    output['address'] = rawData['address'] ?? '';

    // Additional fields for completeness
    output['document_number'] = rawData['documentNumber'] ?? '';
    output['expiry_date'] = rawData['expiryDate'] ?? '';
    output['nationality'] = rawData['nationality'] ?? '';

    return output;
  }

  /// Dispose resources
  static Future<void> dispose() async {
    await _textRecognizer.close();
  }
}
