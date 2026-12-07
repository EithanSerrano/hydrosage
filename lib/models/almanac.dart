/// Almanac content models: crop profiles and crop-health conditions.
library;

class Range {
  const Range(this.min, this.max);
  final double min;
  final double max;

  bool contains(double v) => v >= min && v <= max;

  String format({int digits = 1, String unit = ''}) =>
      '${min.toStringAsFixed(digits)}–${max.toStringAsFixed(digits)}$unit';
}

/// Optimal growing parameters for a crop (manuscript Table 2).
class CropParameters {
  const CropParameters({
    required this.airTemp,
    required this.waterTemp,
    required this.ph,
    required this.ecEarly,
    required this.ecLate,
  });

  final Range airTemp; // °C
  final Range waterTemp; // °C
  final Range ph;
  final Range ecEarly; // mS/cm
  final Range ecLate; // mS/cm
}

enum NutrientDemand { low, medium, high }

class CropProfile {
  const CropProfile({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.shortDescription,
    required this.summary,
    required this.overview,
    required this.overviewBullets,
    required this.overviewFooter,
    required this.cultivation,
    required this.parameters,
    required this.nutrientDemand,
    required this.daysGerminate,
    required this.daysTransplant,
    required this.daysHarvest,
    this.image,
    this.thumbnail,
    this.active = true,
  });

  final String id;
  final String name;
  final String scientificName;
  final String shortDescription;
  final String summary;
  final String overview;
  final List<String> overviewBullets;
  final String overviewFooter;
  final List<String> cultivation;
  final CropParameters parameters;
  final NutrientDemand nutrientDemand;
  final int daysGerminate;
  final int daysTransplant;
  final int daysHarvest;
  final String? image;
  final String? thumbnail;
  final bool active;

  CropProfile copyWith({bool? active}) => CropProfile(
    id: id,
    name: name,
    scientificName: scientificName,
    shortDescription: shortDescription,
    summary: summary,
    overview: overview,
    overviewBullets: overviewBullets,
    overviewFooter: overviewFooter,
    cultivation: cultivation,
    parameters: parameters,
    nutrientDemand: nutrientDemand,
    daysGerminate: daysGerminate,
    daysTransplant: daysTransplant,
    daysHarvest: daysHarvest,
    image: image,
    thumbnail: thumbnail,
    active: active ?? this.active,
  );
}

enum ConditionType {
  healthy('Healthy'),
  nutrientDeficiency('Nutrient Deficiency'),
  disease('Common Disease'),
  physiologicalDisorder('Physiological Disorder');

  const ConditionType(this.label);
  final String label;
}

/// A crop-health condition the classifier can output (manuscript Table 3).
class CropCondition {
  const CropCondition({
    required this.id,
    required this.name,
    required this.type,
    required this.summary,
    required this.overview,
    required this.overviewBullets,
    required this.causes,
    required this.treatment,
    required this.couldLeadTo,
    required this.treatSteps,
    this.image,
  });

  final String id;
  final String name;
  final ConditionType type;

  /// One-sentence definition (info box and list row).
  final String summary;
  final String overview;
  final List<String> overviewBullets;
  final List<String> causes;
  final List<String> treatment;

  /// Short consequences shown on the Results screen.
  final List<String> couldLeadTo;

  /// Short treatment steps shown on the Results screen.
  final List<String> treatSteps;
  final String? image;

  bool get isHealthy => type == ConditionType.healthy;
}
