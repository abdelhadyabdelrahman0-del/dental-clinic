import 'package:flutter/material.dart';
import '../models/clinic_models.dart';
import 'welcome_screen.dart';
import 'upload_screen.dart';
import 'doctors_screen.dart';
import 'cases_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ClinicStore.instance,
      builder: (context, _) {
        final user = ClinicStore.instance.currentUser;
        final casesCount = ClinicStore.instance.casesForCurrentUser.length;
        final bookings = ClinicStore.instance.bookingsForCurrentUser;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('دكتور أسنان أونلاين'),
              actions: [
                TextButton.icon(
                  onPressed: () {
                    ClinicStore.instance.logout();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.switch_account),
                  label: const Text('تغيير المستخدم'),
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (user != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: Colors.teal.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.teal.withValues(alpha: 0.35)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أهلاً بك يا ${user.name} 👋',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text('رقم التليفون: ${user.phone}'),
                        Text('العمر: ${user.age} سنة • النوع: ${user.gender}'),
                        const SizedBox(height: 6),
                        Text(
                          'عدد الحالات: $casesCount • عدد الحجوزات: ${bookings.length}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                        ),
                      ],
                    ),
                  ),
                _tile(
                  context,
                  Icons.camera_alt,
                  'ارفع صورة لسنانك',
                  'ابعت صورة وشرح المشكلة وسيتم إضافتها لحالاتك',
                  const UploadScreen(),
                ),
                _tile(
                  context,
                  Icons.medical_services,
                  'الدكاترة المتخصصين',
                  'شوف الدكاترة وأسعارهم واحجز باسمك ورقمك',
                  const DoctorsScreen(),
                ),
                _tile(
                  context,
                  Icons.folder_open,
                  'حالاتي ($casesCount)',
                  'حالات مخصصة حسب اسمك ورقم تليفونك',
                  const CasesScreen(),
                ),
                const SizedBox(height: 12),
                Text(
                  'حجوزاتي (${bookings.length})',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (bookings.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(14),
                      child: Text('لا توجد حجوزات مسجلة لهذا المستخدم بعد'),
                    ),
                  )
                else
                  ...bookings.map(
                    (b) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.event_available, color: Colors.teal),
                        title: Text(b.doctorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${b.specialty} • ${b.clinic}\nالتاريخ: ${b.date}'),
                        isThreeLine: true,
                        trailing: Text(
                          '${b.price} ج',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tile(BuildContext context, IconData icon, String title, String sub, Widget page) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 36, color: Colors.teal),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(sub),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      ),
    );
  }
}
