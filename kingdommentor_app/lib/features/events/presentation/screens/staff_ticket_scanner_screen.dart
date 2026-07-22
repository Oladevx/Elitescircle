import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/events/providers/event_provider.dart';
import 'package:go_router/go_router.dart';

class StaffTicketScannerScreen extends ConsumerStatefulWidget {
  const StaffTicketScannerScreen({super.key});

  @override
  ConsumerState<StaffTicketScannerScreen> createState() => _StaffTicketScannerScreenState();
}

class _StaffTicketScannerScreenState extends ConsumerState<StaffTicketScannerScreen> {
  final _qrController = TextEditingController();
  bool _isValidating = false;
  Map<String, dynamic>? _lastScanResult;

  @override
  void dispose() {
    _qrController.dispose();
    super.dispose();
  }

  Future<void> _validateQrToken(String token) async {
    if (token.trim().isEmpty) return;
    setState(() {
      _isValidating = true;
      _lastScanResult = null;
    });

    try {
      final repo = ref.read(eventRepositoryProvider);
      final res = await repo.validateAndCheckinTicket(token.trim().toUpperCase());
      setState(() => _lastScanResult = res);
    } catch (e) {
      setState(() {
        _lastScanResult = {'valid': false, 'error': 'Validation Failed: $e'};
      });
    } finally {
      setState(() => _isValidating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _lastScanResult != null && _lastScanResult!['valid'] == true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Event Entry Scanner'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/events'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Staff Door Entry Verification', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                    const SizedBox(height: 8),
                    Text('Scan or enter attendee ticket QR code token for instant validation.', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13)),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _qrController,
                      decoration: InputDecoration(
                        labelText: 'Enter / Scan QR Token (e.g. TKT-2026-X8Y9Z0)',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.qr_code_scanner, color: AppTheme.primaryGold),
                          onPressed: () => _validateQrToken(_qrController.text),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _isValidating ? null : () => _validateQrToken(_qrController.text),
                      child: _isValidating
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                          : const Text('Verify & Check-In Attendee'),
                    ),
                    const SizedBox(height: 24),
                    if (_lastScanResult != null) ...[
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isValid ? AppTheme.successGreen.withOpacity(0.15) : AppTheme.errorRed.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isValid ? AppTheme.successGreen : AppTheme.errorRed, width: 2),
                        ),
                        child: Column(
                          children: [
                            Icon(isValid ? Icons.check_circle : Icons.cancel, size: 64, color: isValid ? AppTheme.successGreen : AppTheme.errorRed),
                            const SizedBox(height: 12),
                            Text(
                              isValid ? 'ENTRY GRANTED' : 'ENTRY DENIED',
                              style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: isValid ? AppTheme.successGreen : AppTheme.errorRed),
                            ),
                            const SizedBox(height: 8),
                            if (isValid) ...[
                              Text('Attendee: ${_lastScanResult!["attendee_name"]}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text('Event: ${_lastScanResult!["event_title"]}', style: const TextStyle(color: AppTheme.textMuted)),
                            ] else ...[
                              Text(_lastScanResult!['error'] ?? 'Invalid Ticket', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.errorRed)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
