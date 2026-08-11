import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/features/inventory/domain/usecases/generate_barcode_for_item.dart';

void main() {
  test('should generate a 13 character Code 128 string starting with WRSH-', () {
    final usecase = const GenerateBarcodeForItem();
    final result = usecase();

    expect(result.isRight(), true);
    result.fold(
      (l) => fail('Should not return failure'),
      (r) {
        expect(r.length, 13);
        expect(r.startsWith('WRSH-'), true);
      },
    );
  });
}
