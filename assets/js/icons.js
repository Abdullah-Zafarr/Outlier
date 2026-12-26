/* Pixel-crisp SVG icons, mode emblems, verdict creatures, and deep-sea guide sprite. */
window.OutlierIcons = (function () {
  const strokeIcon = (size, inner) =>
    `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="square" stroke-linejoin="miter" aria-hidden="true">${inner}</svg>`;

  const uiPaths = {
    dive: '<path d="M12 4v12"/><path d="M8 7h8"/><path d="M5 13c0 4 3 7 7 7s7-3 7-7"/><path d="M5 13h2M17 13h2"/>',
    modes: '<rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/>',
    trophy: '<path d="M6 4h12v5a6 6 0 0 1-12 0V4Z"/><path d="M6 6H3v3h3"/><path d="M18 6h3v3h-3"/><path d="M12 15v5"/><path d="M8 20h8"/>',
    log: '<rect x="5" y="3" width="14" height="18"/><path d="M8 8h8M8 12h8M8 16h5"/>',
    soundOn: '<path d="M11 5 6 9H3v6h3l5 4V5Z"/><path d="M15.5 8.5a5 5 0 0 1 0 7"/><path d="M18.5 5.5a9 9 0 0 1 0 13"/>',
    soundOff: '<path d="M11 5 6 9H3v6h3l5 4V5Z"/><path d="m16 9 6 6"/><path d="m22 9-6 6"/>',
    arrowRight: '<path d="M5 12h14"/><path d="m13 6 6 6-6 6"/>',
    refresh: '<path d="M20 11a8 8 0 1 0 2 5"/><path d="M20 4v7h-7"/>',
    x: '<path d="M18 6 6 18M6 6l12 12"/>',
    check: '<path d="m5 12 5 5L20 7"/>',
    star: '<path d="m12 3 2.7 5.5 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.8 1-6.1-4.4-4.3 6.1-.9L12 3Z"/>',
    surface: '<path d="M12 19V5"/><path d="m6 11 6-6 6 6"/>',
    globe: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18"/><path d="M12 3a13 13 0 0 1 0 18"/><path d="M12 3a13 13 0 0 0 0 18"/>',
    compass: '<circle cx="12" cy="12" r="9"/><polygon points="16 8 14 14 8 16 10 10 16 8"/>',
    film: '<rect x="3" y="4" width="18" height="16"/><path d="M7 4v16M17 4v16M3 9h4M17 9h4M3 15h4M17 15h4"/>',
    scroll: '<rect x="6" y="4" width="12" height="16"/><path d="M9 8h6M9 12h6M9 16h4"/>',
  };

  /* Original pixel-art mode emblems (16x16 grid rendered crisp) */
  const pixelEmblems = {
    globe: `
      <svg width="48" height="48" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="5" y="1" width="6" height="1" fill="#3CE5FF"/>
        <rect x="3" y="2" width="10" height="1" fill="#1D5C82"/>
        <rect x="2" y="3" width="12" height="10" fill="#1B6FA8"/>
        <rect x="1" y="5" width="14" height="6" fill="#1B6FA8"/>
        <rect x="3" y="13" width="10" height="1" fill="#14446B"/>
        <rect x="5" y="14" width="6" height="1" fill="#0E2E4A"/>
        <rect x="4" y="4" width="4" height="3" fill="#4ADE80"/>
        <rect x="3" y="6" width="3" height="3" fill="#22C55E"/>
        <rect x="9" y="5" width="4" height="2" fill="#4ADE80"/>
        <rect x="10" y="7" width="3" height="4" fill="#22C55E"/>
        <rect x="6" y="10" width="3" height="2" fill="#16A34A"/>
        <rect x="4" y="3" width="2" height="1" fill="#A5F3FC" opacity="0.65"/>
      </svg>`,
    compass: `
      <svg width="48" height="48" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="5" y="1" width="6" height="1" fill="#67E8F9"/>
        <rect x="3" y="2" width="10" height="12" fill="#13284A"/>
        <rect x="2" y="3" width="12" height="10" fill="#13284A"/>
        <rect x="5" y="14" width="6" height="1" fill="#1D4E6E"/>
        <rect x="4" y="3" width="8" height="10" fill="#0A162B"/>
        <rect x="3" y="5" width="10" height="6" fill="#0A162B"/>
        <rect x="9" y="4" width="2" height="2" fill="#FF4F7B"/>
        <rect x="8" y="6" width="2" height="2" fill="#FF4F7B"/>
        <rect x="7" y="7" width="2" height="2" fill="#F2F7FF"/>
        <rect x="6" y="8" width="2" height="2" fill="#3CE5FF"/>
        <rect x="5" y="10" width="2" height="2" fill="#3CE5FF"/>
        <rect x="7" y="2" width="2" height="1" fill="#F7C948"/>
      </svg>`,
    film: `
      <svg width="48" height="48" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="2" y="3" width="12" height="3" fill="#F2F7FF"/>
        <rect x="3" y="3" width="2" height="3" fill="#FF4F7B"/>
        <rect x="7" y="3" width="2" height="3" fill="#FF4F7B"/>
        <rect x="11" y="3" width="2" height="3" fill="#FF4F7B"/>
        <rect x="2" y="6" width="12" height="8" fill="#182742"/>
        <rect x="2" y="6" width="12" height="1" fill="#3CE5FF"/>
        <rect x="4" y="8" width="8" height="1" fill="#94A8C4"/>
        <rect x="4" y="10" width="5" height="1" fill="#94A8C4"/>
        <rect x="10" y="10" width="2" height="2" fill="#F7C948"/>
        <rect x="2" y="13" width="12" height="1" fill="#0C1628"/>
      </svg>`,
    trophy: `
      <svg width="48" height="48" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="4" y="2" width="8" height="1" fill="#FDE68A"/>
        <rect x="4" y="3" width="8" height="6" fill="#F7C948"/>
        <rect x="2" y="4" width="2" height="3" fill="#D99B1C"/>
        <rect x="12" y="4" width="2" height="3" fill="#D99B1C"/>
        <rect x="5" y="4" width="2" height="3" fill="#FEF08A"/>
        <rect x="5" y="9" width="6" height="1" fill="#D99B1C"/>
        <rect x="7" y="10" width="2" height="2" fill="#B47D0E"/>
        <rect x="5" y="12" width="6" height="2" fill="#F7C948"/>
        <rect x="4" y="14" width="8" height="1" fill="#926008"/>
      </svg>`,
    scroll: `
      <svg width="48" height="48" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="3" y="2" width="10" height="2" fill="#E6D5B0"/>
        <rect x="2" y="2" width="1" height="2" fill="#C49A52"/>
        <rect x="13" y="2" width="1" height="2" fill="#C49A52"/>
        <rect x="4" y="4" width="8" height="8" fill="#F4EBD2"/>
        <rect x="5" y="6" width="6" height="1" fill="#6D5A3E"/>
        <rect x="5" y="8" width="6" height="1" fill="#6D5A3E"/>
        <rect x="5" y="10" width="4" height="1" fill="#B45309"/>
        <rect x="3" y="12" width="10" height="2" fill="#E6D5B0"/>
        <rect x="2" y="12" width="1" height="2" fill="#C49A52"/>
        <rect x="13" y="12" width="1" height="2" fill="#C49A52"/>
      </svg>`,
    waves: `
      <svg width="48" height="48" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="2" y="3" width="3" height="1" fill="#3CE5FF"/>
        <rect x="5" y="2" width="4" height="1" fill="#67E8F9"/>
        <rect x="9" y="3" width="5" height="1" fill="#3CE5FF"/>
        <rect x="1" y="7" width="4" height="1" fill="#4ADE80"/>
        <rect x="5" y="6" width="4" height="1" fill="#86EFAC"/>
        <rect x="9" y="7" width="6" height="1" fill="#4ADE80"/>
        <rect x="2" y="11" width="5" height="1" fill="#FF4F7B"/>
        <rect x="7" y="10" width="4" height="1" fill="#FF85A6"/>
        <rect x="11" y="11" width="3" height="1" fill="#FF4F7B"/>
        <rect x="6" y="13" width="4" height="1" fill="#F7C948"/>
      </svg>`,
  };

  /* Verdict sea creature sprites rendered above the tier headline */
  const creatureSprites = {
    miss: `
      <svg width="56" height="56" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="5" y="4" width="5" height="5" fill="#4E738E"/>
        <rect x="6" y="3" width="3" height="1" fill="#89B4CE"/>
        <rect x="6" y="5" width="2" height="1" fill="#E0F4FF"/>
        <rect x="4" y="6" width="1" height="2" fill="#6489A4"/>
        <rect x="10" y="6" width="1" height="2" fill="#325168"/>
        <rect x="6" y="9" width="3" height="1" fill="#2A4458"/>
        <rect x="10" y="10" width="3" height="3" fill="#4E738E"/>
        <rect x="11" y="11" width="1" height="1" fill="#E0F4FF"/>
      </svg>`,
    plankton: `
      <svg width="56" height="56" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="4" y="5" width="2" height="2" fill="#94A3B8"/>
        <rect x="9" y="4" width="3" height="3" fill="#CBD5E1"/>
        <rect x="10" y="5" width="1" height="1" fill="#FFFFFF"/>
        <rect x="6" y="9" width="3" height="3" fill="#94A3B8"/>
        <rect x="7" y="10" width="1" height="1" fill="#F1F5F9"/>
        <rect x="3" y="11" width="2" height="2" fill="#64748B"/>
        <rect x="11" y="10" width="1" height="1" fill="#CBD5E1"/>
      </svg>`,
    too_clever: `
      <svg width="62" height="56" viewBox="0 0 18 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="2" y="4" width="3" height="3" fill="#FB923C"/>
        <rect x="13" y="4" width="3" height="3" fill="#FB923C"/>
        <rect x="3" y="3" width="2" height="1" fill="#FDBA74"/>
        <rect x="13" y="3" width="2" height="1" fill="#FDBA74"/>
        <rect x="4" y="6" width="10" height="5" fill="#EA580C"/>
        <rect x="5" y="5" width="8" height="5" fill="#FB923C"/>
        <rect x="6" y="6" width="2" height="2" fill="#0B172B"/>
        <rect x="10" y="6" width="2" height="2" fill="#0B172B"/>
        <rect x="6" y="6" width="1" height="1" fill="#FFFFFF"/>
        <rect x="10" y="6" width="1" height="1" fill="#FFFFFF"/>
        <rect x="3" y="10" width="2" height="2" fill="#C2410C"/>
        <rect x="5" y="11" width="2" height="2" fill="#C2410C"/>
        <rect x="11" y="11" width="2" height="2" fill="#C2410C"/>
        <rect x="13" y="10" width="2" height="2" fill="#C2410C"/>
      </svg>`,
    schooler: `
      <svg width="64" height="56" viewBox="0 0 18 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="5" y="5" width="8" height="6" fill="#2563EB"/>
        <rect x="4" y="6" width="10" height="4" fill="#60A5FA"/>
        <rect x="3" y="7" width="1" height="2" fill="#60A5FA"/>
        <rect x="6" y="4" width="5" height="1" fill="#93C5FD"/>
        <rect x="7" y="3" width="3" height="1" fill="#1D4ED8"/>
        <rect x="6" y="11" width="4" height="1" fill="#1D4ED8"/>
        <rect x="13" y="5" width="2" height="2" fill="#1D4ED8"/>
        <rect x="13" y="9" width="2" height="2" fill="#1D4ED8"/>
        <rect x="15" y="4" width="1" height="8" fill="#60A5FA"/>
        <rect x="5" y="7" width="2" height="2" fill="#0B172B"/>
        <rect x="5" y="7" width="1" height="1" fill="#FFFFFF"/>
      </svg>`,
    rare: `
      <svg width="68" height="56" viewBox="0 0 20 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="8" y="3" width="4" height="2" fill="#5EEAD4"/>
        <rect x="5" y="5" width="10" height="3" fill="#2DD4BF"/>
        <rect x="2" y="6" width="16" height="2" fill="#14B8A6"/>
        <rect x="4" y="8" width="12" height="2" fill="#0D9488"/>
        <rect x="7" y="10" width="6" height="2" fill="#2DD4BF"/>
        <rect x="9" y="12" width="2" height="3" fill="#5EEAD4"/>
        <rect x="10" y="14" width="3" height="1" fill="#0D9488"/>
        <rect x="7" y="5" width="1" height="1" fill="#0B172B"/>
        <rect x="12" y="5" width="1" height="1" fill="#0B172B"/>
      </svg>`,
    deep_cut: `
      <svg width="56" height="60" viewBox="0 0 16 17" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="4" y="2" width="8" height="2" fill="#A5F3FC"/>
        <rect x="3" y="4" width="10" height="4" fill="#3CE5FF"/>
        <rect x="4" y="5" width="3" height="2" fill="#FFFFFF" opacity="0.65"/>
        <rect x="5" y="8" width="6" height="1" fill="#0891B2"/>
        <rect x="4" y="9" width="1" height="5" fill="#3CE5FF"/>
        <rect x="6" y="9" width="1" height="7" fill="#67E8F9"/>
        <rect x="9" y="9" width="1" height="6" fill="#3CE5FF"/>
        <rect x="11" y="9" width="1" height="5" fill="#67E8F9"/>
        <rect x="7" y="11" width="2" height="1" fill="#FF4F7B"/>
      </svg>`,
    outlier: `
      <svg width="68" height="60" viewBox="0 0 18 16" shape-rendering="crispEdges" aria-hidden="true">
        <rect x="5" y="1" width="2" height="2" fill="#F7C948"/>
        <rect x="9" y="1" width="2" height="2" fill="#F7C948"/>
        <rect x="6" y="2" width="4" height="2" fill="#FDE68A"/>
        <rect x="4" y="4" width="9" height="8" fill="#D99B1C"/>
        <rect x="3" y="5" width="11" height="6" fill="#F7C948"/>
        <rect x="5" y="6" width="2" height="2" fill="#0B172B"/>
        <rect x="5" y="6" width="1" height="1" fill="#FFFFFF"/>
        <rect x="13" y="5" width="2" height="2" fill="#D99B1C"/>
        <rect x="13" y="9" width="2" height="2" fill="#D99B1C"/>
        <rect x="15" y="4" width="2" height="8" fill="#F7C948"/>
        <rect x="1" y="4" width="2" height="2" fill="#3CE5FF"/>
        <rect x="2" y="3" width="2" height="1" fill="#FDE68A"/>
        <rect x="4" y="10" width="4" height="1" fill="#FFFFFF"/>
      </svg>`,
  };

  /* Original pixel-art deep-sea coral krill companion */
  const companionSprite = `
    <svg width="64" height="64" viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="4" y="1" width="1" height="3" fill="#FF4F7B"/>
      <rect x="3" y="0" width="1" height="2" fill="#FF85A6"/>
      <rect x="6" y="1" width="1" height="2" fill="#FF4F7B"/>
      <rect x="5" y="3" width="6" height="3" fill="#FF4F7B"/>
      <rect x="4" y="4" width="2" height="2" fill="#FF85A6"/>
      <rect x="6" y="4" width="1" height="1" fill="#0B172B"/>
      <rect x="7" y="4" width="1" height="1" fill="#FFFFFF"/>
      <rect x="7" y="6" width="5" height="3" fill="#E11D48"/>
      <rect x="8" y="6" width="3" height="2" fill="#FF4F7B"/>
      <rect x="9" y="9" width="4" height="2" fill="#BE123C"/>
      <rect x="8" y="11" width="4" height="2" fill="#FF4F7B"/>
      <rect x="5" y="12" width="3" height="2" fill="#E11D48"/>
      <rect x="3" y="13" width="3" height="2" fill="#FF4F7B"/>
      <rect x="6" y="7" width="1" height="2" fill="#F7C948"/>
      <rect x="10" y="7" width="1" height="2" fill="#F7C948"/>
      <rect x="5" y="9" width="3" height="1" fill="#3CE5FF"/>
      <rect x="6" y="10" width="2" height="1" fill="#67E8F9"/>
    </svg>`;

  return {
    get(name, size = 18) {
      return strokeIcon(size, uiPaths[name] || uiPaths.compass);
    },
    emblem(iconKey) {
      return pixelEmblems[iconKey] || pixelEmblems.compass;
    },
    creature(tierOrStatus) {
      return creatureSprites[tierOrStatus] || creatureSprites.miss;
    },
    companion() {
      return companionSprite;
    },
  };
})();
