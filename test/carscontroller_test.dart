import 'package:flutter_application_1/controllers/carscontroller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  test('category selection filters cars and clearing restores all cars', () {
    final controller = CarsController()
      ..cars.assignAll([
        {'id': 1, 'name': 'Lexus RX 350', 'category_id': 2},
        {'id': 2, 'name': 'Toyota Prado TX', 'category_id': 2},
        {'id': 3, 'name': 'Honda Fit', 'category_id': 4},
      ]);

    controller.selectCategory(2, 'SUVs');
    expect(controller.visibleCars.map((car) => car['name']), [
      'Lexus RX 350',
      'Toyota Prado TX',
    ]);

    controller.clearCategoryFilter();
    expect(controller.visibleCars, hasLength(3));
  });
}
