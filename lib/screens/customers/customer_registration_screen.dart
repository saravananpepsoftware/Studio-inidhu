import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/atelier_visuals.dart';
import '../measurements/trial_size_selection_screen.dart';

/// Registers a new customer with auto-generated CUS-ID and simulated WhatsApp verification,
/// styled cleanly with custom vector accents, dashed ID card, floating pill inputs, and CTA pill.
class CustomerRegistrationScreen extends StatefulWidget {
  final bool returnToCaller;

  const CustomerRegistrationScreen({
    super.key,
    this.returnToCaller = false,
  });

  @override
  State<CustomerRegistrationScreen> createState() =>
      _CustomerRegistrationScreenState();
}

class _CustomerRegistrationScreenState
    extends State<CustomerRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _customerIdCtrl;
  final _nameCtrl = TextEditingController();
  final _primaryPhoneCtrl = TextEditingController();
  final _secondaryPhoneCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _tailoringPrefCtrl = TextEditingController();
  final _liningPrefCtrl = TextEditingController();
  final _shawlPrefCtrl = TextEditingController();

  bool _initialized = false;
  bool _verifyingWhatsApp = false;
  bool _whatsappVerified = false;
  String _whatsappStatus = 'Not Verified';
  CustomerModel? _draftCustomer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final nextId = AtelierScope.read(context)
          .customerService
          .generateNextCustomerId();
      _customerIdCtrl = TextEditingController(text: nextId);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _customerIdCtrl.dispose();
    _nameCtrl.dispose();
    _primaryPhoneCtrl.dispose();
    _secondaryPhoneCtrl.dispose();
    _whatsappCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    _tailoringPrefCtrl.dispose();
    _liningPrefCtrl.dispose();
    _shawlPrefCtrl.dispose();
    super.dispose();
  }

  String _formattedPhone(String raw) => raw.trim();

  Future<void> _verifyWhatsApp() async {
    final number = _whatsappCtrl.text.trim().isEmpty
        ? _primaryPhoneCtrl.text.trim()
        : _whatsappCtrl.text.trim();
    final err = AppValidators.requiredPhone(number, label: 'WhatsApp number');
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    if (_whatsappCtrl.text.trim().isEmpty) {
      _whatsappCtrl.text = number;
    }

    setState(() {
      _verifyingWhatsApp = true;
      _whatsappStatus = 'Checking...';
    });

    await Future.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    setState(() {
      _verifyingWhatsApp = false;
      _whatsappVerified = true;
      _whatsappStatus = 'Verified';
    });
  }

  Future<void> _sendWhatsAppIntakeForm() async {
    final number = _whatsappCtrl.text.trim().isEmpty
        ? _primaryPhoneCtrl.text.trim()
        : _whatsappCtrl.text.trim();
    final err = AppValidators.requiredPhone(number, label: 'WhatsApp number');
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    final customerSvc = AtelierScope.read(context).customerService;
    final cid = _customerIdCtrl.text.trim().toUpperCase();
    final idErr = AppValidators.customerId(
      cid,
      isDuplicate: (id) =>
          customerSvc.isDuplicateCustomerId(id) &&
          id != _draftCustomer?.customerId,
    );
    if (idErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(idErr)));
      return;
    }

    if (_whatsappCtrl.text.trim().isEmpty) {
      _whatsappCtrl.text = number;
    }
    if (_primaryPhoneCtrl.text.trim().isEmpty) {
      _primaryPhoneCtrl.text = number;
    }

    final displayName =
        _nameCtrl.text.trim().isEmpty ? 'Customer $cid' : _nameCtrl.text.trim();

    if (_draftCustomer == null) {
      _draftCustomer = customerSvc.addCustomer(
        customerId: cid,
        name: displayName,
        primaryContact: _primaryPhoneCtrl.text,
        secondaryContact: _secondaryPhoneCtrl.text,
        whatsappNumber: number,
        whatsappVerified: true,
        whatsappStatus: 'Form Sent',
        address: _addressCtrl.text,
        notes: _notesCtrl.text,
        tailoringPreferences: _tailoringPrefCtrl.text,
        liningPreferences: _liningPrefCtrl.text,
        shawlPreferences: _shawlPrefCtrl.text,
      );
    } else {
      final updated = _draftCustomer!.copyWith(
        customerId: cid,
        name: displayName,
        primaryContact: _primaryPhoneCtrl.text.trim(),
        secondaryContact: _secondaryPhoneCtrl.text.trim(),
        whatsappNumber: number,
        whatsappVerified: true,
        whatsappStatus: 'Form Sent',
        address: _addressCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        tailoringPreferences: _tailoringPrefCtrl.text.trim(),
        liningPreferences: _liningPrefCtrl.text.trim(),
        shawlPreferences: _shawlPrefCtrl.text.trim(),
      );
      customerSvc.updateCustomer(updated);
      _draftCustomer = updated;
    }

    setState(() {
      _whatsappVerified = true;
      _whatsappStatus = 'Form Sent';
    });

    final formattedNumber = _formattedPhone(number);
    final msg =
        'Hello ${_nameCtrl.text.trim().isEmpty ? 'Customer' : _nameCtrl.text.trim()},\n'
        'Welcome to ${AppConstants.brandName}!\n'
        'Your Client ID: $cid\n'
        'Please confirm & reply with:\n'
        '• Client Name\n'
        '• Primary Contact\n'
        '• Secondary Contact\n'
        '• Shipping Address';

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('WhatsApp Customer Data Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'To: $formattedNumber • Saved ($cid)',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.royalPurple,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.softLavender,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.lavenderBorder),
              ),
              child: Text(
                msg,
                style: const TextStyle(fontSize: 12.5, height: 1.45),
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Customer $cid saved & WhatsApp form sent to $formattedNumber.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.send_rounded, size: 16),
            label: const Text('Mark Sent'),
          ),
        ],
      ),
    );
  }

  void _syncPrimaryWithWhatsApp() {
    final primary = _primaryPhoneCtrl.text.trim();
    final wa = _whatsappCtrl.text.trim();
    if (primary.isNotEmpty) {
      _whatsappCtrl.text = primary;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Primary number synced to WhatsApp verification.'),
        ),
      );
    } else if (wa.isNotEmpty) {
      _primaryPhoneCtrl.text = wa;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a mobile number first.')),
      );
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final customerSvc = AtelierScope.read(context).customerService;
    final cleanId = _customerIdCtrl.text.trim().toUpperCase();
    final whatsappNum = _whatsappCtrl.text.trim().isEmpty
        ? _primaryPhoneCtrl.text.trim()
        : _whatsappCtrl.text.trim();

    final CustomerModel savedCustomer;
    if (_draftCustomer != null) {
      savedCustomer = _draftCustomer!.copyWith(
        customerId: cleanId,
        name: _nameCtrl.text.trim(),
        primaryContact: _primaryPhoneCtrl.text.trim(),
        secondaryContact: _secondaryPhoneCtrl.text.trim(),
        whatsappNumber: whatsappNum,
        whatsappVerified: _whatsappVerified,
        whatsappStatus: _whatsappStatus,
        address: _addressCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        tailoringPreferences: _tailoringPrefCtrl.text.trim(),
        liningPreferences: _liningPrefCtrl.text.trim(),
        shawlPreferences: _shawlPrefCtrl.text.trim(),
      );
      customerSvc.updateCustomer(savedCustomer);
      _draftCustomer = savedCustomer;
    } else {
      savedCustomer = customerSvc.addCustomer(
        customerId: cleanId,
        name: _nameCtrl.text,
        primaryContact: _primaryPhoneCtrl.text,
        secondaryContact: _secondaryPhoneCtrl.text,
        whatsappNumber: whatsappNum,
        whatsappVerified: _whatsappVerified,
        whatsappStatus: _whatsappStatus,
        address: _addressCtrl.text,
        notes: _notesCtrl.text,
        tailoringPreferences: _tailoringPrefCtrl.text,
        liningPreferences: _liningPrefCtrl.text,
        shawlPreferences: _shawlPrefCtrl.text,
      );
    }

    if (widget.returnToCaller) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Customer ${savedCustomer.name} (${savedCustomer.customerId}) registered.',
          ),
        ),
      );
      Navigator.of(context).pop<CustomerModel>(savedCustomer);
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TrialSizeSelectionScreen(
          customer: savedCustomer,
          isPostRegistrationFlow: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customerSvc = AtelierScope.of(context).customerService;

    return Scaffold(
      backgroundColor: AppColors.softLavender,
      body: SafeArea(
        bottom: false,
        child: ResponsivePageBody(
          maxWidth: 720,
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _RegisterHeader(
                  onBack: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Card 1: WhatsApp Accessibility Verification + Customer ID + Send Data Form
                        _WhatsAppVerificationCard(
                          whatsappCtrl: _whatsappCtrl,
                          customerIdCtrl: _customerIdCtrl,
                          customerIdValidator: (val) => AppValidators.customerId(
                            val,
                            isDuplicate: (id) =>
                                customerSvc.isDuplicateCustomerId(id) &&
                                id != _draftCustomer?.customerId,
                          ),
                          verifying: _verifyingWhatsApp,
                          onVerifyTap: _verifyWhatsApp,
                          onSendFormTap: _sendWhatsAppIntakeForm,
                        ),
                        const SizedBox(height: 16),

                        // Card 2: Customer Information
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            color: Colors.white,
                            border: Border.all(
                              color: Colors.white,
                              width: 1.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0F5B17C2),
                                blurRadius: 18,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF6F2FD),
                                      borderRadius: BorderRadius.circular(11),
                                      border: Border.all(
                                        color: AppColors.lavenderBorder,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.person_outline_rounded,
                                      size: 20,
                                      color: AppColors.obsidianDark,
                                    ),
                                  ),
                                  const SizedBox(width: 11),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Customer Information',
                                          style: TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.obsidianDark,
                                          ),
                                        ),
                                        SizedBox(height: 1),
                                        Text(
                                          'Enter the customer details.',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.subtleText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                                const SizedBox(height: 14),

                              // Customer Name *
                              _RoundedFieldTile(
                                icon: Icons.person_outline_rounded,
                                controller: _nameCtrl,
                                labelText: 'Customer Name *',
                                hintText: 'Enter customer name',
                                capitalization: TextCapitalization.words,
                                validator: (val) => AppValidators.requiredText(
                                  val,
                                  fieldName: 'Customer name',
                                ),
                              ),
                              const SizedBox(height: 11),

                              // Primary Contact Number * with Save pill button
                              _RoundedFieldTile(
                                icon: Icons.phone_outlined,
                                controller: _primaryPhoneCtrl,
                                labelText: 'Primary Contact Number *',
                                hintText: 'Enter mobile number',
                                keyboardType: TextInputType.phone,
                                inputFormatters:
                                    AppValidators.phoneInputFormatters,
                                trailing: _FieldInlineSavePill(
                                  onTap: _syncPrimaryWithWhatsApp,
                                ),
                                validator: (val) => AppValidators.requiredPhone(
                                  val,
                                  label: 'primary contact',
                                ),
                              ),
                              const SizedBox(height: 11),

                              // Secondary Contact Number
                              _RoundedFieldTile(
                                icon: Icons.phone_forwarded_outlined,
                                controller: _secondaryPhoneCtrl,
                                labelText: 'Secondary Contact Number',
                                hintText: 'Enter alternate number',
                                keyboardType: TextInputType.phone,
                                inputFormatters:
                                    AppValidators.phoneInputFormatters,
                                validator: (val) => AppValidators.optionalPhone(
                                  val,
                                  label: 'secondary contact',
                                ),
                              ),
                              const SizedBox(height: 11),

                              // Shipping Address
                              _RoundedFieldTile(
                                icon: Icons.location_on_outlined,
                                controller: _addressCtrl,
                                labelText: 'Shipping Address',
                                hintText: 'Enter complete address',
                                capitalization: TextCapitalization.sentences,
                                maxLines: 2,
                              ),
                              const SizedBox(height: 11),

                              // Notes (Optional)
                              _RoundedFieldTile(
                                icon: Icons.notes_rounded,
                                controller: _notesCtrl,
                                labelText: 'Notes (Optional)',
                                hintText: 'Add any additional notes',
                                capitalization: TextCapitalization.sentences,
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Optional Atelier Preferences Card (compact collapsible look)
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            color: Colors.white,
                            border: Border.all(
                              color: AppColors.lavenderBorder.withValues(alpha: 0.7),
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0A5B17C2),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Atelier Preferences (Optional)',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.obsidianDark,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _RoundedFieldTile(
                                icon: Icons.design_services_outlined,
                                controller: _tailoringPrefCtrl,
                                labelText: 'Tailoring Preferences',
                                hintText: 'e.g. Side pockets, concealed zip',
                              ),
                              const SizedBox(height: 10),
                              _RoundedFieldTile(
                                icon: Icons.layers_outlined,
                                controller: _liningPrefCtrl,
                                labelText: 'Lining Preferences',
                                hintText: 'e.g. Pure Cotton Mulmul',
                              ),
                              const SizedBox(height: 10),
                              _RoundedFieldTile(
                                icon: Icons.auto_awesome_outlined,
                                controller: _shawlPrefCtrl,
                                labelText: 'Shawl Preferences',
                                hintText: 'e.g. Scalloped Organza',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SafeArea(
                    top: false,
                    child: _GradientPillCtaButton(
                      label: widget.returnToCaller
                          ? 'Save Customer & Continue Order'
                          : 'Save & Select Trial Sample Size',
                      onTap: _submit,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _RegisterHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Subtle golden curve behind top-right mannequin silhouette
        Positioned(
          right: -12,
          top: -8,
          width: 118,
          height: 68,
          child: IgnorePointer(
            child: CustomPaint(painter: _HeaderCornerWavePainter()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Material(
                color: Colors.white,
                shape: const CircleBorder(),
                elevation: 2,
                shadowColor: const Color(0x225B17C2),
                child: InkWell(
                  onTap: onBack,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.lavenderBorder.withValues(alpha: 0.9),
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: AppColors.obsidianDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Register Customer',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1033),
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Add a new customer to your atelier.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.subtleText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 34,
                height: 44,
                child: CustomPaint(painter: _HeaderDressMannequinPainter()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderCornerWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0x36FFD452),
          Color(0x18FFE599),
        ],
      ).createShader(Offset.zero & size);

    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(size.width * 0.28, size.height * 0.72, size.width, size.height * 0.86)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeaderDressMannequinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final dressPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.brightPurple, AppColors.deepPurple],
      ).createShader(Offset.zero & size);

    // Finial knob & neck stand
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.11),
      2.2,
      Paint()..color = const Color(0xFFE09F18),
    );
    canvas.drawLine(
      Offset(w * 0.50, h * 0.13),
      Offset(w * 0.50, h * 0.24),
      Paint()
        ..color = AppColors.royalPurple
        ..strokeWidth = 2.4,
    );

    // Sculpted sleeveless bodice & flared gown skirt
    final gown = Path()
      ..moveTo(w * 0.34, h * 0.25)
      ..lineTo(w * 0.66, h * 0.25)
      ..quadraticBezierTo(w * 0.72, h * 0.35, w * 0.60, h * 0.46)
      ..lineTo(w * 0.86, h * 0.84)
      ..quadraticBezierTo(w * 0.50, h * 0.90, w * 0.14, h * 0.84)
      ..lineTo(w * 0.40, h * 0.46)
      ..quadraticBezierTo(w * 0.28, h * 0.35, w * 0.34, h * 0.25)
      ..close();
    canvas.drawPath(gown, dressPaint);

    // Subtle stand pole below hem
    canvas.drawLine(
      Offset(w * 0.50, h * 0.86),
      Offset(w * 0.50, h * 0.98),
      Paint()
        ..color = AppColors.deepPurple
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WhatsAppVerificationCard extends StatelessWidget {
  final TextEditingController whatsappCtrl;
  final TextEditingController customerIdCtrl;
  final FormFieldValidator<String>? customerIdValidator;
  final bool verifying;
  final VoidCallback onVerifyTap;
  final VoidCallback onSendFormTap;

  const _WhatsAppVerificationCard({
    required this.whatsappCtrl,
    required this.customerIdCtrl,
    this.customerIdValidator,
    required this.verifying,
    required this.onVerifyTap,
    required this.onSendFormTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFFFCF6),
          ],
        ),
        border: Border.all(
          color: Colors.white,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F5B17C2),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          children: [
            // Soft WhatsApp watermark bubble on bottom right matching reference card
            Positioned(
              right: 12,
              bottom: 24,
              width: 70,
              height: 70,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.08,
                  child: CustomPaint(painter: _WhatsAppBadgePainter(monochrome: true)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: const Color(0xFFEAE5F3),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0F141322),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(7),
                        child: CustomPaint(
                          painter: _WhatsAppBadgePainter(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WhatsApp Accessibility Verification',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.obsidianDark,
                                height: 1.15,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              "Verify customer's WhatsApp number to send updates and order details.",
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.subtleText,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Floating pill WhatsApp phone input + purple Verify button
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 4, 5, 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0xFFE7E0F3),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D141322),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CustomPaint(
                            painter: _WhatsAppBadgePainter(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: whatsappCtrl,
                            keyboardType: TextInputType.phone,
                            inputFormatters: AppValidators.phoneInputFormatters,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.obsidianDark,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'WhatsApp Number',
                              hintStyle: TextStyle(
                                fontSize: 13.5,
                                color: AppColors.subtleText,
                                fontWeight: FontWeight.w400,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              errorBorder: InputBorder.none,
                              focusedErrorBorder: InputBorder.none,
                              filled: false,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 8),
                            ),
                            validator: (val) => AppValidators.optionalPhone(
                              val,
                              label: 'WhatsApp number',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: verifying ? null : onVerifyTap,
                            borderRadius: BorderRadius.circular(999),
                            child: Ink(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.brightPurple,
                                    AppColors.royalPurple,
                                  ],
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x367C2AE8),
                                    blurRadius: 8,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    verifying ? '...' : 'Verify',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Customer ID placed beside Send Data Form
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _DashedCustomerIdField(
                          controller: customerIdCtrl,
                          validator: customerIdValidator,
                          compact: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _SoftPillChipButton(
                        icon: Icons.send_outlined,
                        label: 'Send Data Form',
                        onTap: onSendFormTap,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftPillChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _SoftPillChipButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFAF8FE),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: const Color(0xFFE4DCF3),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A141322),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppColors.royalPurple),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.obsidianDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedCustomerIdField extends StatelessWidget {
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final bool compact;

  const _DashedCustomerIdField({
    required this.controller,
    this.validator,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedRRectPainter(
        color: Color(0xFFE7C86B),
        radius: 16,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF3),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 14,
          vertical: compact ? 6 : 10,
        ),
        child: Row(
          children: [
            Container(
              width: compact ? 30 : 34,
              height: compact ? 30 : 34,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4CA),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.badge_outlined,
                size: compact ? 16 : 18,
                color: const Color(0xFFD99714),
              ),
            ),
            SizedBox(width: compact ? 8 : 12),
            Expanded(
              child: TextFormField(
                controller: controller,
                textCapitalization: TextCapitalization.characters,
                style: TextStyle(
                  fontSize: compact ? 13.5 : 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.obsidianDark,
                ),
                decoration: const InputDecoration(
                  labelText: 'Customer ID',
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedCharcoal,
                  ),
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 2),
                ),
                validator: validator,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedRRectPainter({
    required this.color,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;

    const dashWidth = 5.5;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class _RoundedFieldTile extends StatelessWidget {
  final IconData icon;
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final TextInputType? keyboardType;
  final TextCapitalization capitalization;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? trailing;
  final FormFieldValidator<String>? validator;

  const _RoundedFieldTile({
    required this.icon,
    required this.controller,
    required this.labelText,
    required this.hintText,
    this.keyboardType,
    this.capitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.inputFormatters,
    this.trailing,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEBE4F5),
          width: 1.1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08141322),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        crossAxisAlignment: maxLines > 1
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: maxLines > 1 ? 6 : 0),
            child: Icon(
              icon,
              size: 19,
              color: const Color(0xFF282040),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              textCapitalization: capitalization,
              maxLines: maxLines,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.obsidianDark,
              ),
              decoration: InputDecoration(
                labelText: labelText,
                hintText: hintText,
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedCharcoal,
                ),
                hintStyle: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: AppColors.subtleText,
                ),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 2),
              ),
              validator: validator,
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class _FieldInlineSavePill extends StatelessWidget {
  final VoidCallback onTap;
  const _FieldInlineSavePill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF3EEFD),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bookmark_border_rounded,
                size: 14,
                color: AppColors.obsidianDark,
              ),
              SizedBox(width: 4),
              Text(
                'Save',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.obsidianDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradientPillCtaButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GradientPillCtaButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppColors.brightPurple,
            AppColors.royalPurple,
            AppColors.deepPurple,
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3D7C2AE8),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 52,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned(
                  right: -6,
                  bottom: -2,
                  width: 96,
                  height: 30,
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CtaGoldWaveCornerPainter(),
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 19,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            label,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CtaGoldWaveCornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h)
      ..cubicTo(w * 0.44, h * 0.85, w * 0.68, h * 0.25, w, 0)
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFFF6B918), Color(0xFFFFD84E)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WhatsAppBadgePainter extends CustomPainter {
  final bool monochrome;
  const _WhatsAppBadgePainter({this.monochrome = false});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 24.0;
    canvas.save();
    canvas.scale(s, s);

    final baseGreen =
        monochrome ? const Color(0xFFF6B918) : const Color(0xFF25D366);
    final bgPaint = Paint()
      ..shader = monochrome
          ? null
          : const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2FE273), Color(0xFF1EBE5B)],
            ).createShader(const Rect.fromLTWH(0, 0, 24, 24))
      ..color = baseGreen;

    // Outer green WhatsApp badge disc with bottom-left speech tail
    final outerBubble = Path()
      ..addOval(Rect.fromCircle(center: const Offset(12.2, 11.7), radius: 11.0))
      ..moveTo(4.0, 18.8)
      ..lineTo(1.2, 22.8)
      ..lineTo(6.6, 21.3)
      ..close();
    canvas.drawPath(outerBubble, bgPaint);

    // Classic white inner speech-bubble ring
    final ringPath = Path()
      ..moveTo(5.6, 16.9)
      ..lineTo(4.5, 19.6)
      ..lineTo(7.3, 18.6)
      ..arcTo(
        Rect.fromCircle(center: const Offset(12.2, 11.7), radius: 7.7),
        2.28,
        4.75,
        false,
      )
      ..close();
    canvas.drawPath(ringPath, bgPaint);
    canvas.drawPath(
      ringPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.55
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Authentic white tilted WhatsApp telephone handset silhouette
    final handset = Path()
      ..moveTo(9.45, 7.85)
      ..cubicTo(9.15, 7.85, 8.65, 8.05, 8.35, 8.45)
      ..cubicTo(7.90, 9.05, 7.75, 9.95, 8.10, 10.95)
      ..cubicTo(8.75, 12.75, 10.75, 14.75, 12.85, 15.65)
      ..cubicTo(13.95, 16.10, 14.95, 15.95, 15.55, 15.40)
      ..cubicTo(15.95, 15.05, 16.15, 14.55, 16.10, 14.20)
      ..cubicTo(16.05, 13.90, 15.75, 13.75, 15.35, 13.55)
      ..lineTo(14.10, 12.95)
      ..cubicTo(13.80, 12.80, 13.60, 12.85, 13.40, 13.10)
      ..lineTo(12.85, 13.75)
      ..cubicTo(12.70, 13.90, 12.45, 13.95, 12.20, 13.85)
      ..cubicTo(11.35, 13.45, 10.45, 12.55, 10.05, 11.70)
      ..cubicTo(9.95, 11.45, 10.00, 11.20, 10.15, 11.05)
      ..lineTo(10.75, 10.40)
      ..cubicTo(10.95, 10.20, 11.00, 10.00, 10.85, 9.70)
      ..lineTo(10.25, 8.40)
      ..cubicTo(10.05, 8.00, 9.80, 7.85, 9.45, 7.85)
      ..close();
    canvas.drawPath(handset, Paint()..color = Colors.white);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WhatsAppBadgePainter oldDelegate) =>
      oldDelegate.monochrome != monochrome;
}
