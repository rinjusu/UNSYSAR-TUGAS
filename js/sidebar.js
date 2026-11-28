// Sidebar petugas (satu sumber untuk semua halaman petugas).
// Pemakaian di HTML: <aside id="app-sidebar" data-active="dashboard"></aside>
(function () {
  const MENU = [
    { path: "dashboard", href: "dashboard.html", icon: "dashboard", label: "Dashboard & Ringkasan" },
    { path: "katalog-buku", href: "katalog-buku.html", icon: "menu_book", label: "Katalog & Inventaris" },
    { path: "sirkulasi", href: "sirkulasi.html", icon: "sync_alt", label: "Sirkulasi & Peminjaman" },
    { path: "data-master", href: "data-master.html", icon: "group", label: "Data Master & Anggota" },
    { path: "akses-loker", href: "akses-loker.html", icon: "qr_code_scanner", label: "Akses & Loker" },
  ];
  const BASE = "flex items-center gap-3 px-3.5 py-3 rounded-lg transition-all";
  const ACTIVE = "bg-primary text-on-primary font-semibold";
  const IDLE = "text-on-surface-variant hover:bg-surface-container-high hover:text-on-surface text-sm font-medium";

  function render() {
    const aside = document.getElementById("app-sidebar");
    if (!aside) return;
    const active = aside.dataset.active;
    aside.className = "fixed left-0 top-0 h-screen w-72 bg-surface-container-low flex flex-col z-50";
    aside.innerHTML = `
      <div class="p-6 flex items-center gap-3.5">
        <img alt="UNSYSAR Logo" class="h-10 w-auto object-contain flex-shrink-0" src="../assets/logo.png">
        <div>
          <h1 class="font-headline text-lg font-bold tracking-tight text-primary leading-tight">UNSYSAR</h1>
          <p class="text-xs text-on-surface-variant font-medium leading-none mt-1">UPT Perpustakaan UIN Walisongo</p>
        </div>
      </div>
      <div class="px-4 py-2"><p class="px-3 text-[11px] font-bold uppercase tracking-wider text-secondary">Menu Utama</p></div>
      <nav class="flex-1 px-3 space-y-1.5 overflow-y-auto">
        ${MENU.map(
          (m) => `
        <a class="${BASE} ${m.path === active ? ACTIVE : IDLE}" ${m.path === active ? 'aria-current="page"' : ""} href="${m.href}">
          <span class="material-symbols-outlined text-[22px]">${m.icon}</span><span>${m.label}</span>
        </a>`,
        ).join("")}
      </nav>
      <div class="p-4 mx-3 mb-4 rounded-xl bg-surface-container flex items-center justify-between text-xs">
        <div class="flex items-center gap-2"><span class="w-2 h-2 rounded-full bg-primary"></span><span class="text-xs text-secondary font-medium">Sistem Sirkulasi Online</span></div>
      </div>`;
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", render);
  else render();
})();
