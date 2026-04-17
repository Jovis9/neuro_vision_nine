import 'package:flutter_test/flutter_test.dart';
import 'package:neurovisionnine/models/prediction_result.dart';

void main() {
  test('CIFAR classes mapping remains stable', () {
    expect(cifarClasses.length, 10);
    expect(cifarClasses.first, 'Avion');
    expect(cifarClasses.last, 'Camion');
    expect(cifarClasses.toSet().length, 10);
    expect(unknownClassLabel.isNotEmpty, isTrue);
  });
}
