import 'dart:math';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../entities/test_analysis_result.dart';

class AIColorAnalyzerService {
  /// Main Entry Point: Analyzes uploaded image byte array for a given test kit ID
  static Future<TestAnalysisResult> analyzeTestPhoto({
    required Uint8List imageBytes,
    required String kitType, // e.g., 'kit-alcohol-01', 'NIK_KIT_A', 'NIK_KIT_G', 'NIK_KIT_U', 'NIK_KIT_E'
  }) async {
    final img.Image? decodedImage = img.decodeImage(imageBytes);
    if (decodedImage == null) {
      return _buildErrorResult('Failed to decode image bytes.');
    }

    // 1. Quality & Ambient Light Check
    final warnings = <String>[];
    final avgColor = _calculateAverageRGB(decodedImage, 0, 0, decodedImage.width, decodedImage.height);
    final labColor = _rgbToLab(avgColor.r, avgColor.g, avgColor.b);

    if (labColor.l < 18.0) {
      warnings.add('IMAGE TOO DARK: Low ambient light detected (L* = ${labColor.l.toStringAsFixed(1)}).');
    } else if (labColor.l > 92.0) {
      warnings.add('GLARE DETECTED: High specular reflection on pouch/vial.');
    }

    if (warnings.isNotEmpty && (labColor.l < 10.0 || labColor.l > 96.0)) {
      return TestAnalysisResult(
        status: TestStatus.inconclusive,
        confidenceScore: 0.0,
        detectedSubstance: 'Unknown (Lighting Failure)',
        primaryColorHex: _rgbToHex(avgColor.r, avgColor.g, avgColor.b),
        lightness: labColor.l,
        analysisSummary: 'Image quality is too poor for legally defensible automated analysis.',
        warnings: warnings,
      );
    }

    // 2. Kit-Specific Algorithmic Routing
    switch (kitType.toLowerCase()) {
      case 'kit-alcohol-01':
        return _analyzeAlcoholStrip(decodedImage, labColor, warnings);
      case 'nik_kit_a':
      case 'nik-kit-a':
      case 'marquis':
        return _analyzeNikKitA(decodedImage, labColor, warnings);
      case 'nik_kit_g':
      case 'nik-kit-g':
      case 'scott_cocaine':
        return _analyzeBiphaseScottReagent(decodedImage, warnings);
      case 'nik_kit_u':
      case 'nik-kit-u':
      case 'simons':
        return _analyzeNikKitU(decodedImage, labColor, warnings);
      case 'nik_kit_e':
      case 'nik-kit-e':
      case 'ehrlich':
        return _analyzeNikKitE(decodedImage, labColor, warnings);
      default:
        return _analyzeGenericReagent(decodedImage, labColor, warnings);
    }
  }

  // --- KIT ANALYZERS ---

  /// Field Alcohol Test Strips (kit-alcohol-01)
  static TestAnalysisResult _analyzeAlcoholStrip(img.Image image, _LABColor lab, List<String> warnings) {
    final hsv = _rgbToHsv(image);
    final hexColor = _rgbToHexFromImage(image);

    // Positive: Light Green-Gray to Cobalt Blue (Hue: 140° - 240°)
    if (hsv.hue >= 140 && hsv.hue <= 240 && hsv.saturation > 0.20) {
      double bacEst = min(0.30, ((hsv.saturation - 0.20) / 0.80) * 0.30);
      return TestAnalysisResult(
        status: TestStatus.positive,
        confidenceScore: 0.92,
        detectedSubstance: 'Ethanol / Alcohol (Est. BAC: ${bacEst.toStringAsFixed(2)}%)',
        primaryColorHex: hexColor,
        lightness: lab.l,
        analysisSummary: 'Characteristic blue/greenish-blue color shift detected on active reaction pad.',
        warnings: warnings,
      );
    }
    // Negative: Yellow / Pale Off-white
    else if ((hsv.hue >= 35 && hsv.hue <= 80) && hsv.saturation < 0.35) {
      return TestAnalysisResult(
        status: TestStatus.negative,
        confidenceScore: 0.95,
        detectedSubstance: 'None Detected',
        primaryColorHex: hexColor,
        lightness: lab.l,
        analysisSummary: 'Pad retains native off-white/yellowish unreacted state.',
        warnings: warnings,
      );
    }

    return TestAnalysisResult(
      status: TestStatus.inconclusive,
      confidenceScore: 0.40,
      detectedSubstance: 'Inconclusive Reaction',
      primaryColorHex: hexColor,
      lightness: lab.l,
      analysisSummary: 'No characteristic reaction observed for targeted alcohol threshold.',
      warnings: warnings..add('Color does not match baseline positive or negative swatches.'),
    );
  }

  /// NIK Kit A (Marquis Reagent) - Opiates, Amphetamines, MDMA
  static TestAnalysisResult _analyzeNikKitA(img.Image image, _LABColor lab, List<String> warnings) {
    final hsv = _rgbToHsv(image);
    final hexColor = _rgbToHexFromImage(image);

    // Dark Purple / Black -> Opiates or MDMA
    if (hsv.hue >= 260 && hsv.hue <= 320 && lab.l < 45) {
      return TestAnalysisResult(
        status: TestStatus.positive,
        confidenceScore: 0.91,
        detectedSubstance: 'Opiates / Heroin / MDMA Derivative',
        primaryColorHex: hexColor,
        lightness: lab.l,
        analysisSummary: 'Deep violet/purple color transition detected.',
        warnings: warnings,
      );
    }
    // Orange to Red-Brown -> Amphetamines
    if (hsv.hue >= 10 && hsv.hue <= 40 && hsv.saturation > 0.4) {
      return TestAnalysisResult(
        status: TestStatus.positive,
        confidenceScore: 0.88,
        detectedSubstance: 'Amphetamine / Methamphetamine (Requires Kit U)',
        primaryColorHex: hexColor,
        lightness: lab.l,
        analysisSummary: 'Orange-red reaction detected. Secondary test (Kit U) recommended.',
        warnings: warnings,
      );
    }
    // Unreacted Clear/Pale Straw
    if (lab.l > 70 && hsv.saturation < 0.25) {
      return TestAnalysisResult(
        status: TestStatus.negative,
        confidenceScore: 0.94,
        detectedSubstance: 'None Detected',
        primaryColorHex: hexColor,
        lightness: lab.l,
        analysisSummary: 'No characteristic reaction observed for targeted substance.',
        warnings: warnings,
      );
    }

    return TestAnalysisResult(
      status: TestStatus.inconclusive,
      confidenceScore: 0.35,
      detectedSubstance: 'Inconclusive',
      primaryColorHex: hexColor,
      lightness: lab.l,
      analysisSummary: 'Ambiguous color shift detected.',
      warnings: warnings,
    );
  }

  /// NIK Kit G (Modified Scott Reagent) - Cocaine / Biphase Layer Analysis
  static TestAnalysisResult _analyzeBiphaseScottReagent(img.Image image, List<String> warnings) {
    int h = image.height;
    int w = image.width;

    final topRgb = _calculateAverageRGB(image, 0, 0, w, (h * 0.25).round());
    final botRgb = _calculateAverageRGB(image, 0, (h * 0.75).round(), w, (h * 0.25).round());

    final topHsv = _singleRgbToHsv(topRgb.r, topRgb.g, topRgb.b);
    final botHsv = _singleRgbToHsv(botRgb.r, botRgb.g, botRgb.b);

    final topHex = _rgbToHex(topRgb.r, topRgb.g, topRgb.b);
    final botHex = _rgbToHex(botRgb.r, botRgb.g, botRgb.b);

    bool isTopPink = (topHsv.hue >= 315 || topHsv.hue <= 10) && topHsv.saturation > 0.15;
    bool isBottomBlue = (botHsv.hue >= 185 && botHsv.hue <= 240) && botHsv.saturation > 0.30;

    if (isTopPink && isBottomBlue) {
      return TestAnalysisResult(
        status: TestStatus.positive,
        confidenceScore: 0.96,
        detectedSubstance: 'Cocaine / Crack / Freebase',
        primaryColorHex: botHex,
        topLayerHex: topHex,
        bottomLayerHex: botHex,
        lightness: 50.0,
        analysisSummary: 'Biphase separation confirmed: Pink upper layer over Cobalt Blue lower solvent layer.',
        warnings: warnings,
      );
    }

    return TestAnalysisResult(
      status: TestStatus.negative,
      confidenceScore: 0.89,
      detectedSubstance: 'None Detected',
      primaryColorHex: botHex,
      topLayerHex: topHex,
      bottomLayerHex: botHex,
      lightness: 50.0,
      analysisSummary: 'Failed to verify required pink-over-blue biphase separation layer.',
      warnings: warnings,
    );
  }

  /// NIK Kit U (Simon's Reagent) - Secondary Amines (Meth / MDMA)
  static TestAnalysisResult _analyzeNikKitU(img.Image image, _LABColor lab, List<String> warnings) {
    final hsv = _rgbToHsv(image);
    final hexColor = _rgbToHexFromImage(image);

    if (hsv.hue >= 195 && hsv.hue <= 245 && hsv.saturation > 0.35) {
      return TestAnalysisResult(
        status: TestStatus.positive,
        confidenceScore: 0.94,
        detectedSubstance: 'Methamphetamine / MDMA',
        primaryColorHex: hexColor,
        lightness: lab.l,
        analysisSummary: 'Intense cobalt blue shift indicates presence of secondary amines.',
        warnings: warnings,
      );
    }

    if (hsv.hue <= 30 || hsv.hue >= 340) {
      return TestAnalysisResult(
        status: TestStatus.negative,
        confidenceScore: 0.91,
        detectedSubstance: 'Amphetamine (Primary Amine) / Negative',
        primaryColorHex: hexColor,
        lightness: lab.l,
        analysisSummary: 'Pink/Red color shift indicates amphetamine or unreacted state.',
        warnings: warnings,
      );
    }

    return TestAnalysisResult(
      status: TestStatus.inconclusive,
      confidenceScore: 0.45,
      detectedSubstance: 'Inconclusive',
      primaryColorHex: hexColor,
      lightness: lab.l,
      analysisSummary: 'No characteristic blue reaction observed for targeted substance.',
      warnings: warnings,
    );
  }

  /// NIK Kit E (Ehrlich's Reagent) - LSD / Indole derivatives
  static TestAnalysisResult _analyzeNikKitE(img.Image image, _LABColor lab, List<String> warnings) {
    final hsv = _rgbToHsv(image);
    final hexColor = _rgbToHexFromImage(image);

    if (hsv.hue >= 255 && hsv.hue <= 315 && hsv.saturation > 0.25) {
      return TestAnalysisResult(
        status: TestStatus.positive,
        confidenceScore: 0.90,
        detectedSubstance: 'LSD / Indole Derivative',
        primaryColorHex: hexColor,
        lightness: lab.l,
        analysisSummary: 'Bright purple/lavender color shift detected.',
        warnings: warnings,
      );
    }

    return TestAnalysisResult(
      status: TestStatus.negative,
      confidenceScore: 0.93,
      detectedSubstance: 'None Detected',
      primaryColorHex: hexColor,
      lightness: lab.l,
      analysisSummary: 'Reagent remains colorless or pale straw yellow.',
      warnings: warnings,
    );
  }

  static TestAnalysisResult _analyzeGenericReagent(img.Image image, _LABColor lab, List<String> warnings) {
    final hexColor = _rgbToHexFromImage(image);
    return TestAnalysisResult(
      status: TestStatus.inconclusive,
      confidenceScore: 0.50,
      detectedSubstance: 'Generic Presumptive Screen',
      primaryColorHex: hexColor,
      lightness: lab.l,
      analysisSummary: 'Generic analysis complete. Manual officer verification required.',
      warnings: warnings..add('Kit profile not explicitly defined in AI routing matrix.'),
    );
  }

  // --- MATH & COLOR SPACE CONVERTERS ---

  static _RGBColor _calculateAverageRGB(img.Image imgData, int startX, int startY, int width, int height) {
    int totalR = 0, totalG = 0, totalB = 0, count = 0;
    int endX = min(startX + width, imgData.width);
    int endY = min(startY + height, imgData.height);

    for (int y = startY; y < endY; y += 2) {
      for (int x = startX; x < endX; x += 2) {
        final pixel = imgData.getPixel(x, y);
        totalR += pixel.r.toInt();
        totalG += pixel.g.toInt();
        totalB += pixel.b.toInt();
        count++;
      }
    }
    if (count == 0) return _RGBColor(128, 128, 128);

    // Uses integer division (~/) to avoid double-to-int conversion errors
    return _RGBColor(totalR ~/ count, totalG ~/ count, totalB ~/ count);
  }

  static _HSVColor _rgbToHsv(img.Image image) {
    final avg = _calculateAverageRGB(image, 0, 0, image.width, image.height);
    return _singleRgbToHsv(avg.r, avg.g, avg.b);
  }

  static _HSVColor _singleRgbToHsv(int r, int g, int b) {
    double rd = r / 255.0;
    double gd = g / 255.0;
    double bd = b / 255.0;

    double maxVal = max(rd, max(gd, bd));
    double minVal = min(rd, min(gd, bd));
    double delta = maxVal - minVal;

    double hue = 0.0;
    if (delta != 0) {
      if (maxVal == rd) {
        hue = 60 * (((gd - bd) / delta) % 6);
      } else if (maxVal == gd) {
        hue = 60 * (((bd - rd) / delta) + 2);
      } else {
        hue = 60 * (((rd - gd) / delta) + 4);
      }
    }
    if (hue < 0) hue += 360;

    double saturation = (maxVal == 0) ? 0.0 : (delta / maxVal);
    return _HSVColor(hue, saturation, maxVal);
  }

  static _LABColor _rgbToLab(int r, int g, int b) {
    double rL = r / 255.0;
    double gL = g / 255.0;
    double bL = b / 255.0;

    rL = (rL > 0.04045) ? pow((rL + 0.055) / 1.055, 2.4).toDouble() : (rL / 12.92);
    gL = (gL > 0.04045) ? pow((gL + 0.055) / 1.055, 2.4).toDouble() : (gL / 12.92);
    bL = (bL > 0.04045) ? pow((bL + 0.055) / 1.055, 2.4).toDouble() : (bL / 12.92);

    double x = (rL * 0.4124 + gL * 0.3576 + bL * 0.1805) / 0.95047;
    double y = (rL * 0.2126 + gL * 0.7152 + bL * 0.0722) / 1.00000;
    double z = (rL * 0.0193 + gL * 0.1192 + bL * 0.9505) / 1.08883;

    x = (x > 0.008856) ? pow(x, 1 / 3).toDouble() : (7.787 * x) + (16 / 116);
    y = (y > 0.008856) ? pow(y, 1 / 3).toDouble() : (7.787 * y) + (16 / 116);
    z = (z > 0.008856) ? pow(z, 1 / 3).toDouble() : (7.787 * z) + (16 / 116);

    double l = (116 * y) - 16;
    double a = 500 * (x - y);
    double bVal = 200 * (y - z);

    return _LABColor(l, a, bVal);
  }

  static String _rgbToHexFromImage(img.Image image) {
    final avg = _calculateAverageRGB(image, 0, 0, image.width, image.height);
    return _rgbToHex(avg.r, avg.g, avg.b);
  }

  static String _rgbToHex(int r, int g, int b) {
    return '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}'.toUpperCase();
  }

  static TestAnalysisResult _buildErrorResult(String msg) {
    return TestAnalysisResult(
      status: TestStatus.inconclusive,
      confidenceScore: 0.0,
      detectedSubstance: 'Error',
      primaryColorHex: '#808080',
      lightness: 50.0,
      analysisSummary: msg,
      warnings: [msg],
    );
  }
}

class _RGBColor {
  final int r, g, b;
  _RGBColor(this.r, this.g, this.b);
}

class _HSVColor {
  final double hue, saturation, value;
  _HSVColor(this.hue, this.saturation, this.value);
}

class _LABColor {
  final double l, a, b;
  _LABColor(this.l, this.a, this.b);
}