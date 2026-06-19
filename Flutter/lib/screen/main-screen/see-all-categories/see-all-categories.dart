
import 'package:flutter/material.dart';

import '../../../constant/widget/Category_Chip.dart';
import 'doctor_card.dart';


class AllDoctorsScreen extends StatelessWidget {
  const AllDoctorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text("All Doctors"),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔍 Search
              TextField(
                decoration: InputDecoration(
                  hintText: "Search doctor...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              /// 🏷️ Categories
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  children: const [
                    CategoryChip(title: "All", selected: true),
                    CategoryChip(title: "General"),
                    CategoryChip(title: "Cardiologist"),
                    CategoryChip(title: "Dentist"),
                    CategoryChip(title: "Pulmono"),
                    CategoryChip(title: "Neurology"),
                    CategoryChip(title: "Gastro"),
                    CategoryChip(title: "Laborato"),
                    CategoryChip(title: "Vaccinat"),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// 📊 Count + Sort
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "532 founds",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        "Default",
                        style: TextStyle(color: Colors.grey),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.swap_vert, size: 18),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              /// 👨‍⚕️ Doctors List
              Expanded(
                child: ListView.separated(
                  itemCount: 4,
                  separatorBuilder: (_, __) =>
                  const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final doctors = [
                      const DoctorCard(
                        name: "Dr. David Patel",
                        specialty: "Cardiologist",
                        clinic: "Cardiology Center, USA",
                        rating: "5.0",
                        reviews: "1,872 Reviews",
                        image: "assets/images/doc1.png",
                      ),
                      const DoctorCard(
                        name: "Dr. Jessica Turner",
                        specialty: "Gynecologist",
                        clinic: "Women's Clinic, Seattle, USA",
                        rating: "4.9",
                        reviews: "127 Reviews",
                        image: "assets/images/doc2.png",
                      ),
                      const DoctorCard(
                        name: "Dr. Michael Johnson",
                        specialty: "Orthopedic Surgery",
                        clinic: "Maple Associates, NY, USA",
                        rating: "4.7",
                        reviews: "5,223 Reviews",
                        image: "assets/images/doc3.png",
                      ),
                      const DoctorCard(
                        name: "Dr. Emily Walker",
                        specialty: "Pediatrics",
                        clinic: "Serenity Pediatrics Clinic",
                        rating: "5.0",
                        reviews: "405 Reviews",
                        image: "assets/images/doc4.png",
                      ),
                    ];
                    return doctors[index];
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


