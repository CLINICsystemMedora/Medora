// data/prescription_repository/prescription_repository.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import '../../model/prescription_model.dart';

abstract class PrescriptionRepository {
  Future<List<PrescriptionModel>> getPrescriptions({
    required String doctorId,
    required String token,
  });

  Future<String> downloadPrescription(PrescriptionModel prescription);
}

@LazySingleton(as: PrescriptionRepository)
class PrescriptionRepositoryImpl implements PrescriptionRepository {
  final http.Client client;

  static const String baseUrl = 'https://clinic4.runasp.net';

  PrescriptionRepositoryImpl(this.client);

  @override
  Future<List<PrescriptionModel>> getPrescriptions({
    required String doctorId,
    required String token,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/User/GetPrescription/$doctorId');

      final response = await client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List data =
        decoded is List ? decoded : (decoded['data'] ?? []);

        return data
            .map((e) => PrescriptionModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw Exception('Server error: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to load prescriptions: $e');
    }
  }

  @override
  Future<String> downloadPrescription(PrescriptionModel prescription) async {
    try {
      final uri = Uri.parse(prescription.prescriptionUrl);

      final response = await client.get(uri);

      if (response.statusCode != 200) {
        throw Exception('Download failed: ${response.statusCode}');
      }

      final urlPath = uri.path;
      final ext     = urlPath.contains('.')
          ? urlPath.substring(urlPath.lastIndexOf('.'))
          : '.png';

      final dir      = await getApplicationDocumentsDirectory();
      final fileName =
          'prescription_${prescription.doctorId}_${DateTime.now().millisecondsSinceEpoch}$ext';
      final file = File('${dir.path}/$fileName');

      await file.writeAsBytes(response.bodyBytes);

      return file.path;
    } catch (e) {
      throw Exception('Failed to download prescription: $e');
    }
  }
}