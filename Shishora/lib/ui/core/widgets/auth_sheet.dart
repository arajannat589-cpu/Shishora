import 'package:material_ui/material_ui.dart';
import 'package:shishora/domain/models/user_account.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';
import 'package:shishora/ui/view_models/shishora_controller.dart';

/// Opens the Sign In / Create Account modal sheet with role selection.
Future<void> showAuthSheet(
  BuildContext context, {
  required ShishoraController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ShishoraColors.deepPurple,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => _AuthSheetContent(controller: controller),
  );
}

class _AuthSheetContent extends StatefulWidget {
  const _AuthSheetContent({required this.controller});

  final ShishoraController controller;

  @override
  State<_AuthSheetContent> createState() => _AuthSheetContentState();
}

class _AuthSheetContentState extends State<_AuthSheetContent> {
  final _formKey = GlobalKey<FormState>();
  bool _isRegister = false;
  UserRole _role = UserRole.guardian;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _districtCtrl;
  final TextEditingController _passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = widget.controller.user;
    _nameCtrl = TextEditingController(text: user.fullName);
    _emailCtrl = TextEditingController(text: user.email);
    _phoneCtrl = TextEditingController(text: user.phone);
    _districtCtrl = TextEditingController(text: user.district);
    _role = user.role;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _districtCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.controller.signIn(
      email: _emailCtrl.text,
      name: _nameCtrl.text,
      phone: _phoneCtrl.text,
      district: _districtCtrl.text,
      role: _role,
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isRegister
              ? 'Account created & identity verified as ${_role.label}.'
              : 'Welcome back, ${_nameCtrl.text.trim()}!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + bottomInset),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ShishoraColors.purpleBorder,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _isRegister ? 'Create Shishora Account' : 'Sign In to Shishora',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: ShishoraColors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Verified accounts protect children and unlock secure guardian relay.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: ShishoraColors.textMuted,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: ShishoraColors.navySurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ToggleSegment(
                          label: 'Sign In',
                          selected: !_isRegister,
                          onTap: () => setState(() => _isRegister = false),
                        ),
                      ),
                      Expanded(
                        child: _ToggleSegment(
                          label: 'Register',
                          selected: _isRegister,
                          onTap: () => setState(() => _isRegister = true),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (_isRegister) ...[
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? 'Enter your full name'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Verified Mobile Number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().length < 6)
                        ? 'Enter a valid mobile number'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _districtCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Area / District',
                      prefixIcon: Icon(Icons.location_city_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email address'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                  validator: (v) {
                    if (!_isRegister) return null;
                    if (v == null || v.length < 6) {
                      return 'Use at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                const Text(
                  'Account Role (Demo Switcher)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ShishoraColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final role in UserRole.values)
                      ChoiceChip(
                        label: Text(role.label),
                        selected: _role == role,
                        onSelected: (_) => setState(() => _role = role),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.verified_user_rounded, size: 18),
                    label: Text(
                      _isRegister
                          ? 'Register & Verify Identity'
                          : 'Sign In Securely',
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

class _ToggleSegment extends StatelessWidget {
  const _ToggleSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? ShishoraColors.orange : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? ShishoraColors.white
                : ShishoraColors.textMuted,
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}
