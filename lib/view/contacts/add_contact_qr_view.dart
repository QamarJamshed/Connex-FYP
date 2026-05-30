import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '/view_models/contacts/add_contacts_view_model.dart';

class AddContactQRView extends StatefulWidget {
  const AddContactQRView({super.key});

  @override
  State<AddContactQRView> createState() => _AddContactQRViewState();
}

class _AddContactQRViewState extends State<AddContactQRView> {
  late final MobileScannerController _scannerController;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AddContactViewModel>();
    final theme = Theme.of(context);

    return Column(
      children: [
        // -------------------------
        // QR CONTAINER (DESIGN SAFE)
        // -------------------------
        Container(
          height: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: theme.cardColor,
          ),
          clipBehavior: Clip.antiAlias,
          child: _buildQrContent(context, vm),
        ),

        const SizedBox(height: 12),

        // -------------------------
        // AFTER SCAN → NAME INPUT
        // -------------------------
        if (vm.uidController.text.isNotEmpty) ...[
          Text(
            'UID: ${vm.uidController.text}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: vm.nameController,
            decoration: const InputDecoration(labelText: 'Display Name'),
            onChanged: vm.updateName,
          ),
        ],
      ],
    );
  }

  Widget _buildQrContent(BuildContext context, AddContactViewModel vm) {
    final theme = Theme.of(context);

    // -------------------------
    // STATE 1: IDLE → START SCAN
    // -------------------------
    if (!vm.isScanning && !vm.hasScannedUid) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: vm.startQrScan,
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Start Scanning'),
        ),
      );
    }

    // -------------------------
    // STATE 2: SCANNING
    // -------------------------
    if (vm.isScanning) {
      return Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: (capture) {
              final barcode = capture.barcodes.first;
              final value = barcode.rawValue;

              if (value == null || !value.startsWith('CX-')) return;

              _scannerController.stop();
              vm.setUidFromQR(value);
            },
          ),

          // Scan frame overlay (design-safe)
          Center(
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.primary, width: 2),
              ),
            ),
          ),
        ],
      );
    }

    // -------------------------
    // STATE 3: SCANNED (CAMERA OFF)
    // -------------------------
    return const SizedBox.shrink();
  }
}
