import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Simulator3DScreen extends StatefulWidget {
  const Simulator3DScreen({super.key});

  @override
  State<Simulator3DScreen> createState() => _Simulator3DScreenState();
}

class _Simulator3DScreenState extends State<Simulator3DScreen> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'SelectionChannel',
        onMessageReceived: (msg) {
          _onChargeSelected(msg.message);
        },
      )
      ..loadFlutterAsset('assets/3d/index.html');
  }

  Future<void> addPositiveCharge() async {
    await controller.runJavaScript('addCharge(500);');
  }

  Future<void> addNegativeCharge() async {
    await controller.runJavaScript('addCharge(-500);');
  }

  String? selectedChargeId;

void _onChargeSelected(String chargeId) {
  setState(() {
    selectedChargeId = chargeId;
  });

  _showChargeEditor(chargeId);
}
void _showChargeEditor(String id) {
  final valueCtrl = TextEditingController();

  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF1E1E2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(20),
      ),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Text(
              "Carga $id",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: valueCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(
                signed: true,
              ),
              style: const TextStyle(
                color: Colors.white,
              ),
              decoration: const InputDecoration(
                labelText: "Valor",
                labelStyle: TextStyle(
                  color: Colors.white70,
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {

                  final value =
                      double.tryParse(
                        valueCtrl.text,
                      );

                  if (value == null) {
                    return;
                  }

                  await controller.runJavaScript(
                    'updateCharge("$id",$value);',
                  );

                  Navigator.pop(context);
                },
                child: const Text(
                  "Guardar",
                ),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: () async {

                  await controller.runJavaScript(
                    'removeCharge("$id");',
                  );

                  Navigator.pop(context);
                },
                child: const Text(
                  "Eliminar",
                ),
              ),
            ),

          ],
        ),
      );
    },
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(title: const Text('Electric Field 3D')),

      body: WebViewWidget(controller: controller),

      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'pos',
            backgroundColor: Colors.red,
            onPressed: addPositiveCharge,
            child: const Icon(Icons.add),
          ),

          const SizedBox(height: 10),

          FloatingActionButton(
            heroTag: 'neg',
            backgroundColor: Colors.blue,
            onPressed: addNegativeCharge,
            child: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }
}
