/* Sleek astronomical SVG icons, mode emblems, and NASA-style PNG planet badges. */
window.OutlierIcons = (function () {
  const strokeIcon = (size, inner) =>
    `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${inner}</svg>`;

  const uiPaths = {
    play: '<circle cx="12" cy="12" r="9"/><path d="M10 8.5 16 12l-6 3.5V8.5Z" fill="currentColor" stroke="none"/>',
    orbit: '<circle cx="12" cy="12" r="3"/><ellipse cx="12" cy="12" rx="10" ry="4.2" transform="rotate(-24 12 12)"/><circle cx="19.2" cy="8.8" r="1.4" fill="currentColor" stroke="none"/>',
    modes: '<rect x="3.5" y="3.5" width="7" height="7" rx="1.5"/><rect x="13.5" y="3.5" width="7" height="7" rx="1.5"/><rect x="3.5" y="13.5" width="7" height="7" rx="1.5"/><rect x="13.5" y="13.5" width="7" height="7" rx="1.5"/>',
    trophy: '<path d="M7 4h10v5a5 5 0 0 1-10 0V4Z"/><path d="M7 6H4v2.5A2.5 2.5 0 0 0 6.5 11H7"/><path d="M17 6h3v2.5a2.5 2.5 0 0 1-2.5 2.5H17"/><path d="M12 14v5"/><path d="M8.5 19h7"/>',
    log: '<path d="M12 12a4 4 0 1 0-4-4 4 4 0 0 0 4 4Z"/><path d="M4.5 20a7.5 7.5 0 0 1 15 0"/>',
    soundOn: '<path d="M11 5 6 9H3v6h3l5 4V5Z"/><path d="M15.5 8.8a4.5 4.5 0 0 1 0 6.4"/><path d="M18.5 6a8.5 8.5 0 0 1 0 12"/>',
    soundOff: '<path d="M11 5 6 9H3v6h3l5 4V5Z"/><path d="m16 9.5 5 5"/><path d="m21 9.5-5 5"/>',
    sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2.5v2.2M12 19.3v2.2M4.9 4.9l1.6 1.6M17.5 17.5l1.6 1.6M2.5 12h2.2M19.3 12h2.2M4.9 19.1l1.6-1.6M17.5 6.5l1.6-1.6"/>',
    moon: '<path d="M20.2 14.5A8.2 8.2 0 1 1 9.5 3.8a6.4 6.4 0 0 0 10.7 10.7Z"/>',
    arrowRight: '<path d="M5 12h14"/><path d="m13 6 6 6-6 6"/>',
    x: '<path d="M18 6 6 18M6 6l12 12"/>',
    check: '<path d="m5 12.5 4.5 4.5L19 7.5"/>',
    star: '<path d="m12 3.5 2.5 5.1 5.6.8-4.1 4 1 5.6L12 16.3 7 19l1-5.6-4.1-4 5.6-.8L12 3.5Z"/>',
    chevron: '<path d="m9 6 6 6-6 6"/>',
  };

  const modeEmblems = {
    waves: `
      <svg width="36" height="36" viewBox="0 0 36 36" fill="none" aria-hidden="true">
        <circle cx="18" cy="18" r="15" stroke="currentColor" stroke-opacity="0.16" stroke-width="1.2"/>
        <ellipse cx="18" cy="18" rx="13" ry="5.5" transform="rotate(-24 18 18)" stroke="#38BDF8" stroke-width="1.5"/>
        <ellipse cx="18" cy="18" rx="13" ry="5.5" transform="rotate(24 18 18)" stroke="#FBBF24" stroke-opacity="0.7" stroke-width="1.2"/>
        <circle cx="18" cy="18" r="3.5" fill="#F59E0B"/>
        <circle cx="29" cy="13" r="2" fill="#38BDF8"/>
      </svg>`,
    globe: `
      <svg width="36" height="36" viewBox="0 0 36 36" fill="none" aria-hidden="true">
        <circle cx="18" cy="18" r="12" stroke="#38BDF8" stroke-width="1.6"/>
        <ellipse cx="18" cy="18" rx="5.5" ry="12" stroke="#38BDF8" stroke-opacity="0.65" stroke-width="1.3"/>
        <path d="M6.8 14h22.4M6.8 22h22.4" stroke="#38BDF8" stroke-opacity="0.55" stroke-width="1.2"/>
        <circle cx="23" cy="12" r="2" fill="#34D399"/>
      </svg>`,
    compass: `
      <svg width="36" height="36" viewBox="0 0 36 36" fill="none" aria-hidden="true">
        <circle cx="18" cy="18" r="12" stroke="#A78BFA" stroke-width="1.6"/>
        <polygon points="23.5,12.5 19.6,19.6 12.5,23.5 16.4,16.4" stroke="#A78BFA" stroke-width="1.4" fill="rgba(167,139,250,0.2)"/>
        <circle cx="18" cy="18" r="1.6" fill="#F8FAFC"/>
      </svg>`,
    film: `
      <svg width="36" height="36" viewBox="0 0 36 36" fill="none" aria-hidden="true">
        <rect x="6" y="8" width="24" height="20" rx="3" stroke="#FB7185" stroke-width="1.6"/>
        <path d="M11 8v20M25 8v20M6 14h5M25 14h5M6 22h5M25 22h5" stroke="#FB7185" stroke-opacity="0.65" stroke-width="1.3"/>
        <path d="M16 14.5 22 18l-6 3.5v-7Z" fill="#FB7185"/>
      </svg>`,
    trophy: `
      <svg width="36" height="36" viewBox="0 0 36 36" fill="none" aria-hidden="true">
        <path d="M12 9h12v7a6 6 0 0 1-12 0V9Z" stroke="#FBBF24" stroke-width="1.6" fill="rgba(251,191,36,0.12)"/>
        <path d="M12 11H8.5v3a3.5 3.5 0 0 0 3.5 3.5M24 11h3.5v3a3.5 3.5 0 0 1-3.5 3.5" stroke="#FBBF24" stroke-width="1.5"/>
        <path d="M18 22v5M13.5 27h9" stroke="#FBBF24" stroke-width="1.6" stroke-linecap="round"/>
      </svg>`,
    scroll: `
      <svg width="36" height="36" viewBox="0 0 36 36" fill="none" aria-hidden="true">
        <path d="M10 8h16v20H10z" rx="2" stroke="#FB923C" stroke-width="1.5" fill="rgba(251,146,60,0.08)"/>
        <path d="M13.5 13h9M13.5 18h9M13.5 23h6" stroke="#FB923C" stroke-width="1.5" stroke-linecap="round"/>
        <circle cx="24" cy="11" r="2.2" fill="#FBBF24"/>
      </svg>`,
  };

  const VALID_PLANETS = ['mercury', 'venus', 'earth', 'jupiter', 'saturn', 'pluto'];

  return {
    get(name, size = 18) {
      return strokeIcon(size, uiPaths[name] || uiPaths.orbit);
    },
    emblem(key) {
      return modeEmblems[key] || modeEmblems.globe;
    },
    planet(key, size = 64) {
      if (VALID_PLANETS.includes(key)) {
        const w = key === 'saturn' ? Math.round(size * 1.65) : size;
        return `<img class="planet-sprite-badge" src="assets/img/${key}.webp?v=3" width="${w}" height="${size}" alt="" aria-hidden="true">`;
      }
      return `
        <svg width="${size}" height="${size}" viewBox="0 0 64 64" aria-hidden="true">
          <circle cx="32" cy="32" r="20" fill="rgba(148,163,184,0.12)" stroke="rgba(148,163,184,0.38)" stroke-width="1.4" stroke-dasharray="4 4"/>
          <path d="M25 25l14 14M39 25 25 39" stroke="#94A3B8" stroke-width="2.2" stroke-linecap="round"/>
        </svg>`;
    },
  };
})();
