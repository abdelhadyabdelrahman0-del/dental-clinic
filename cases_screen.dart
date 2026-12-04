import 'dart:io';
import 'package:flutter/material.dart';
import '../models/clinic_models.dart';

class CasesScreen extends StatelessWidget {
  const CasesScreen({super.key});

  void _openCaseDetails(BuildContext context, DentalCase dentalCase) {
    final diagnosisController = TextEditingController(text: dentalCase.diagnosis);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        final done = dentalCase.status == 'تم التشخيص';

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(
              left: 18,
              right: 18,
              top: 18,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          dentalCase.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Chip(
                        label: Text(dentalCase.status),
                        backgroundColor: done
                            ? Colors.green.withValues(alpha: 0.15)
                            : Colors.orange.withValues(alpha: 0.15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'المريض: ${dentalCase.ownerName} • هاتف: ${dentalCase.ownerPhone} • التاريخ: ${dentalCase.date}',
                    style: const TextStyle(fontSize: 12.5, color: Colors.grey),
                  ),
                  if (dentalCase.imagePath != null &&
                      File(dentalCase.imagePath!).existsSync()) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        File(dentalCase.imagePath!),
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextField(
                    controller: diagnosisController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'التشخيص / ملاحظات الطبيب',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () {
                      ClinicStore.instance.markCaseDiagnosed(
                        dentalCase.id,
                        diagnosisController.text,
                      );
                      Navigator.pop(sheetContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم تحديث الحالة إلى: تم التشخيص')),
                      );
                    },
                    icon: const Icon(Icons.verified_outlined),
                    label: const Text('اعتماد كـ "تم التشخيص"'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    onPressed: () {
                      ClinicStore.instance.deleteCase(dentalCase.id);
                      Navigator.pop(sheetContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم حذف الحالة')),
                      );
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('حذف الحالة'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).whenComplete(diagnosisController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ClinicStore.instance,
      builder: (context, _) {
        final user = ClinicStore.instance.currentUser;
        final cases = ClinicStore.instance.casesForCurrentUser;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              title: Text(user != null ? 'حالات ${user.name}' : 'حالاتي'),
            ),
            body: cases.isEmpty
                ? const Center(child: Text('لا توجد حالات مسجلة لهذا المستخدم بعد'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: cases.length,
                    itemBuilder: (context, i) {
                      final c = cases[i];
                      final done = c.status == 'تم التشخيص';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _openCaseDetails(context, c),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      done ? Icons.check_circle : Icons.hourglass_top,
                                      color: done ? Colors.green : Colors.orange,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        c.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      c.date,
                                      style: const TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'المريض: ${c.ownerName} • هاتف: ${c.ownerPhone}',
                                  style: const TextStyle(fontSize: 12.5, color: Colors.teal),
                                ),
                                const Divider(),
                                Text('الحالة: ${c.status}'),
                                const SizedBox(height: 4),
                                Text(c.diagnosis),
                                const SizedBox(height: 6),
                                const Text(
                                  'اضغط لعرض التفاصيل أو اعتماد التشخيص أو الحذف',
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
