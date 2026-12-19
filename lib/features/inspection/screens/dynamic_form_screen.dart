import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/dynamic_form_controller.dart';

class DynamicFormScreen extends StatelessWidget {
  final int leadId;
  const DynamicFormScreen({super.key, required this.leadId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DynamicFormController(leadId: leadId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Property Survey', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          Obx(() => controller.currentPosition.value != null 
            ? const Icon(Icons.location_on, color: Colors.greenAccent)
            : const Icon(Icons.location_off, color: Colors.redAccent)),
          const SizedBox(width: 16),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...controller.formFields.map((field) => _buildField(field, controller)),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: controller.isSubmitting.value ? null : controller.submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: controller.isSubmitting.value 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Submit Survey', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildField(dynamic field, DynamicFormController controller) {
    String type = field['type'] ?? 'text';
    String label = field['label'] ?? field['name'] ?? 'Field';
    String name = field['name'] ?? 'field';

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.text),
          ),
          const SizedBox(height: 8),
          if (type == 'text' || type == 'number' || type == 'textarea')
            TextField(
              maxLines: type == 'textarea' ? 4 : 1,
              keyboardType: type == 'number' ? TextInputType.number : TextInputType.text,
              onChanged: (val) => controller.formData[name] = val,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                hintText: 'Enter $label',
                contentPadding: const EdgeInsets.all(16),
              ),
            )
          else if (type == 'select' || type == 'dropdown')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: DropdownButtonHideUnderline(
                child: DropdownButtonFormField<String>(
                  items: (field['options'] as List? ?? []).map((opt) {
                    return DropdownMenuItem(value: opt.toString(), child: Text(opt.toString()));
                  }).toList(),
                  onChanged: (val) => controller.formData[name] = val,
                  decoration: const InputDecoration(border: InputBorder.none),
                ),
              ),
            )
          else if (type == 'file' || type == 'image')
            Obx(() => Column(
              children: [
                if (controller.pickedImages.containsKey(name))
                  Container(
                    height: 200,
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: FileImage(File(controller.pickedImages[name]!.path)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                InkWell(
                  onTap: () => controller.pickImage(name),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary, style: BorderStyle.none),
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          controller.pickedImages.containsKey(name) ? 'Change Photo' : 'Add Photo',
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ))
        ],
      ),
    );
  }
}
