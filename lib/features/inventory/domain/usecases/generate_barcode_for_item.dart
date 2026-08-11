import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';

class GenerateBarcodeForItem {
  const GenerateBarcodeForItem();
  
  Either<Failure, String> call() {
    // Generates a random alphanumeric string for Code 128 format (e.g. WRSH-12345678)
    final random = Random();
    final buffer = StringBuffer('WRSH-');
    for (var i = 0; i < 8; i++) {
      buffer.write(random.nextInt(10));
    }
    return Right(buffer.toString());
  }
}
