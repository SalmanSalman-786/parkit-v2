enum VehicleValidationResult {
  valid,
 special,
  invalid,
}

class VehicleNumberValidator {
  static VehicleValidationResult validate(String input) {
    final vehicle = input
        .toUpperCase()
        .replaceAll(" ", "")
        .replaceAll("-", "");

    // Too short or too long
    if (vehicle.length < 4 || vehicle.length > 15) {
      return VehicleValidationResult.invalid;
    }

    // Only letters and numbers allowed
    if (!RegExp(r'^[A-Z0-9]+$').hasMatch(vehicle)) {
      return VehicleValidationResult.invalid;
    }

    // Standard Indian registration number
    final standard =
        RegExp(r'^[A-Z]{2}[0-9]{1,2}[A-Z]{1,3}[0-9]{1,4}$');

    if (standard.hasMatch(vehicle)) {
      return VehicleValidationResult.valid;
    }

    // Doesn't match standard but still looks reasonable
    return VehicleValidationResult.special;
  }
}