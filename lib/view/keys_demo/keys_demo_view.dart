import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:importantproject/view_model/controllers/keys_demo_controller.dart';

class KeysDemoView extends GetView<KeysDemoController> {
  const KeysDemoView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Flutter Keys Masterclass'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'ValueKey & ObjectKey'),
              Tab(text: 'UniqueKey'),
              Tab(text: 'GlobalKey (Form)'),
              Tab(text: 'GlobalKey (RenderBox)'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildValueKeyDemo(),
            _buildUniqueKeyDemo(),
            _buildGlobalKeyFormDemo(),
            _buildGlobalKeyRenderBoxDemo(),
          ],
        ),
      ),
    );
  }

  Widget _buildValueKeyDemo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ValueKey & ObjectKey Demo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Keys preserve widget state and identity when items are swapped or reordered in dynamic lists.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: controller.swapItems,
            icon: const Icon(Icons.swap_vert),
            label: const Text('Swap First Two Items'),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Obx(
              () => ListView.builder(
                itemCount: controller.rxColorItems.length,
                itemBuilder: (context, index) {
                  final item = controller.rxColorItems[index];
                  return Card(
                    key: ValueKey(item.id),
                    color: item.color,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('ValueKey: "${item.id}" | Index: $index'),
                      trailing: const Icon(Icons.drag_handle),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUniqueKeyDemo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'UniqueKey Demo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'UniqueKey forces Flutter to discard the old Element node and create a completely fresh widget state.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          Obx(
            () => Container(
              key: controller.rxUniqueKey.value,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple.shade300),
              ),
              child: Column(
                children: [
                  Text(
                    'Subtree Key: ${controller.rxUniqueKey.value}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('This box rebuilds from scratch when key changes!'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: controller.regenerateUniqueKey,
            icon: const Icon(Icons.refresh),
            label: const Text('Generate New UniqueKey'),
          ),
        ],
      ),
    );
  }

  Widget _buildGlobalKeyFormDemo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'GlobalKey<FormState> Demo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'GlobalKey grants access to state across widget tree without setState.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: controller.usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().length < 3) {
                  return 'Username must be at least 3 characters long';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: controller.submitForm,
                icon: const Icon(Icons.check_circle),
                label: const Text('Validate & Submit'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlobalKeyRenderBoxDemo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'GlobalKey (RenderBox Geometry) Demo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Obtain screen position and size of any widget dynamically in GetX controller.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          Container(
            key: controller.widgetKey,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.teal.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Text(
                'Target Widget Being Measured',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: controller.measureWidget,
            icon: const Icon(Icons.straighten),
            label: const Text('Measure Target Geometry'),
          ),
          const SizedBox(height: 16),
          Obx(
            () => Card(
              color: Colors.grey.shade100,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  controller.rxMeasuredSize.value,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
