import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/clinic_models.dart';
import 'home_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();

  String _selectedGender = 'ذكر';

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _fillDemoUser(String name, int age, String gender, String phone) {
    setState(() {
      _nameController.text = name;
      _ageController.text = age.toString();
      _selectedGender = gender;
      _phoneController.text = phone;
    });
  }

  void _onStart() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final profile = PatientProfile(
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      gender: _selectedGender,
      phone: _phoneController.text.trim(),
    );

    ClinicStore.instance.registerUser(profile);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const tealDark = Color(0xFF0A6E6D);
    const tealMain = Color(0xFF0F9D9A);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F9F9),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [tealDark, tealMain],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: tealDark.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _ToothGraphicBadge(
                            child: CustomPaint(
                              size: const Size(30, 34),
                              painter: _ToothPainter(color: Colors.white),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: CustomPaint(
                              size: const Size(54, 60),
                              painter: _ToothPainter(color: tealDark, withShine: true),
                            ),
                          ),
                          _ToothGraphicBadge(
                            child: CustomPaint(
                              size: const Size(30, 34),
                              painter: _ToothPainter(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'عيادة الابتسامة الرقمية للأسنان',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'استشارة سريعة، متابعة حالاتك بالاسم ورقم التليفون، وحجز مع أفضل أطباء الأسنان',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.bolt, size: 16, color: tealDark),
                      label: const Text('تجربة: أحمد (01012345678)'),
                      onPressed: () => _fillDemoUser('أحمد حسن', 24, 'ذكر', '01012345678'),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.bolt, size: 16, color: tealDark),
                      label: const Text('تجربة: مريم (01198765432)'),
                      onPressed: () => _fillDemoUser('مريم محمود', 21, 'أنثى', '01198765432'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFDCEBEB)),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'تسجيل بيانات المريض',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF132A2E),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: _fieldDecoration(
                            label: 'الاسم',
                            hint: 'اكتب اسمك الكامل',
                            icon: Icons.person_outline,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'من فضلك أدخل الاسم';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: _fieldDecoration(
                            label: 'العمر (كام سنة)',
                            hint: 'مثال: 22',
                            icon: Icons.numbers,
                            suffixText: 'سنة',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'من فضلك أدخل العمر';
                            }
                            final age = int.tryParse(v.trim());
                            if (age == null || age < 1 || age > 115) {
                              return 'أدخل عمراً صحيحاً';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'النوع',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF234146),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _GenderButton(
                                label: 'ذكر',
                                icon: Icons.male,
                                selected: _selectedGender == 'ذكر',
                                onTap: () => setState(() => _selectedGender = 'ذكر'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _GenderButton(
                                label: 'أنثى',
                                icon: Icons.female,
                                selected: _selectedGender == 'أنثى',
                                onTap: () => setState(() => _selectedGender = 'أنثى'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.done,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(15),
                          ],
                          decoration: _fieldDecoration(
                            label: 'رقم التليفون',
                            hint: '01xxxxxxxxx',
                            icon: Icons.phone_outlined,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'من فضلك أدخل رقم التليفون';
                            }
                            if (v.trim().length < 10) {
                              return 'رقم التليفون غير صحيح';
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) => _onStart(),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 50,
                          child: FilledButton.icon(
                            onPressed: _onStart,
                            icon: const Icon(Icons.login_rounded),
                            label: const Text(
                              'دخول وعرض حالاتي',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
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

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
    String? suffixText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixText: suffixText,
      prefixIcon: Icon(icon, color: const Color(0xFF0A6E6D)),
      filled: true,
      fillColor: const Color(0xFFF8FCFC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFC7DFDF)),
      ),
    );
  }
}

class _ToothGraphicBadge extends StatelessWidget {
  final Widget child;
  const _ToothGraphicBadge({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _GenderButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _GenderButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const tealDark = Color(0xFF0A6E6D);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE0F3F2) : const Color(0xFFF8FCFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? tealDark : const Color(0xFFC7DFDF),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? tealDark : Colors.grey[700]),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: selected ? tealDark : Colors.grey[800],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToothPainter extends CustomPainter {
  final Color color;
  final bool withShine;

  _ToothPainter({required this.color, this.withShine = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.18, h * 0.14)
      ..quadraticBezierTo(w * 0.5, h * 0.04, w * 0.82, h * 0.14)
      ..quadraticBezierTo(w * 0.96, h * 0.28, w * 0.84, h * 0.56)
      ..lineTo(w * 0.74, h * 0.92)
      ..quadraticBezierTo(w * 0.63, h * 0.96, w * 0.56, h * 0.68)
      ..quadraticBezierTo(w * 0.5, h * 0.56, w * 0.44, h * 0.68)
      ..quadraticBezierTo(w * 0.37, h * 0.96, w * 0.26, h * 0.92)
      ..lineTo(w * 0.16, h * 0.56)
      ..quadraticBezierTo(w * 0.04, h * 0.28, w * 0.18, h * 0.14)
      ..close();

    canvas.drawPath(path, paint);

    if (withShine) {
      final shinePaint = Paint()
        ..color = const Color(0xFF38C7C4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromLTWH(w * 0.24, h * 0.20, w * 0.26, h * 0.26),
        3.3,
        1.2,
        false,
        shinePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ToothPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.withShine != withShine;
}
