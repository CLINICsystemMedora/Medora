// // features/prescription/screens/prescription_detail_screen.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// import '../../../constant/app-color/app-color.dart';
// import '../../../di.dart';
// import '../../../model/prescription_model.dart';
// import 'prescription_viewmodel.dart'; // PrescriptionViewModel + PrescriptionDetailState
//
// class PrescriptionDetailScreen extends StatefulWidget {
//   static const routeName = 'prescription_detail';
//
//   const PrescriptionDetailScreen({super.key});
//
//   @override
//   State<PrescriptionDetailScreen> createState() =>
//       _PrescriptionDetailScreenState();
// }
//
// class _PrescriptionDetailScreenState
//     extends State<PrescriptionDetailScreen> {
//   late final PrescriptionViewModel _viewModel;
//   late PrescriptionModel _prescription;
//
//   @override
//   void initState() {
//     super.initState();
//     _viewModel = getIt<PrescriptionViewModel>();
//   }
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     final args = ModalRoute.of(context)!.settings.arguments;
//     if (args is PrescriptionModel) {
//       _prescription = args;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider.value(
//       value: _viewModel,
//       child: BlocListener<PrescriptionViewModel, PrescriptionDetailState>(
//         listener: (context, state) {
//           if (state.downloadedFilePath != null && !state.isDownloading) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content:         const Text('✅ Downloaded & opened successfully'),
//                 backgroundColor: Colors.green.shade700,
//                 behavior:        SnackBarBehavior.floating,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12)),
//               ),
//             );
//           }
//           if (state.errorMessage != null && !state.isDownloading) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content:         Text('❌ ${state.errorMessage}'),
//                 backgroundColor: Colors.red.shade700,
//                 behavior:        SnackBarBehavior.floating,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12)),
//               ),
//             );
//           }
//         },
//         child: Scaffold(
//           backgroundColor: const Color(0xFFF7F8FC),
//           appBar: AppBar(
//             backgroundColor: Colors.white,
//             elevation:       0,
//             centerTitle:     true,
//             iconTheme: const IconThemeData(color: Colors.black87),
//             title: const Text(
//               'Prescription Details',
//               style: TextStyle(
//                 color:      Colors.black87,
//                 fontSize:   18,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             actions: [
//               BlocBuilder<PrescriptionViewModel, PrescriptionDetailState>(
//                 builder: (context, state) => IconButton(
//                   onPressed: state.isDownloading
//                       ? null
//                       : () => _viewModel.downloadPrescription(_prescription),
//                   icon: state.isDownloading
//                       ? const SizedBox(
//                     width:  20,
//                     height: 20,
//                     child:  CircularProgressIndicator(
//                         strokeWidth: 2, color: Colors.black87),
//                   )
//                       : const Icon(Icons.download_rounded,
//                       color: Colors.black87),
//                   tooltip: 'Download PDF',
//                 ),
//               ),
//             ],
//           ),
//           body: SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//
//                 // ── Doctor Card ───────────────────────────────────────────
//                 _DoctorCard(prescription: _prescription),
//
//
//
//
//
//                 const SizedBox(height: 24),
//
//                 // ── Download Button ───────────────────────────────────────
//                 BlocBuilder<PrescriptionViewModel, PrescriptionDetailState>(
//                   builder: (context, state) => SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton.icon(
//                       onPressed: state.isDownloading
//                           ? null
//                           : () =>
//                           _viewModel.downloadPrescription(_prescription),
//                       icon: state.isDownloading
//                           ? const SizedBox(
//                         width:  18,
//                         height: 18,
//                         child:  CircularProgressIndicator(
//                             strokeWidth: 2, color: Colors.white),
//                       )
//                           : const Icon(Icons.picture_as_pdf_rounded, size: 20),
//                       label: Text(
//                         state.isDownloading
//                             ? 'Downloading PDF...'
//                             : 'Download Prescription PDF',
//                         style: const TextStyle(
//                           fontSize:   15,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColor.black,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(14)),
//                         elevation: 0,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // ── Doctor Card ───────────────────────────────────────────────────────────────
//
// class _DoctorCard extends StatelessWidget {
//   final PrescriptionModel prescription;
//
//   const _DoctorCard({required this.prescription});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding:    const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color:        Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color:      Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset:     const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius:          32,
//             backgroundColor: const Color(0xFFDBEAFE),
//
//             child: prescription.doctorImage.isEmpty
//                 ? const Icon(Icons.person,
//                 color: Color(0xFF2563EB), size: 32)
//                 : null,
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   prescription.doctorName,
//                   style: const TextStyle(
//                     fontSize:   17,
//                     fontWeight: FontWeight.w700,
//                     color:      Color(0xFF1E293B),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   prescription.doctorSpecialty,
//                   style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     const Icon(Icons.calendar_today_rounded,
//                         size: 13, color: Color(0xFF0EA5E9)),
//                     const SizedBox(width: 4),
//                     Text(
//                       prescription.date,
//                       style: const TextStyle(
//                         fontSize:   13,
//                         color:      Color(0xFF0EA5E9),
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//             decoration: BoxDecoration(
//               color:        const Color(0xFFEFF6FF),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               '#${prescription.id}',
//               style: const TextStyle(
//                 fontSize:   12,
//                 color:      Color(0xFF2563EB),
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ── Section Header ────────────────────────────────────────────────────────────
//
// class _SectionHeader extends StatelessWidget {
//   final IconData icon;
//   final String   title;
//   final int?     count;
//
//   const _SectionHeader({
//     required this.icon,
//     required this.title,
//     this.count,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Container(
//           padding:    const EdgeInsets.all(6),
//           decoration: BoxDecoration(
//             color:        AppColor.black.withOpacity(0.08),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Icon(icon, size: 16, color: AppColor.black),
//         ),
//         const SizedBox(width: 8),
//         Text(
//           title,
//           style: const TextStyle(
//             fontSize:   16,
//             fontWeight: FontWeight.w700,
//             color:      Color(0xFF1E293B),
//           ),
//         ),
//         if (count != null) ...[
//           const SizedBox(width: 6),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//             decoration: BoxDecoration(
//               color:        const Color(0xFF10B981).withOpacity(0.15),
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Text(
//               '$count',
//               style: const TextStyle(
//                 fontSize:   12,
//                 color:      Color(0xFF10B981),
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//         ],
//       ],
//     );
//   }
// }
//
// // ── Medicine Card ─────────────────────────────────────────────────────────────
//
// class _MedicineCard extends StatelessWidget {
//   final PrescriptionMedicine medicine;
//   final int                  index;
//
//   const _MedicineCard({required this.medicine, required this.index});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin:     const EdgeInsets.only(bottom: 10),
//       padding:    const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color:        Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color:      Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset:     const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width:      32,
//             height:     32,
//             decoration: const BoxDecoration(
//               color: Color(0xFF2563EB),
//               shape: BoxShape.circle,
//             ),
//             alignment: Alignment.center,
//             child: Text(
//               '$index',
//               style: const TextStyle(
//                 color:      Colors.white,
//                 fontSize:   13,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   medicine.name,
//                   style: const TextStyle(
//                     fontSize:   15,
//                     fontWeight: FontWeight.w700,
//                     color:      Color(0xFF1E293B),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Wrap(
//                   spacing:    8,
//                   runSpacing: 6,
//                   children: [
//                     _MedicineTag(
//                       icon:  Icons.scale_rounded,
//                       label: medicine.dosage,
//                       color: const Color(0xFF8B5CF6),
//                     ),
//                     _MedicineTag(
//                       icon:  Icons.access_time_rounded,
//                       label: medicine.frequency,
//                       color: const Color(0xFF0EA5E9),
//                     ),
//                     _MedicineTag(
//                       icon:  Icons.date_range_rounded,
//                       label: medicine.duration,
//                       color: const Color(0xFF10B981),
//                     ),
//                   ],
//                 ),
//                 if (medicine.instructions != null &&
//                     medicine.instructions!.isNotEmpty) ...[
//                   const SizedBox(height: 8),
//                   Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color:        const Color(0xFFFFFBEB),
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(
//                           color: const Color(0xFFFDE68A), width: 1),
//                     ),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Icon(Icons.info_outline_rounded,
//                             size: 14, color: Color(0xFFD97706)),
//                         const SizedBox(width: 6),
//                         Expanded(
//                           child: Text(
//                             medicine.instructions!,
//                             style: const TextStyle(
//                               fontSize: 12,
//                               color:    Color(0xFF92400E),
//                               height:   1.4,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _MedicineTag extends StatelessWidget {
//   final IconData icon;
//   final String   label;
//   final Color    color;
//
//   const _MedicineTag({
//     required this.icon,
//     required this.label,
//     required this.color,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color:        color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 12, color: color),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize:   12,
//               color:      color,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ── Notes Card ────────────────────────────────────────────────────────────────
//
// class _NotesCard extends StatelessWidget {
//   final String notes;
//
//   const _NotesCard({required this.notes});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width:   double.infinity,
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color:        const Color(0xFFF0FDF4),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: const Color(0xFF86EFAC), width: 1),
//       ),
//       child: Text(
//         notes,
//         style: const TextStyle(
//           fontSize: 14,
//           color:    Color(0xFF166534),Color
//           height:   1.6,0xFF166534
//         ),
//       ),
//     );
//   }
// }