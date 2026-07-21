import 'package:flutter/material.dart';
import '../utils/vehicle_number_validator.dart';

class OCRConfirmationDialog extends StatefulWidget {
  final String vehicleNumber;

  const OCRConfirmationDialog({super.key, required this.vehicleNumber});

  @override
  State<OCRConfirmationDialog> createState() => _OCRConfirmationDialogState();
}

class _OCRConfirmationDialogState extends State<OCRConfirmationDialog> {
  late TextEditingController controller;

  @override
  void initState() {
    super.initState();

    controller = TextEditingController(text: widget.vehicleNumber);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validation = VehicleNumberValidator.validate(controller.text);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      title: const Row(
        children: [
          Icon(Icons.document_scanner, color: Colors.green),
          SizedBox(width: 8),
          Text("Confirm Vehicle"),
        ],
      ),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Please verify the detected vehicle number."),

          const SizedBox(height: 18),

          TextField(
            controller: controller,

            autofocus: true,

            onChanged: (_) {
              setState(() {});
            },

            textCapitalization: TextCapitalization.characters,

            decoration: InputDecoration(
              labelText: "Vehicle Number",

              prefixIcon: const Icon(Icons.directions_car),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 12),

          if (validation != VehicleValidationResult.valid)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: validation == VehicleValidationResult.invalid
                    ? Colors.red.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: validation == VehicleValidationResult.invalid
                      ? Colors.red
                      : Colors.orange,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    validation == VehicleValidationResult.invalid
                        ? Icons.error_outline
                        : Icons.warning_amber_rounded,
                    color: validation == VehicleValidationResult.invalid
                        ? Colors.red
                        : Colors.orange,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      validation == VehicleValidationResult.invalid
                          ? "Invalid vehicle number format.\n\n"
                                "Only letters and numbers are allowed."
                          : "This vehicle number doesn't match the standard Indian registration format.\n\n"
                                "It may belong to a government, temporary, diplomatic, military, or other special vehicle.\n\n"
                                "Please verify it before continuing.",
                      style: TextStyle(
                        color: validation == VehicleValidationResult.invalid
                            ? Colors.red
                            : Colors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),

      actions: [
        TextButton.icon(
          onPressed: () {
            Navigator.pop(context, null);
          },

          icon: const Icon(Icons.refresh),

          label: const Text("Retake"),
        ),

        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),

          onPressed: validation == VehicleValidationResult.invalid
              ? null
              : () {
                  Navigator.pop(
                    context,
                    controller.text
                        .trim()
                        .toUpperCase()
                        .replaceAll(" ", "")
                        .replaceAll("-", ""),
                  );
                },

          icon: const Icon(Icons.check),

          label: const Text("Continue"),
        ),
      ],
    );
  }
}
