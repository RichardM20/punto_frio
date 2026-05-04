import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/controllers/create_supplier_controller.dart';

class _FakeSupplierRepo extends Fake implements OperationalExpenseRepository {
  @override
  Future<String> createSupplier(CreateSupplierParams params) async =>
      'supplier-id-1';
}

void main() {
  late CreateSupplierController controller;

  setUp(() {
    Get.testMode = true;
    controller = CreateSupplierController(repository: _FakeSupplierRepo());
    controller.onInit();
  });

  tearDown(() {
    controller.onClose();
    Get.reset();
  });

  test('canSubmitDraft exige nombre', () {
    expect(controller.canSubmitDraft, isFalse);

    controller.nameController.text = 'Distribuidora ACME';
    controller.update();
    expect(controller.canSubmitDraft, isTrue);
  });

  test('submit devuelve id cuando el repositorio responde', () async {
    controller.nameController.text = 'Proveedor X';
    final id = await controller.submit();
    expect(id, 'supplier-id-1');
  });
}
