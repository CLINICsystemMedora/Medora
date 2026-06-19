// features/prescription/screens/user_prescriptions_screen.dart
import 'package:appointment2/screen/main-screen/prescription/prescription_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di.dart';
import '../../../model/prescription_model.dart';

class UserPrescriptionsScreen extends StatelessWidget {
  static const routeName = 'user_prescriptions';

  final String doctorId;

  const UserPrescriptionsScreen({super.key, required this.doctorId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PrescriptionCubit>()..load(doctorId: doctorId),
      child: const _UserPrescriptionsView(),
    );
  }
}

class _UserPrescriptionsView extends StatelessWidget {
  const _UserPrescriptionsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation:       0,
        centerTitle:     true,
        iconTheme:       const IconThemeData(color: Colors.black87),
        title: const Text(
          'My Prescriptions',
          style: TextStyle(
            color:      Colors.black87,
            fontSize:   18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BlocBuilder<PrescriptionCubit, PrescriptionState>(
        builder: (context, state) {
          if (state.status == PrescriptionStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF0A6E6E)),
            );
          }

          if (state.status == PrescriptionStatus.failure) {
            return _ErrorView(
              message: state.errorMessage ?? 'Something went wrong',
              onRetry: () {
                final cubit = context.read<PrescriptionCubit>();
                final id    = cubit.lastDoctorId;
                if (id != null) cubit.load(doctorId: id);
              },
            );
          }

          if (state.prescriptions.isEmpty) {
            return const _EmptyView();
          }

          return ListView.builder(
            padding:     const EdgeInsets.all(16),
            itemCount:   state.prescriptions.length,
            itemBuilder: (context, i) =>
                _PrescriptionCard(prescription: state.prescriptions[i]),
          );
        },
      ),
    );
  }
}

// ── Card ──────────────────────────────────────────────────────────────────────

class _PrescriptionCard extends StatelessWidget {
  final PrescriptionModel prescription;
  const _PrescriptionCard({required this.prescription});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:     const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: const Color(0xFFDDECEC), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Header ────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color:        Color(0xFFE6F4F4),
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius:          22,
                  backgroundColor: Color(0xFFB2D8D8),
                  child: Icon(Icons.person_rounded,
                      color: Color(0xFF0A6E6E), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        prescription.doctorName,
                        style: const TextStyle(
                          fontSize:   15,
                          fontWeight: FontWeight.w700,
                          color:      Color(0xFF0A6E6E),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        prescription.doctorCategory,
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF5A8A8A)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.verified_rounded,
                    color: Color(0xFF0A6E6E), size: 20),
              ],
            ),
          ),

          // ── Prescription image ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                prescription.prescriptionUrl,
                width: double.infinity,
                height: 220,
                fit: BoxFit.contain,
                // ✅ Add timeout via headers trick isn't enough — wrap with FutureBuilder instead:
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : Container(
                  height: 220,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(color: Color(0xFF0A6E6E)),
                      const SizedBox(height: 8),
                      Text(
                        '${((progress.cumulativeBytesLoaded / (progress.expectedTotalBytes ?? 1)) * 100).toInt()}%',
                        style: const TextStyle(color: Color(0xFF8FA9B2), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                errorBuilder: (_, error, __) => Container(
                  height: 220,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_off_rounded, size: 48, color: Color(0xFF8FA9B2)),
                      const SizedBox(height: 8),
                      const Text(
                        'Could not load image',
                        style: TextStyle(color: Color(0xFF8FA9B2), fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Server may be unavailable',
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty ─────────────────────────────────────────────────────────────────────

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_outlined,
              size: 64, color: Color(0xFFB0C4CA)),
          SizedBox(height: 16),
          Text(
            'No prescriptions yet',
            style: TextStyle(
              fontSize:   17,
              fontWeight: FontWeight.w600,
              color:      Color(0xFF8FA9B2),
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Your doctor's prescriptions will appear here",
            style: TextStyle(fontSize: 13, color: Color(0xFFB0C4CA)),
          ),
        ],
      ),
    );
  }
}

// ── Error ─────────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String       message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded,
                size: 56, color: Color(0xFFB0C4CA)),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Color(0xFF8FA9B2)),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon:      const Icon(Icons.refresh_rounded),
              label:     const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0A6E6E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}