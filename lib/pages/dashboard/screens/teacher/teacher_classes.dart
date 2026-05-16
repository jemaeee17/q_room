import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_room/core/constants/app_images.dart';
import 'package:q_room/core/constants/app_colors.dart';
import 'package:q_room/routes/app_routes.dart';
import 'package:q_room/providers/class_provider.dart';

class TeacherClasses extends ConsumerWidget {
  const TeacherClasses({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classesAsync = ref.watch(classesProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 280,
                    width: double.infinity,
                    child: Image.asset(
                      AppImages.teacherDashboardImage,
                      fit: BoxFit.cover,
                    ),
                  ),

                  Container(
                    height: 280,
                    width: double.infinity,
                    color: Colors.black.withValues(alpha: .45),
                  ),

                  const Positioned.fill(
                    child: Center(
                      child: Text(
                        "My Classes",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "My Lists of Classes",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 10),

                    classesAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),

                      error: (e, _) => Center(child: Text("Error: $e")),

                      data: (classes) {
                        if (classes.isEmpty) {
                          return const Text("No classes yet");
                        }

                        return Column(
                          children: classes.entries.map((entry) {
                            return _buildExpandableClassCard(
                              context,
                              entry.key,
                              entry.value,
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpandableClassCard(
    BuildContext context,
    String grade,
    List<String> sections,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        title: Text("Grade $grade"),
        children: sections.map((section) {
          return ListTile(
            title: Text("Section $section"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.studentsListsScreen,
                arguments: {'grade': grade, 'section': section},
              );
            },
          );
        }).toList(),
      ),
    );
  }
}
