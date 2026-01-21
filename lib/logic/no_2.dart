Map<String, dynamic> hitungPrima(int n) {
  List<int> deretPrima = [];
  int totalSum = 0;

  for (int i = 2; i < n; i++) {
    bool isPrime = true;
    
    for (int j = 2; j * j <= i; j++) {
      if (i % j == 0) {
        isPrime = false;
        break;
      }
    }

    if (isPrime) {
      deretPrima.add(i);
      totalSum += i;
    }
  }

  return {
    'deret': deretPrima,
    'jumlah': totalSum,
  };
}