/* Nordseetraum – kleines, abhängigkeitsfreies Script (Menü, Lightbox, Checkliste) */
(() => {
  "use strict";

  /* ---------- Menü ---------- */
  const body = document.body;
  const toggle = document.querySelector(".menu-toggle");
  const nav = document.getElementById("site-nav");
  const closeBtn = document.querySelector(".nav-close");
  const backdrop = document.querySelector(".nav-backdrop");

  const setNav = (open) => {
    body.classList.toggle("nav-open", open);
    toggle?.setAttribute("aria-expanded", String(open));
    nav?.setAttribute("aria-hidden", String(!open));
    if (open) closeBtn?.focus(); else toggle?.focus();
  };
  toggle?.addEventListener("click", () => setNav(true));
  closeBtn?.addEventListener("click", () => setNav(false));
  backdrop?.addEventListener("click", () => setNav(false));
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape" && body.classList.contains("nav-open")) setNav(false);
  });

  /* ---------- Lightbox ---------- */
  const galleries = document.querySelectorAll("[data-gallery]");
  if (galleries.length && "HTMLDialogElement" in window) {
    const dlg = document.createElement("dialog");
    dlg.className = "lightbox";
    dlg.setAttribute("aria-label", "Bildansicht");
    dlg.innerHTML = `
      <div class="lb-top"><span class="lb-count" aria-live="polite"></span>
        <button class="lb-btn lb-close" type="button" aria-label="Schließen">&times;</button></div>
      <div class="lb-stage"><img alt=""></div>
      <div class="lb-caption"></div>
      <button class="lb-btn lb-prev" type="button" aria-label="Vorheriges Bild">&#8249;</button>
      <button class="lb-btn lb-next" type="button" aria-label="Nächstes Bild">&#8250;</button>`;
    body.appendChild(dlg);

    const img = dlg.querySelector("img");
    const cap = dlg.querySelector(".lb-caption");
    const count = dlg.querySelector(".lb-count");
    let items = [];
    let idx = 0;

    const show = (i) => {
      idx = (i + items.length) % items.length;
      const btn = items[idx];
      img.src = btn.dataset.full;
      img.alt = btn.querySelector("img")?.alt || "";
      cap.textContent = img.alt;
      count.textContent = `${idx + 1} / ${items.length}`;
      // Nachbarbild vorladen
      const next = items[(idx + 1) % items.length];
      if (next) new Image().src = next.dataset.full;
    };

    galleries.forEach((g) => {
      const btns = [...g.querySelectorAll("button[data-full]")];
      btns.forEach((b, i) => b.addEventListener("click", () => {
        items = btns; show(i); dlg.showModal();
      }));
    });

    dlg.querySelector(".lb-close").addEventListener("click", () => dlg.close());
    dlg.querySelector(".lb-prev").addEventListener("click", () => show(idx - 1));
    dlg.querySelector(".lb-next").addEventListener("click", () => show(idx + 1));
    dlg.addEventListener("click", (e) => { if (e.target === dlg || e.target.classList.contains("lb-stage")) dlg.close(); });
    dlg.addEventListener("keydown", (e) => {
      if (e.key === "ArrowLeft") show(idx - 1);
      if (e.key === "ArrowRight") show(idx + 1);
    });

    // Wischen auf dem Smartphone
    let x0 = null;
    dlg.addEventListener("touchstart", (e) => { x0 = e.touches[0].clientX; }, { passive: true });
    dlg.addEventListener("touchend", (e) => {
      if (x0 === null) return;
      const dx = e.changedTouches[0].clientX - x0;
      if (Math.abs(dx) > 50) show(idx + (dx < 0 ? 1 : -1));
      x0 = null;
    });
  }

  /* ---------- Abreise-Checkliste (Status lokal merken) ---------- */
  const list = document.querySelector("[data-checklist]");
  if (list) {
    const key = "nordseetraum-abreise";
    let saved = {};
    try { saved = JSON.parse(localStorage.getItem(key)) || {}; } catch (_) {}
    list.querySelectorAll("input[type=checkbox]").forEach((cb, i) => {
      cb.checked = !!saved[i];
      cb.addEventListener("change", () => {
        saved[i] = cb.checked;
        try { localStorage.setItem(key, JSON.stringify(saved)); } catch (_) {}
      });
    });
    document.querySelector("[data-checklist-reset]")?.addEventListener("click", () => {
      saved = {};
      try { localStorage.removeItem(key); } catch (_) {}
      list.querySelectorAll("input[type=checkbox]").forEach((cb) => { cb.checked = false; });
    });
  }
})();
