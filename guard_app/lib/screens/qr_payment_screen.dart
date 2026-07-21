import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:guard_app/services/socket_service.dart';
import 'dart:async';
import 'package:guard_app/services/api_service.dart';
import 'package:guard_app/utils/app_logger.dart';

class QRPaymentScreen extends StatefulWidget {
  final String bookingId;
  final String qrUrl;
  final double amount;

  const QRPaymentScreen({
    super.key,
    required this.bookingId,
    required this.qrUrl,
    required this.amount,
  });

  @override
  State<QRPaymentScreen> createState() => _QRPaymentScreenState();
}

class _QRPaymentScreenState extends State<QRPaymentScreen> {
  Timer? _paymentTimer;
  bool _paymentHandled = false;
  bool _checkingPayment = false;
  @override
  void initState() {
    super.initState();

    AppLogger.info("Subscribing to payment topic: ${widget.bookingId}");

    SocketService.subscribe("/topic/payment/${widget.bookingId}", (message) {
      AppLogger.info("Payment event: $message");

      if (message == "PAYMENT_SUCCESS") {
        if (_paymentHandled || !mounted) return;

        _paymentHandled = true;

        _paymentTimer?.cancel();
        AppLogger.info("Payment completed via WebSocket");

        Navigator.of(context).pop(true);
      }
    });

    _paymentTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => checkPaymentStatus(),
    );
  }

  Future<void> checkPaymentStatus() async {
    if (_checkingPayment || _paymentHandled) return;

    _checkingPayment = true;
    try {
      bool paid = await ApiService.isPaymentCompleted(widget.bookingId);

      if (paid) {
        if (_paymentHandled || !mounted) return;

        _paymentHandled = true;

        _paymentTimer?.cancel();

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Payment Successful")));

        Navigator.of(context).pop(true);
      }
    } catch (e, stackTrace) {
      AppLogger.error("Payment status check failed", e, stackTrace);
    } finally {
      _checkingPayment = false;
    }
  }

  @override
  void dispose() {
    _paymentHandled = true;

    _paymentTimer?.cancel();
    _paymentTimer = null;

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(title: const Text("Scan to Pay"), centerTitle: true),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Customer Scan & Pay",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 30),

                  QrImageView(
                    data: widget.qrUrl,
                    version: QrVersions.auto,
                    size: 220,
                  ),

                  const SizedBox(height: 30),

                  Text(
                    "₹${widget.amount.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const CircularProgressIndicator(),

                  const SizedBox(height: 15),

                  const Text(
                    "Waiting for payment...",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "Customer should scan this QR using any UPI app.\n\n"
                    "This screen will close automatically after successful payment.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "Booking ID",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    widget.bookingId,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
