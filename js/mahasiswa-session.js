// Mengisi identitas mahasiswa yang sedang login (nama, NIM, program studi) di halaman mahasiswa.
(function () {
  let user = null;
  try {
    user = window.UnsysarSession ? UnsysarSession.get("mahasiswa") : null;
  } catch (e) {}
  if (!user || !user.nim) return; // pesan "sesi tidak ditemukan" ditangani halaman masing-masing
  const set = (sel, fn) => document.querySelectorAll(sel).forEach(fn);
  set("[data-user-name]", (el) => (el.textContent = user.nama));
  set("[data-user-nim]", (el) => (el.textContent = `NIM ${user.nim}`));
  set("[data-user-line]", (el) => (el.textContent = `NIM: ${user.nim} • Program Studi ${user.program_studi || "-"} • Kampus 3`));
})();
