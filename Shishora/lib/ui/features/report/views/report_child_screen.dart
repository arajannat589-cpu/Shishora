import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shishora/data/services/demo_seed_data.dart';
import 'package:shishora/domain/models/child_report.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';
import 'package:shishora/ui/core/widgets/child_avatar.dart';
import 'package:shishora/ui/core/widgets/interactive_map_view.dart';
import 'package:shishora/ui/view_models/shishora_controller.dart';

/// Screen 2 – Missing Child Report (also handles Found Child mode seamlessly).
class ReportChildScreen extends StatefulWidget {
  const ReportChildScreen({super.key, required this.controller});

  final ShishoraController controller;

  @override
  State<ReportChildScreen> createState() => _ReportChildScreenState();
}

class _ReportChildScreenState extends State<ReportChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _clothingCtrl = TextEditingController();
  final _marksCtrl = TextEditingController();
  final _locationCtrl = TextEditingController(
    text: kLocationPresets.first.name,
  );
  final _districtCtrl = TextEditingController(
    text: kLocationPresets.first.district,
  );
  final _guardianNameCtrl = TextEditingController();
  final _guardianPhoneCtrl = TextEditingController();
  final _guardianEmailCtrl = TextEditingController();
  final _stationCtrl = TextEditingController(
    text: kLocationPresets.first.station,
  );
  final _notesCtrl = TextEditingController();

  ChildGender _gender = ChildGender.boy;
  DateTime _lastSeenAt = DateTime.now().subtract(const Duration(hours: 1));
  LatLng _selectedPoint = LatLng(
    kLocationPresets.first.latitude,
    kLocationPresets.first.longitude,
  );
  String _selectedPhotoAsset = kSampleChildPhotos.first.asset;
  Uint8List? _uploadedBytes;
  bool _hideExactAddress = true;
  bool _isUrgent = true;
  bool _consentConfirmed = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final user = widget.controller.user;
    _guardianNameCtrl.text = user.fullName;
    _guardianPhoneCtrl.text = user.phone;
    _guardianEmailCtrl.text = user.email;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _clothingCtrl.dispose();
    _marksCtrl.dispose();
    _locationCtrl.dispose();
    _districtCtrl.dispose();
    _guardianNameCtrl.dispose();
    _guardianPhoneCtrl.dispose();
    _guardianEmailCtrl.dispose();
    _stationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 960,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _uploadedBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Camera/gallery unavailable on this device. Pick a sample photo below.',
          ),
        ),
      );
    }
  }

  Future<void> _pickDateAndTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _lastSeenAt,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_lastSeenAt),
    );
    if (time == null || !mounted) return;
    setState(() {
      _lastSeenAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _applyPreset(LocationPreset preset) {
    setState(() {
      _selectedPoint = LatLng(preset.latitude, preset.longitude);
      _locationCtrl.text = preset.name;
      _districtCtrl.text = preset.district;
      _stationCtrl.text = preset.station;
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all required fields highlighted above.'),
        ),
      );
      return;
    }
    if (!_consentConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please confirm guardian authorization and safety guidelines.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final mode = widget.controller.reportFormMode;
    final report = widget.controller.submitReport(
      reportType: mode,
      childName: _nameCtrl.text,
      ageYears: int.tryParse(_ageCtrl.text.trim()) ?? 6,
      gender: _gender,
      photoAsset: _selectedPhotoAsset,
      uploadedPhotoBytes: _uploadedBytes,
      heightCm: int.tryParse(_heightCtrl.text.trim()) ?? 112,
      clothing: _clothingCtrl.text,
      physicalMarks: _marksCtrl.text.isEmpty
          ? 'No visible marks reported'
          : _marksCtrl.text,
      lastSeenLocation: _locationCtrl.text,
      district: _districtCtrl.text.isEmpty ? 'Dhaka' : _districtCtrl.text,
      latitude: _selectedPoint.latitude,
      longitude: _selectedPoint.longitude,
      lastSeenAt: _lastSeenAt,
      guardianName: _guardianNameCtrl.text,
      guardianPhone: _guardianPhoneCtrl.text,
      guardianEmail: _guardianEmailCtrl.text,
      authorityStation: _stationCtrl.text.isEmpty
          ? 'Nearest Police Station'
          : _stationCtrl.text,
      additionalInfo: _notesCtrl.text.isEmpty
          ? 'Submitted via Shishora verified reporting flow.'
          : _notesCtrl.text,
      hideExactAddress: _hideExactAddress,
      isUrgent: mode == ReportType.missing ? _isUrgent : false,
    );

    setState(() {
      _isSubmitting = false;
      _nameCtrl.clear();
      _ageCtrl.clear();
      _heightCtrl.clear();
      _clothingCtrl.clear();
      _marksCtrl.clear();
      _notesCtrl.clear();
      _uploadedBytes = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Report ${report.caseCode} submitted for safety verification!',
        ),
      ),
    );
    widget.controller.openChildDetails(report.id);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isMissing = c.reportFormMode == ReportType.missing;

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMissing ? 'Missing Child Report' : 'Found Child Report',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'All submissions undergo identity verification before public alert broadcast.',
                    style: TextStyle(
                      color: ShishoraColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Mode Switcher (Missing vs Found Child)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: ShishoraColors.deepPurple,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: ShishoraColors.purpleBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ModeTab(
                            label: 'Missing Child',
                            icon: Icons.campaign_rounded,
                            selected: isMissing,
                            activeColor: ShishoraColors.orange,
                            onTap: () => c.openReportForm(ReportType.missing),
                          ),
                        ),
                        Expanded(
                          child: _ModeTab(
                            label: 'Found Child',
                            icon: Icons.volunteer_activism_rounded,
                            selected: !isMissing,
                            activeColor: ShishoraColors.foundChildTeal,
                            onTap: () =>
                                c.openReportForm(ReportType.foundChild),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Section 1: Photo Upload
                  _SectionCard(
                    title: '1. Recent Child Photograph',
                    subtitle: 'Clear face photo speeds up safe identification.',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ChildAvatar(
                              assetPath: _selectedPhotoAsset,
                              uploadedBytes: _uploadedBytes,
                              width: 100,
                              height: 112,
                              borderRadius: 16,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () =>
                                        _pickPhoto(ImageSource.gallery),
                                    icon: const Icon(
                                      Icons.photo_library_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Upload Photo'),
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        _pickPhoto(ImageSource.camera),
                                    icon: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Take Photo'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Or choose a demo portrait:',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: ShishoraColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final sample in kSampleChildPhotos)
                                Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: GestureDetector(
                                    onTap: () => setState(() {
                                      _uploadedBytes = null;
                                      _selectedPhotoAsset = sample.asset;
                                    }),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color:
                                              (_uploadedBytes == null &&
                                                  _selectedPhotoAsset ==
                                                      sample.asset)
                                              ? ShishoraColors.orange
                                              : Colors.transparent,
                                          width: 2.2,
                                        ),
                                      ),
                                      child: ChildAvatar(
                                        assetPath: sample.asset,
                                        width: 52,
                                        height: 52,
                                        borderRadius: 11,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Section 2: Basic Details
                  _SectionCard(
                    title: '2. Child Information',
                    subtitle: 'Last names are auto-redacted in public feeds.',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: InputDecoration(
                            labelText: isMissing
                                ? 'Child’s Full Name *'
                                : 'Child’s Name (or "Unidentified") *',
                            prefixIcon: const Icon(Icons.child_care_rounded),
                          ),
                          validator: (v) => (v == null || v.trim().length < 2)
                              ? 'Enter the child’s name or placeholder'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _ageCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Age (Years) *',
                                  prefixIcon: Icon(Icons.cake_outlined),
                                ),
                                validator: (v) {
                                  final n = int.tryParse((v ?? '').trim());
                                  if (n == null || n < 0 || n > 18) {
                                    return 'Enter 0–18';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _heightCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Height (cm) *',
                                  prefixIcon: Icon(Icons.height_rounded),
                                ),
                                validator: (v) {
                                  final n = int.tryParse((v ?? '').trim());
                                  if (n == null || n < 40 || n > 210) {
                                    return 'Enter 40–210';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Gender',
                          style: TextStyle(
                            color: ShishoraColors.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final g in ChildGender.values)
                              ChoiceChip(
                                label: Text(g.label),
                                selected: _gender == g,
                                onSelected: (_) => setState(() => _gender = g),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Section 3: Clothing & Identification
                  _SectionCard(
                    title: '3. Clothing & Physical Identification',
                    subtitle: 'Helps bystanders recognize the child quickly.',
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _clothingCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Clothing Last Worn *',
                            hintText: 'Colors, school uniform, shoes, bag…',
                            prefixIcon: Icon(Icons.checkroom_rounded),
                          ),
                          validator: (v) => (v == null || v.trim().length < 4)
                              ? 'Describe clothing or visible items'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _marksCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Physical Identification / Marks',
                            hintText: 'Hair style, glasses, birthmark, favorite toy…',
                            prefixIcon: Icon(Icons.face_retouching_natural),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Section 4: Interactive Map & Date/Time
                  _SectionCard(
                    title: isMissing
                        ? '4. Last Seen Location & Time'
                        : '4. Found Location & Time',
                    subtitle: 'Tap the map or choose a quick neighborhood pin.',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InteractiveMapView(
                          latitude: _selectedPoint.latitude,
                          longitude: _selectedPoint.longitude,
                          locationLabel: _locationCtrl.text.isEmpty
                              ? null
                              : _locationCtrl.text,
                          height: 220,
                          allowSelection: true,
                          showTiles: true,
                          onLocationPicked: (point) {
                            setState(() {
                              _selectedPoint = point;
                              _locationCtrl.text =
                                  'Pinned Spot (${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)})';
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final preset in kLocationPresets)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ActionChip(
                                    label: Text(
                                      preset.name.split(' (').first,
                                      style: const TextStyle(fontSize: 11.5),
                                    ),
                                    onPressed: () => _applyPreset(preset),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _locationCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Landmark / Last Seen Area *',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().length < 3)
                              ? 'Specify the location'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _districtCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'City / District',
                                  prefixIcon: Icon(Icons.location_city_rounded),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: _pickDateAndTime,
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Date & Time *',
                                    prefixIcon: Icon(Icons.schedule_rounded),
                                  ),
                                  child: Text(
                                    DateFormat('MMM d, h:mm a')
                                        .format(_lastSeenAt),
                                    style: const TextStyle(
                                      color: ShishoraColors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Section 5: Guardian Contact & Additional Info
                  _SectionCard(
                    title: isMissing
                        ? '5. Parent / Guardian Contact'
                        : '5. Reporter & Authority Contact',
                    subtitle: 'Phone & email remain masked via Authority Relay.',
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _guardianNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Full Name *',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) => (v == null || v.trim().length < 2)
                              ? 'Enter contact name'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _guardianPhoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Secure Phone Number *',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().length < 6)
                              ? 'Enter a valid phone number'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _guardianEmailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.alternate_email_rounded),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _stationCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nearest Police Station / Help Desk',
                            prefixIcon: Icon(Icons.local_police_outlined),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _notesCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Additional Information',
                            hintText:
                                'Languages spoken, medical needs, nickname, context…',
                            prefixIcon: Icon(Icons.notes_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Privacy & Urgency Toggles
                  Material(
                    color: ShishoraColors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(
                        color: ShishoraColors.purpleBorder,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          SwitchListTile.adaptive(
                            activeThumbColor: ShishoraColors.foundChildTeal,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            title: const Text(
                              'Hide exact home address',
                              style: TextStyle(
                                color: ShishoraColors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: const Text(
                              'Public map shows only an approximate safety zone',
                              style: TextStyle(
                                color: ShishoraColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            value: _hideExactAddress,
                            onChanged: (v) =>
                                setState(() => _hideExactAddress = v),
                          ),
                          if (isMissing)
                            SwitchListTile.adaptive(
                              activeThumbColor: ShishoraColors.orange,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              title: const Text(
                                'Mark as Urgent Location Alert',
                                style: TextStyle(
                                  color: ShishoraColors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: const Text(
                                'Notifies nearby verified users once approved',
                                style: TextStyle(
                                  color: ShishoraColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                              value: _isUrgent,
                              onChanged: (v) => setState(() => _isUrgent = v),
                            ),
                          CheckboxListTile(
                            activeColor: ShishoraColors.orange,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                            value: _consentConfirmed,
                            onChanged: (v) =>
                                setState(() => _consentConfirmed = v ?? false),
                            title: const Text(
                              'I confirm this report is truthful and authorize Shishora & local authorities to coordinate safely.',
                              style: TextStyle(
                                color: ShishoraColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Submit CTA
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isMissing
                            ? ShishoraColors.orange
                            : ShishoraColors.foundChildTeal,
                        foregroundColor: isMissing
                            ? ShishoraColors.white
                            : ShishoraColors.navyBackground,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: const Icon(Icons.shield_rounded),
                      label: Text(
                        _isSubmitting
                            ? 'Submitting Report…'
                            : isMissing
                            ? 'Submit Missing Child Report'
                            : 'Submit Found Child Report',
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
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

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? activeColor.withValues(alpha: 0.22) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? activeColor : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? activeColor : ShishoraColors.textMuted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected
                      ? ShishoraColors.white
                      : ShishoraColors.textMuted,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ShishoraColors.deepPurple,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ShishoraColors.purpleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: ShishoraColors.white,
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              color: ShishoraColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
