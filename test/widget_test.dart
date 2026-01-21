import 'package:flutter_test/flutter_test.dart';
import 'package:sistem_informasi_akademik/logic/no_1.dart';
import 'package:sistem_informasi_akademik/logic/no_2.dart';
import 'package:sistem_informasi_akademik/logic/no_4.dart';

void main() {
  test('Uji Algoritma Angka Ganda Manual', () {
    final input1 = [3, 7, 3, 5, 9, 3, 5, 8, 5];
    final input2 = [1, 1, 1, 2, 2, 3, 4, 5];

    final output1 = cariAngkaGandaManual(input1);
    final output2 = cariAngkaGandaManual(input2);

    expect(output1, [3, 5]);
    expect(output2, [1, 2]);
  });

  test('Uji Algoritma Balik String', () {
    final input = 'Hello, World!';
    final output = balikString(input);

    expect(output, '!dlroW ,olleH');
    expect(balikString('INDONESIA'), 'AISENODNI');
    expect(balikString('LARAVEL'), 'LEVARAL');
  });

  test('Bilangan Prima', () {
    final hasil6 = hitungPrima(6);
    expect(hasil6['deret'], [2, 3, 5]);
    expect(hasil6['jumlah'], 10);

    final hasil12 = hitungPrima(12);
    expect(hasil12['deret'], [2, 3, 5, 7, 11]);
    expect(hasil12['jumlah'], 28);
  });  
}