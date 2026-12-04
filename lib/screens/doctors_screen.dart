import 'package:flutter/material.dart';
import '../models/clinic_models.dart';

class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({super.key});

  void _book(BuildContext context, Doctor d) {
    final user = ClinicStore.instance.currentUser;
    showDialog(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد الحجز'),
          content: Text(
            'المريض: ${user?.name ?? 'غير مسجل'} (${user?.phone ?? '-'})\n'
            'حجز كشف مع ${d.name}\n'
            'التخصص: ${d.specialty}\n'
            'السعر: ${d.price} جنيه',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                ClinicStore.instance.addBooking(d);
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم الحجز مع ${d.name} وإضافته إلى حجوزاتك')),
                );
              },
              child: const Text('تأكيد'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctors = ClinicStore.instance.doctors;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('الدكاترة المتخصصين')),
        body: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: doctors.length,
          itemBuilder: (context, i) {
            final d = doctors[i];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(child: Icon(Icons.person)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d.name,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              Text(d.specialty),
                              Text(d.clinic, style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 18),
                            Text('${d.rating}'),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${d.price} جنيه',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                        ),
                        FilledButton(
                          onPressed: () => _book(context, d),
                          child: const Text('احجز'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
