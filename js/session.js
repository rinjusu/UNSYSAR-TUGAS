// js/session.js — sesi demo per peran.
// Disimpan di localStorage dengan key terpisah supaya sesi petugas dan
// mahasiswa bisa aktif bersamaan di satu browser (tanpa incognito).
(function () {
  const PREFIX = "unsysar_user_";
  const ROLES = ["mahasiswa", "petugas"];

  function get(role) {
    try {
      const raw = localStorage.getItem(PREFIX + role);
      return raw ? JSON.parse(raw) : null;
    } catch (e) {
      return null;
    }
  }

  function set(role, user) {
    try {
      localStorage.setItem(PREFIX + role, JSON.stringify(user));
    } catch (e) {}
  }

  function clear(role) {
    try {
      localStorage.removeItem(PREFIX + role);
    } catch (e) {}
  }

  // Halaman dilindungi: jika belum login pada peran tsb, lempar ke login.
  function require(role, redirect) {
    if (get(role)) return true;
    window.location.replace(redirect || "../index.html");
    return false;
  }

  // Pindahkan sesi lama (sessionStorage) ke penyimpanan baru sekali saja.
  function migrateLegacy() {
    try {
      const role = sessionStorage.getItem("unsysar_role");
      const raw = sessionStorage.getItem("unsysar_user");
      if (role && raw && !localStorage.getItem(PREFIX + role)) {
        localStorage.setItem(PREFIX + role, raw);
      }
      sessionStorage.removeItem("unsysar_role");
      sessionStorage.removeItem("unsysar_user");
    } catch (e) {}
  }

  migrateLegacy();
  window.UnsysarSession = { get, set, clear, require, ROLES };
})();
