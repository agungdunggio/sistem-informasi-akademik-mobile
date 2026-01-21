String balikString(String teks) {
  if (teks.length <= 1) {
    return teks;
  }
  return teks[teks.length - 1] + balikString(teks.substring(0, teks.length - 1));
}