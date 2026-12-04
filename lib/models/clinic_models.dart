import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class PatientProfile {
  final String name;
  final int age;
  final String gender; // 'ذكر' أو 'أنثى'
  final String phone;

  const PatientProfile({
    required this.name,
    required this.age,
    required this.gender,
    required this.phone,
  });

  Map<String, dynamic> toJson() =>
      {'name': name, 'age': age, 'gender': gender, 'phone': phone};

  factory PatientProfile.fromJson(Map<String, dynamic> j) => PatientProfile(
        name: j['name'] as String,
        age: j['age'] as int,
        gender: j['gender'] as String,
        phone: j['phone'] as String,
      );
}

class Doctor {
  final String name;
  final String specialty;
  final int price;
  final double rating;
  final String clinic;

  const Doctor({
    required this.name,
    required this.specialty,
    required this.price,
    required this.rating,
    required this.clinic,
  });
}

class DentalCase {
  final String id;
  final String ownerName;
  final String ownerPhone;
  final String title;
  final String status; // 'قيد المراجعة' أو 'تم التشخيص'
  final String diagnosis;
  final String date;
  final String? imagePath; // مسار الصورة على الجهاز

  const DentalCase({
    required this.id,
    required this.ownerName,
    required this.ownerPhone,
    required this.title,
    required this.status,
    required this.diagnosis,
    required this.date,
    this.imagePath,
  });

  DentalCase copyWith({
    String? status,
    String? diagnosis,
    String? title,
  }) {
    return DentalCase(
      id: id,
      ownerName: ownerName,
      ownerPhone: ownerPhone,
      title: title ?? this.title,
      status: status ?? this.status,
      diagnosis: diagnosis ?? this.diagnosis,
      date: date,
      imagePath: imagePath,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerName': ownerName,
        'ownerPhone': ownerPhone,
        'title': title,
        'status': status,
        'diagnosis': diagnosis,
        'date': date,
        'imagePath': imagePath,
      };

  factory DentalCase.fromJson(Map<String, dynamic> j) => DentalCase(
        id: j['id'] as String,
        ownerName: j['ownerName'] as String,
        ownerPhone: j['ownerPhone'] as String,
        title: j['title'] as String,
        status: j['status'] as String,
        diagnosis: j['diagnosis'] as String,
        date: j['date'] as String,
        imagePath: j['imagePath'] as String?,
      );
}

class ClinicBooking {
  final String id;
  final String ownerName;
  final String ownerPhone;
  final String doctorName;
  final String specialty;
  final String clinic;
  final int price;
  final String date;

  const ClinicBooking({
    required this.id,
    required this.ownerName,
    required this.ownerPhone,
    required this.doctorName,
    required this.specialty,
    required this.clinic,
    required this.price,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerName': ownerName,
        'ownerPhone': ownerPhone,
        'doctorName': doctorName,
        'specialty': specialty,
        'clinic': clinic,
        'price': price,
        'date': date,
      };

  factory ClinicBooking.fromJson(Map<String, dynamic> j) => ClinicBooking(
        id: j['id'] as String,
        ownerName: j['ownerName'] as String,
        ownerPhone: j['ownerPhone'] as String,
        doctorName: j['doctorName'] as String,
        specialty: j['specialty'] as String,
        clinic: j['clinic'] as String,
        price: j['price'] as int,
        date: j['date'] as String,
      );
}

class ClinicStore extends ChangeNotifier {
  ClinicStore._internal();

  static final ClinicStore instance = ClinicStore._internal();

  Directory? _dir;
  File? get _dataFile => _dir == null ? null : File('${_dir!.path}/clinic_data.json');

  /// لازم تتنده مرة واحدة في main() قبل runApp.
  Future<void> init() async {
    try {
      _dir = await getApplicationDocumentsDirectory();
      final file = _dataFile!;
      if (await file.exists()) {
        final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        _allCases
          ..clear()
          ..addAll((data['cases'] as List)
              .map((e) => DentalCase.fromJson(e as Map<String, dynamic>)));
        _allBookings
          ..clear()
          ..addAll((data['bookings'] as List)
              .map((e) => ClinicBooking.fromJson(e as Map<String, dynamic>)));
        final u = data['user'];
        _currentUser =
            u == null ? null : PatientProfile.fromJson(u as Map<String, dynamic>);
        return;
      }
    } catch (e) {
      debugPrint('ClinicStore.init failed: $e');
      _allCases.clear();
      _allBookings.clear();
      _currentUser = null;
    }
    _seedInitialCases();
    await _save();
  }

  Future<void> _save() async {
    final file = _dataFile;
    if (file == null) return;
    try {
      final data = {
        'user': _currentUser?.toJson(),
        'cases': _allCases.map((c) => c.toJson()).toList(),
        'bookings': _allBookings.map((b) => b.toJson()).toList(),
      };
      await file.writeAsString(jsonEncode(data), flush: true);
    } catch (e) {
      debugPrint('ClinicStore._save failed: $e');
    }
  }

  Future<String?> _saveImage(String caseId, Uint8List bytes) async {
    final dir = _dir;
    if (dir == null) return null;
    try {
      final imgDir = Directory('${dir.path}/images');
      if (!await imgDir.exists()) await imgDir.create(recursive: true);
      final file = File('${imgDir.path}/$caseId.jpg');
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (e) {
      debugPrint('save image failed: $e');
      return null;
    }
  }

  PatientProfile? _currentUser;
  PatientProfile? get currentUser => _currentUser;

  final List<Doctor> doctors = const [
    Doctor(
      name: 'د. أحمد سمير',
      specialty: 'حشو وعلاج جذور',
      price: 300,
      rating: 4.8,
      clinic: 'مدينة نصر، القاهرة',
    ),
    Doctor(
      name: 'د. منى خالد',
      specialty: 'تقويم أسنان',
      price: 500,
      rating: 4.9,
      clinic: 'المعادي، القاهرة',
    ),
    Doctor(
      name: 'د. يوسف عادل',
      specialty: 'جراحة وخلع',
      price: 400,
      rating: 4.6,
      clinic: 'الجيزة',
    ),
    Doctor(
      name: 'د. سارة محمود',
      specialty: 'تجميل أسنان',
      price: 700,
      rating: 4.7,
      clinic: 'التجمع الخامس',
    ),
    Doctor(
      name: 'د. كريم حسن',
      specialty: 'أسنان أطفال',
      price: 250,
      rating: 4.5,
      clinic: 'الإسكندرية',
    ),
  ];

  final List<DentalCase> _allCases = [];
  final List<ClinicBooking> _allBookings = [];

  void _seedInitialCases() {
    _allCases.addAll([
      const DentalCase(
        id: 'c-101',
        ownerName: 'أحمد حسن',
        ownerPhone: '01012345678',
        title: 'ألم في الضرس السفلي',
        status: 'تم التشخيص',
        diagnosis: 'تسوس متوسط. المقترح: حشو تجميلي. التكلفة التقريبية 300 جنيه.',
        date: '2026-11-20',
      ),
      const DentalCase(
        id: 'c-102',
        ownerName: 'أحمد حسن',
        ownerPhone: '01012345678',
        title: 'نزيف بسيط عند التفريش',
        status: 'قيد المراجعة',
        diagnosis: 'جاري مراجعة الصورة من أخصائي اللثة.',
        date: '2026-11-24',
      ),
      const DentalCase(
        id: 'c-201',
        ownerName: 'مريم محمود',
        ownerPhone: '01198765432',
        title: 'حساسية مع المشروبات الباردة',
        status: 'تم التشخيص',
        diagnosis: 'تآكل خفيف في طبقة المينا. يُنصح بمعجون مزيل للحساسية ومتابعة.',
        date: '2026-11-28',
      ),
    ]);

    _allBookings.addAll([
      const ClinicBooking(
        id: 'b-101',
        ownerName: 'أحمد حسن',
        ownerPhone: '01012345678',
        doctorName: 'د. أحمد سمير',
        specialty: 'حشو وعلاج جذور',
        clinic: 'مدينة نصر، القاهرة',
        price: 300,
        date: '2026-11-25',
      ),
    ]);
  }

  void registerUser(PatientProfile profile) {
    _currentUser = profile;
    final cleanPhone = profile.phone.trim();
    final hasCasesForUser = _allCases.any((c) => c.ownerPhone == cleanPhone);

    if (!hasCasesForUser) {
      final isFemale = profile.gender == 'أنثى';
      _allCases.add(
        DentalCase(
          id: 'case-${DateTime.now().millisecondsSinceEpoch}',
          ownerName: profile.name.trim(),
          ownerPhone: cleanPhone,
          title: isFemale ? 'فحص دوري وتجميل الابتسامة' : 'فحص دوري وألم خفيف بالأسنان',
          status: 'قيد المراجعة',
          diagnosis:
              'تم فتح ملف طبي خاص بـ ${profile.name.trim()} (${profile.age} سنة - ${profile.gender}). بانتظار مراجعة الطبيب أو رفع صورة للسن.',
          date: _todayString(),
        ),
      );
    }

    notifyListeners();
    _save();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
    _save();
  }

  List<DentalCase> get casesForCurrentUser {
    final user = _currentUser;
    if (user == null) return const [];
    final cleanPhone = user.phone.trim();
    return _allCases
        .where((c) => c.ownerPhone == cleanPhone)
        .toList()
        .reversed
        .toList();
  }

  List<ClinicBooking> get bookingsForCurrentUser {
    final user = _currentUser;
    if (user == null) return const [];
    final cleanPhone = user.phone.trim();
    return _allBookings
        .where((b) => b.ownerPhone == cleanPhone)
        .toList()
        .reversed
        .toList();
  }

  Future<void> addCaseForCurrentUser({
    required String description,
    Uint8List? imageBytes,
  }) async {
    final user = _currentUser;
    if (user == null) return;

    final caseId = 'case-${DateTime.now().millisecondsSinceEpoch}';
    final imagePath =
        imageBytes == null ? null : await _saveImage(caseId, imageBytes);

    final cleanDesc = description.trim().isEmpty
        ? 'استشارة وفحص صورة للأسنان'
        : description.trim();

    final shortTitle =
        cleanDesc.length > 36 ? '${cleanDesc.substring(0, 36)}...' : cleanDesc;

    _allCases.add(
      DentalCase(
        id: caseId,
        ownerName: user.name.trim(),
        ownerPhone: user.phone.trim(),
        title: shortTitle,
        status: 'قيد المراجعة',
        diagnosis:
            'تم استلام الحالة من ${user.name.trim()} (${user.phone.trim()}) وجاري مراجعتها بواسطة الطبيب.',
        date: _todayString(),
        imagePath: imagePath,
      ),
    );
    notifyListeners();
    await _save();
  }

  void markCaseDiagnosed(String caseId, String doctorDiagnosis) {
    final index = _allCases.indexWhere((c) => c.id == caseId);
    if (index == -1) return;

    final finalDiagnosis = doctorDiagnosis.trim().isEmpty
        ? 'تم الفحص المبدئي: يُنصح بجلسة كشف وتنظيف أو حشو حسب الحالة. التكلفة التقريبية 350 جنيه.'
        : doctorDiagnosis.trim();

    _allCases[index] = _allCases[index].copyWith(
      status: 'تم التشخيص',
      diagnosis: finalDiagnosis,
    );
    notifyListeners();
    _save();
  }

  void deleteCase(String caseId) {
    final idx = _allCases.indexWhere((c) => c.id == caseId);
    if (idx == -1) return;
    final path = _allCases[idx].imagePath;
    _allCases.removeAt(idx);
    if (path != null) {
      File(path).delete().catchError((_) => File(path));
    }
    notifyListeners();
    _save();
  }

  void addBooking(Doctor doctor) {
    final user = _currentUser;
    if (user == null) return;

    _allBookings.add(
      ClinicBooking(
        id: 'book-${DateTime.now().millisecondsSinceEpoch}',
        ownerName: user.name.trim(),
        ownerPhone: user.phone.trim(),
        doctorName: doctor.name,
        specialty: doctor.specialty,
        clinic: doctor.clinic,
        price: doctor.price,
        date: _todayString(),
      ),
    );
    notifyListeners();
    _save();
  }

  String _todayString() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }
}
