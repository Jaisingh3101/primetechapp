import 'package:get/get.dart';
import 'package:property/data/api_client.dart';

class AssignedLeadsController extends GetxController {
  final ApiClient api = Get.find<ApiClient>();
  
  final leads = [].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchLeads();
  }

  Future<void> fetchLeads() async {
    isLoading.value = true;
    try {
      final response = await api.getAssignedLeads();
      if (response.statusCode == 200) {
        leads.value = response.data['data']['leads'];
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch assigned leads');
    } finally {
      isLoading.value = false;
    }
  }
}
