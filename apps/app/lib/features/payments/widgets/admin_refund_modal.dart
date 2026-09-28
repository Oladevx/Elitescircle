import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:elites_circle_app/core/network/dio_client.dart';

/// Admin Payment Refund & Access Revocation Modal (Loop 17)
class AdminRefundModal extends StatefulWidget {
  const AdminRefundModal({
    required this.paymentId,
    required this.userName,
    required this.programTitle,
    required this.amountCents,
    required this.currency,
    required this.paymentDate,
    this.onRefundProcessed,
    super.key,
  });

  final String paymentId;
  final String userName;
  final String programTitle;
  final int amountCents;
  final String currency;
  final DateTime paymentDate;
  final VoidCallback? onRefundProcessed;

  @override
  State<AdminRefundModal> createState() => _AdminRefundModalState();
}

class _AdminRefundModalState extends State<AdminRefundModal> {
  final TextEditingController _reasonController = TextEditingController();
  bool _isFullRefund = true;
  bool _forceOverride = false;
  bool _isLoading = false;

  bool get _isWithin14Days {
    final fourteenDaysAgo = DateTime.now().subtract(const Duration(days: 14));
    return widget.paymentDate.isAfter(fourteenDaysAgo);
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  String _errorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
      return 'Not authorized to issue refunds.';
    }
    return 'Refund failed. Check your connection and try again.';
  }

  Future<void> _executeRefund() async {
    if (_reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mandatory reason is required to issue a refund.')),
      );
      return;
    }

    if (!_isWithin14Days && !_forceOverride) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment exceeds the 14-day policy window. Enable Admin Override to proceed.'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final token = Supabase.instance.client.auth.currentSession?.accessToken;
      if (token == null || token.isEmpty) {
        throw Exception('Session expired. Please sign in again.');
      }
      await createDio().post<Map<String, dynamic>>(
        '${AppConfig.apiBaseUrl}/payments/refund',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        data: {
          'paymentId': widget.paymentId,
          'reason': _reasonController.text.trim(),
          'fullRefund': _isFullRefund,
          'forceOverride': _forceOverride,
        },
      );
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorMessage(e)), backgroundColor: Colors.red),
      );
      return;
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red),
      );
      return;
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    final amountStr = '\$${(widget.amountCents / 100).toStringAsFixed(2)} ${widget.currency}';
    final actionStr = _isFullRefund
        ? 'Full refund of $amountStr issued & student enrollment access REVOKED.'
        : 'Partial refund of $amountStr issued (access preserved).';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(actionStr), backgroundColor: Colors.green),
    );

    Navigator.of(context).pop();
    widget.onRefundProcessed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amountStr = '\$${(widget.amountCents / 100).toStringAsFixed(2)} ${widget.currency}';

    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Issue Refund & Access Policy',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('${widget.userName} • ${widget.programTitle}', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          Row(
            children: [
              Text('Original Payment: $amountStr', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Chip(
                label: Text(_isWithin14Days ? 'WITHIN 14-DAY WINDOW' : 'EXCEEDS 14-DAY WINDOW'),
                backgroundColor: _isWithin14Days ? Colors.green.withValues(alpha: 0.15) : Colors.red.withValues(alpha: 0.15),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 4),
          Text('Refund Type:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(
                value: true,
                label: Text('Full Refund (Revokes Access)'),
                icon: Icon(Icons.cancel_outlined),
              ),
              ButtonSegment<bool>(
                value: false,
                label: Text('Partial Refund (Preserves Access)'),
                icon: Icon(Icons.check_circle_outline),
              ),
            ],
            selected: {_isFullRefund},
            onSelectionChanged: (Set<bool> newSelection) {
              setState(() {
                _isFullRefund = newSelection.first;
              });
            },
          ),
          if (!_isWithin14Days) ...[
            const SizedBox(height: 8),
            CheckboxListTile(
              title: const Text('Admin Policy Override (Past 14 Days)'),
              subtitle: const Text('Check to bypass the 14-day refund policy window. Mandatory reason required.'),
              value: _forceOverride,
              onChanged: (val) {
                if (val != null) setState(() => _forceOverride = val);
              },
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _reasonController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Mandatory Refund Reason (Logged in audit_logs)',
              hintText: 'e.g. Student requested cancellation before cohort start date.',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _executeRefund,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(_isLoading ? 'Processing Refund...' : 'Execute Refund & Revoke Access'),
            ),
          ),
        ],
      ),
    );
  }
}
