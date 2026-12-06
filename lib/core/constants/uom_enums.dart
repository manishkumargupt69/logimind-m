enum WeightUnit {
  ton('ton', 'Ton (Tonne / MT)', 'TON', 0.001, 1000.0),
  kg('kg', 'KG (Kilogram)', 'KG', 1.0, 1.0),
  qtl('qtl', 'Quintal (QTL)', 'QTL', 0.01, 100.0),
  g('g', 'Gram (G)', 'G', 1000.0, 0.001),
  lb('lb', 'Pound (LB)', 'LB', 2.20462262, 0.45359237);

  final String code;
  final String displayName;
  final String symbol;

  /// Multiplier to convert from base KG to this unit (e.g. kg * 0.001 = ton)
  final double fromBaseKg;

  /// Multiplier to convert from this unit to base KG (e.g. ton * 1000.0 = kg)
  final double toBaseKg;

  const WeightUnit(
    this.code,
    this.displayName,
    this.symbol,
    this.fromBaseKg,
    this.toBaseKg,
  );

  static WeightUnit fromCode(String? code, {WeightUnit fallback = WeightUnit.ton}) {
    if (code == null || code.trim().isEmpty) return fallback;
    final normalized = code.trim().toLowerCase();
    for (final unit in WeightUnit.values) {
      if (unit.code == normalized || unit.symbol.toLowerCase() == normalized) {
        return unit;
      }
    }
    return fallback;
  }

  /// Parses incoming item UOM string flexibly (e.g. 'kg', 'KGS', 'ton', 'MT', 'quintal', etc.)
  static WeightUnit fromIncomingUom(String? raw, {WeightUnit fallback = WeightUnit.kg}) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    final clean = raw.trim().toUpperCase();

    if (clean == 'KG' || clean == 'KGS' || clean == 'KILOGRAM' || clean == 'KILOGRAMS') {
      return WeightUnit.kg;
    }
    if (clean == 'TON' || clean == 'TONNE' || clean == 'TONNES' || clean == 'MT' || clean.contains('TON')) {
      return WeightUnit.ton;
    }
    if (clean == 'QTL' || clean == 'QUINTAL' || clean == 'QUINTALS') {
      return WeightUnit.qtl;
    }
    if (clean == 'G' || clean == 'GM' || clean == 'GRAM' || clean == 'GRAMS') {
      return WeightUnit.g;
    }
    if (clean == 'LB' || clean == 'LBS' || clean == 'POUND' || clean == 'POUNDS') {
      return WeightUnit.lb;
    }

    return fallback;
  }
}

enum VolumeUnit {
  cft('cft', 'CFT (Cubic Feet)', 'CFT', 1.0, 1.0),
  cbm('cbm', 'CBM (Cubic Meter / M³)', 'CBM', 0.0283168466, 35.3146667),
  cm3('cm3', 'CM3 (Cubic Centimeter / CC)', 'CM3', 28316.8466, 0.0000353147),
  in3('in3', 'IN3 (Cubic Inch)', 'IN3', 1728.0, 0.0005787037);

  final String code;
  final String displayName;
  final String symbol;

  /// Multiplier to convert from base CFT to this unit
  final double fromBaseCft;

  /// Multiplier to convert from this unit to base CFT
  final double toBaseCft;

  const VolumeUnit(
    this.code,
    this.displayName,
    this.symbol,
    this.fromBaseCft,
    this.toBaseCft,
  );

  static VolumeUnit fromCode(String? code, {VolumeUnit fallback = VolumeUnit.cft}) {
    if (code == null || code.trim().isEmpty) return fallback;
    final normalized = code.trim().toLowerCase();
    for (final unit in VolumeUnit.values) {
      if (unit.code == normalized || unit.symbol.toLowerCase() == normalized) {
        return unit;
      }
    }
    return fallback;
  }

  /// Parses incoming volume UOM string flexibly (e.g. 'cft', 'CBM', 'M3', 'cc', etc.)
  static VolumeUnit fromIncomingUom(String? raw, {VolumeUnit fallback = VolumeUnit.cft}) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    final clean = raw.trim().toUpperCase();

    if (clean == 'CFT' || clean == 'CUFT' || clean == 'CU.FT' || clean.contains('FEET')) {
      return VolumeUnit.cft;
    }
    if (clean == 'CBM' || clean == 'M3' || clean == 'M³' || clean == 'CU.M' || clean.contains('METER')) {
      return VolumeUnit.cbm;
    }
    if (clean == 'CM3' || clean == 'CC' || clean.contains('CENTIMETER')) {
      return VolumeUnit.cm3;
    }
    if (clean == 'IN3' || clean == 'CU.IN' || clean.contains('INCH')) {
      return VolumeUnit.in3;
    }

    return fallback;
  }
}

enum DistanceUnit {
  km('km', 'Km (Kilometer)', 'KM', 1.0, 1.0),
  m('m', 'Meter (M)', 'M', 1000.0, 0.001),
  mi('mi', 'Mile (Miles)', 'MI', 0.621371, 1.609344);

  final String code;
  final String displayName;
  final String symbol;

  final double fromBaseKm;
  final double toBaseKm;

  const DistanceUnit(
    this.code,
    this.displayName,
    this.symbol,
    this.fromBaseKm,
    this.toBaseKm,
  );

  static DistanceUnit fromCode(String? code, {DistanceUnit fallback = DistanceUnit.km}) {
    if (code == null || code.trim().isEmpty) return fallback;
    final normalized = code.trim().toLowerCase();
    for (final unit in DistanceUnit.values) {
      if (unit.code == normalized || unit.symbol.toLowerCase() == normalized) {
        return unit;
      }
    }
    return fallback;
  }

  static DistanceUnit fromIncomingUom(String? raw, {DistanceUnit fallback = DistanceUnit.km}) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    final clean = raw.trim().toUpperCase();

    if (clean == 'KM' || clean == 'KILOMETER' || clean == 'KILOMETRE') {
      return DistanceUnit.km;
    }
    if (clean == 'M' || clean == 'METER' || clean == 'METRE') {
      return DistanceUnit.m;
    }
    if (clean == 'MI' || clean == 'MILE' || clean == 'MILES') {
      return DistanceUnit.mi;
    }

    return fallback;
  }
}
