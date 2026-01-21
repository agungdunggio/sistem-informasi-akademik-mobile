List<int> cariAngkaGandaManual(List<int> input) {
  List<int> hasil = [];

  for (int i = 0; i < input.length; i++) {
    bool ditemukanGandaPositif = false;

    for (int j = i + 1; j < input.length; j++) {
      if (input[i] == input[j] && input[i] >= 0) {
        ditemukanGandaPositif = true;
        break;
      }
    }

    if (ditemukanGandaPositif) {
      bool sudahAdaDiHasil = false;
      for (int k = 0; k < hasil.length; k++) {
        if (input[i] == hasil[k]) {
          sudahAdaDiHasil = true;
          break;
        }
      }

      if (!sudahAdaDiHasil) {
        hasil.add(input[i]);
      }
    }
  }

  return hasil;
}