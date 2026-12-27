/* Sleek astronomical Solar System stage (Sun -> Pluto) using NASA-style PNG sprites,
   pulsing solar corona waves, fiery rocket ignition blast, and cinematic camera zoom tracking. */
(function () {
  'use strict';

  const PLANETS = [
    { key: 'mercury', tier: 'plankton',   label: 'MERCURY', au: 0.4,  xFrac: 0.20,  yFrac: 0.86,  radius: 20 },
    { key: 'venus',   tier: 'too_clever', label: 'VENUS',   au: 0.7,  xFrac: 0.24,  yFrac: 0.62,  radius: 30 },
    { key: 'earth',   tier: 'schooler',   label: 'EARTH',   au: 1.0,  xFrac: 0.24,  yFrac: 0.34,  radius: 34 },
    { key: 'jupiter', tier: 'rare',       label: 'JUPITER', au: 5.2,  xFrac: 0.50,  yFrac: 0.84,  radius: 50 },
    { key: 'saturn',  tier: 'deep_cut',   label: 'SATURN',  au: 9.5,  xFrac: 0.79,  yFrac: 0.58,  radius: 48, isWide: true },
    { key: 'pluto',   tier: 'outlier',    label: 'PLUTO',   au: 39.5, xFrac: 0.86,  yFrac: 0.24,  radius: 28 },
  ];

  const TIER_TO_PLANET = {};
  PLANETS.forEach((p) => { TIER_TO_PLANET[p.tier] = p; });

  /* ---------- Web Audio Space + Rocket Thrust Synthesizer ---------- */
  const AudioEngine = (function () {
    let ctx = null;
    let muted = false;
    let rumbleBuffer = null;
    try {
      muted = localStorage.getItem('outlier_muted') === '1';
    } catch {
      muted = false;
    }

    function ensureCtx() {
      if (muted) return null;
      if (!ctx) {
        const Ctor = window.AudioContext || window.webkitAudioContext;
        if (!Ctor) return null;
        ctx = new Ctor();
      }
      if (ctx.state === 'suspended') {
        ctx.resume().catch(() => {});
      }
      return ctx;
    }

    function tone(freq, dur, type = 'sine', gainVal = 0.06, delay = 0, slideTo = null) {
      const c = ensureCtx();
      if (!c) return;
      const now = c.currentTime + delay;
      const osc = c.createOscillator();
      const g = c.createGain();
      osc.type = type;
      osc.frequency.setValueAtTime(freq, now);
      if (slideTo !== null) {
        osc.frequency.exponentialRampToValueAtTime(Math.max(40, slideTo), now + dur);
      }
      g.gain.setValueAtTime(0.0001, now);
      g.gain.linearRampToValueAtTime(gainVal, now + 0.018);
      g.gain.exponentialRampToValueAtTime(0.0001, now + dur);
      osc.connect(g);
      g.connect(c.destination);
      osc.start(now);
      osc.stop(now + dur + 0.03);
    }

    function ensureRumbleBuffer(c) {
      if (rumbleBuffer && rumbleBuffer.sampleRate === c.sampleRate) {
        return rumbleBuffer;
      }
      const sampleRate = c.sampleRate;
      const length = sampleRate * 2;
      const buffer = c.createBuffer(1, length, sampleRate);
      const data = buffer.getChannelData(0);
      let last = 0;
      for (let i = 0; i < length; i++) {
        const white = Math.random() * 2 - 1;
        last = (last + 0.05 * white) / 1.05;
        data[i] = last * 3.2;
      }
      rumbleBuffer = buffer;
      return buffer;
    }

    function rocketRumble(durationSec = 4.0) {
      const c = ensureCtx();
      if (!c) return;
      const src = c.createBufferSource();
      src.buffer = ensureRumbleBuffer(c);
      src.loop = true;

      const filter = c.createBiquadFilter();
      filter.type = 'lowpass';
      const now = c.currentTime;
      filter.frequency.setValueAtTime(140, now);
      filter.frequency.exponentialRampToValueAtTime(520, now + durationSec * 0.31);
      filter.frequency.exponentialRampToValueAtTime(220, now + durationSec);

      const g = c.createGain();
      g.gain.setValueAtTime(0.0001, now);
      g.gain.linearRampToValueAtTime(0.11, now + 0.25);
      g.gain.setValueAtTime(0.095, now + durationSec * 0.65);
      g.gain.exponentialRampToValueAtTime(0.0001, now + durationSec);

      src.connect(filter);
      filter.connect(g);
      g.connect(c.destination);
      src.start(now, Math.random() * 0.5);
      src.stop(now + durationSec + 0.05);
    }

    return {
      isMuted() {
        return muted;
      },
      toggleMute() {
        muted = !muted;
        try {
          localStorage.setItem('outlier_muted', muted ? '1' : '0');
        } catch {}
        if (!muted) tone(620, 0.08, 'sine', 0.045);
        return muted;
      },
      click() {
        tone(540, 0.045, 'triangle', 0.032, 0, 420);
      },
      ping() {
        tone(680, 0.14, 'sine', 0.045, 0, 740);
      },
      start() {
        const c = ensureCtx();
        if (c) ensureRumbleBuffer(c);
        tone(280, 0.18, 'sine', 0.05, 0, 420);
        tone(420, 0.22, 'triangle', 0.045, 0.08, 560);
      },
      launch(tierKey, durationSec = 5.7) {
        const chords = {
          plankton:   [330, 440],
          too_clever: [370, 494],
          schooler:   [392, 523],
          rare:       [440, 587, 659],
          deep_cut:   [494, 659, 784],
          outlier:    [523, 659, 784, 1046],
        };
        const notes = chords[tierKey] || chords.schooler;
        const scale = Math.max(0.5, durationSec / 2.85);
        rocketRumble(2.1 * scale);
        tone(120, 0.7 * scale, 'sawtooth', 0.025, 0.05, 340);
        notes.forEach((n, idx) => {
          tone(n, 0.42, 'sine', 0.045, 1.55 * scale + idx * 0.11);
        });
      },
      verdict(status, tierKey) {
        if (status === 'valid') {
          const top = tierKey === 'outlier' ? 1175 : tierKey === 'deep_cut' ? 988 : 784;
          tone(top, 0.28, 'sine', 0.048, 0.02);
        } else {
          tone(210, 0.16, 'triangle', 0.045, 0, 145);
        }
      },
    };
  })();

  /* ---------- Preload High-Quality WebP Sprites (PNG fallback) ---------- */
  function loadSprites(onReady) {
    const names = ['sun', 'mercury', 'venus', 'earth', 'jupiter', 'saturn', 'pluto', 'spaceship'];
    const map = {};
    names.forEach((name) => {
      const img = new Image();
      img.decoding = 'async';
      let fellBack = false;
      img.onload = () => {
        if (typeof onReady === 'function') onReady(name, img);
      };
      img.onerror = () => {
        if (fellBack) return;
        fellBack = true;
        img.src = `assets/img/${name}.png?v=3`;
      };
      img.src = `assets/img/${name}.webp?v=3`;
      map[name] = img;
    });
    return map;
  }

  /* ---------- Solar System Canvas Stage ---------- */
  const SpaceStage = (function () {
    let canvas = null;
    let ctx = null;
    let width = 0;
    let height = 0;
    let dpr = 1;
    let rafId = null;
    let lastTime = 0;
    let elapsed = 0;
    let theme = 'dark';
    let landingMode = false;
    let stars = [];
    let particles = [];
    let sprites = null;
    let backdropCanvas = null;
    const gradedSprites = {};
    const sparkleSprites = {};
    let rulerDom = null;
    let lastRulerPct = -1;
    let lastRulerAuText = '';
    let lastRulerActiveKey = null;
    const reducedMotion = typeof window.matchMedia === 'function'
      && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    // Cinematic camera state (zooms smoothly into Sun ignition and tracks rocket to destination planet)
    const cam = {
      zoom: 1,
      x: 0,
      y: 0,
      targetZoom: 1,
      targetX: 0,
      targetY: 0,
      shake: 0,
    };

    // Rocket launch sequence state:
    // Phase 1 (0.00 -> 0.26): Ignition at Sun + camera zoom-in + fiery blast buildup
    // Phase 2 (0.26 -> 0.84): Liftoff & flight along curved trajectory to target planet with camera tracking
    // Phase 3 (0.84 -> 1.00): Decelerate into orbit, arrival burst, camera smoothly zooms back to 1.0x
    const flight = {
      active: false,
      cinematic: false,
      elapsed: 0,
      duration: 5.6,
      targetKey: null,
      landedKey: null,
      ignitionPulse: 0,
      arrivalPulse: 0,
      missPulse: 0,
    };

    let currentAu = 0;
    let targetAu = 0;
    let rulerListeners = [];

    function isLight() {
      return theme === 'light';
    }

    function getScale() {
      return Math.max(0.66, Math.min(1.18, Math.min(width / 1360, height / 760)));
    }

    function getSunPos() {
      const r = Math.max(138, Math.min(228, Math.min(width, height) * 0.275));
      return {
        x: width * 0.004,
        y: height * 0.955,
        r,
      };
    }

    function getPlanetPos(planet) {
      const sun = getSunPos();
      const scale = getScale();
      const minY = Math.max(134, 88 + planet.radius * scale * 1.15);
      const baseX = width * planet.xFrac;
      const baseY = Math.max(minY, height * planet.yFrac);
      const baseDist = Math.hypot(baseX - sun.x, baseY - sun.y);
      const baseAng = Math.atan2(baseY - sun.y, baseX - sun.x);

      // Keplerian-inspired orbital glide + visible floating bob (matching Sun/rocket idle cadence)
      const phase = planet.xFrac * 11.3 + planet.yFrac * 7.1;
      const speed = 0.58 / Math.pow(planet.au + 0.5, 0.20);
      const angAmp = 0.055 / Math.sqrt(planet.au + 0.45);
      const drift = Math.sin(elapsed * speed + phase) * angAmp;
      const bobSpeed = 1.25 + (planet.xFrac * 0.45);
      const radialBob = Math.sin(elapsed * bobSpeed + phase * 1.7) * (5.5 * scale);
      const dist = baseDist + radialBob;
      const ang = baseAng + drift;

      return {
        x: sun.x + Math.cos(ang) * dist,
        y: Math.max(minY, sun.y + Math.sin(ang) * dist),
        dist,
        angle: ang,
      };
    }

    function getLaunchPadPos() {
      const sun = getSunPos();
      return {
        x: sun.x + sun.r * 0.76,
        y: sun.y - sun.r * 0.78,
      };
    }

    function getFlightPoint(t, planet) {
      const pad = getLaunchPadPos();
      const dst = getPlanetPos(planet);
      const sx = pad.x;
      const sy = pad.y;

      const mx = (sx + dst.x) * 0.5;
      const my = (sy + dst.y) * 0.5;
      const dx = dst.x - sx;
      const dy = dst.y - sy;
      const len = Math.max(1, Math.hypot(dx, dy));
      const nx = dy / len;
      const ny = -dx / len;
      const lift = planet.key === 'pluto'
        ? Math.min(250, len * 0.30)
        : Math.min(135, len * 0.22);
      const cx = mx + nx * lift;
      const cy = Math.max(142, my + ny * lift);

      const u = 1 - t;
      const x = u * u * sx + 2 * u * t * cx + t * t * dst.x;
      const y = u * u * sy + 2 * u * t * cy + t * t * dst.y;
      const tx = 2 * u * (cx - sx) + 2 * t * (dst.x - cx);
      const ty = 2 * u * (cy - sy) + 2 * t * (dst.y - cy);
      return { x, y, heading: Math.atan2(ty, tx), sx, sy, cx, cy, ex: dst.x, ey: dst.y };
    }

    /* ---------- Deterministic Noise & Procedural Space Caches ---------- */
    function mulberry32(seed) {
      let a = seed >>> 0;
      return function () {
        a |= 0;
        a = (a + 0x6D2B79F5) | 0;
        let t = Math.imul(a ^ (a >>> 15), 1 | a);
        t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
        return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
      };
    }

    function hash2D(ix, iy) {
      let h = (ix * 374761393 + iy * 668265263) | 0;
      h = Math.imul(h ^ (h >>> 13), 1274126177);
      return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
    }

    function noise2D(x, y) {
      const ix = Math.floor(x);
      const iy = Math.floor(y);
      const fx = x - ix;
      const fy = y - iy;
      const ux = fx * fx * (3 - 2 * fx);
      const uy = fy * fy * (3 - 2 * fy);
      const a = hash2D(ix, iy);
      const b = hash2D(ix + 1, iy);
      const c = hash2D(ix, iy + 1);
      const d = hash2D(ix + 1, iy + 1);
      return a + (b - a) * ux + (c - a) * uy + (a - b - c + d) * ux * uy;
    }

    function fbm2D(x, y, octaves = 4) {
      let value = 0;
      let amp = 0.5;
      let freq = 1;
      for (let i = 0; i < octaves; i++) {
        value += amp * noise2D(x * freq, y * freq);
        freq *= 2.02;
        amp *= 0.5;
      }
      return value;
    }

    function buildBackdropCache() {
      if (width <= 0 || height <= 0) return;
      if (!backdropCanvas) backdropCanvas = document.createElement('canvas');
      backdropCanvas.width = Math.round(width * dpr);
      backdropCanvas.height = Math.round(height * dpr);
      const bctx = backdropCanvas.getContext('2d');
      bctx.setTransform(dpr, 0, 0, dpr, 0, 0);

      const light = isLight();
      const rng = mulberry32(42071);

      // Base deep-space or daylight astronomical sky gradient
      const grad = bctx.createRadialGradient(
        width * 0.03, height * 0.92, 30,
        width * 0.54, height * 0.40, Math.max(width, height) * 1.18
      );
      if (light) {
        grad.addColorStop(0, '#FFF5E0');
        grad.addColorStop(0.28, '#F2F6FC');
        grad.addColorStop(0.66, '#E5EDF8');
        grad.addColorStop(1, '#D7E2F4');
      } else {
        grad.addColorStop(0, '#280E04');
        grad.addColorStop(0.20, '#0C0504');
        grad.addColorStop(0.50, '#040406');
        grad.addColorStop(1, '#020203');
      }
      bctx.fillStyle = grad;
      bctx.fillRect(0, 0, width, height);

      // Low-res fBm pixel-buffer galaxy / nebula clutter scaled smoothly
      const nebW = 320;
      const nebH = Math.max(120, Math.round(nebW * (height / Math.max(1, width))));
      const nebCanvas = document.createElement('canvas');
      nebCanvas.width = nebW;
      nebCanvas.height = nebH;
      const nctx = nebCanvas.getContext('2d');
      const img = nctx.createImageData(nebW, nebH);
      const data = img.data;

      for (let py = 0; py < nebH; py++) {
        const ny = py / nebH;
        for (let px = 0; px < nebW; px++) {
          const nx = px / nebW;
          const idx = (py * nebW + px) * 4;

          // Domain-warped noise for wispy galactic filaments and dark dust lanes
          const wx = fbm2D(nx * 3.1 + 1.4, ny * 3.1 + 0.8, 3);
          const wy = fbm2D(nx * 3.1 + 5.2, ny * 3.1 + 3.7, 3);
          const cloud = fbm2D(nx * 4.4 + wx * 1.35, ny * 4.4 + wy * 1.35, 4);
          const fine = fbm2D(nx * 10.5 - wy * 0.9, ny * 10.5 + wx * 0.9, 3);
          const dust = Math.max(0.22, Math.min(1, 1.35 - fbm2D(nx * 6.8 + 9.1, ny * 6.8 + 2.3, 4) * 1.28));

          // Keep central card area calm so foreground trivia UI retains high contrast
          const cdx = (nx - 0.48) / 0.28;
          const cdy = (ny - 0.50) / 0.28;
          const centerAtten = Math.min(1, Math.max(0.20, Math.hypot(cdx, cdy) * 0.92));

          // Right-side indigo-violet Milky Way & galaxy star-cloud cluster
          const gx = (nx - 0.90) / 0.27;
          const gy = (ny - 0.30) / 0.35;
          const rightCluster = Math.exp(-(gx * gx + gy * gy) * 1.05);

          // Upper-right swirling core
          const ux = (nx - 0.95) / 0.21;
          const uy = (ny - 0.22) / 0.23;
          const upperCore = Math.exp(-(ux * ux + uy * uy) * 1.35);

          // Diagonal faint Milky Way band from upper-right toward upper-mid-left
          const bandDist = Math.abs((ny - 0.38) + (nx - 0.65) * 0.48);
          const bandMask = Math.exp(-bandDist * bandDist * 19.0) * (0.28 + 0.72 * nx);

          // Lower-right smoky crimson/ember cosmic dust wisps
          const rx = (nx - 0.80) / 0.24;
          const ry = (ny - 0.78) / 0.23;
          const warmCluster = Math.exp(-(rx * rx + ry * ry) * 1.35);

          const indigo = Math.max(0, (cloud * 1.05 + fine * 0.36 - 0.44)) * (rightCluster * 1.18 + bandMask * 0.22) * dust;
          const violet = Math.max(0, (cloud * 0.96 + fine * 0.42 - 0.48)) * (rightCluster * 0.96 + upperCore * 0.85) * dust;
          const starCloud = Math.max(0, (fine * 0.92 + cloud * 0.56 - 0.66)) * (rightCluster * 1.10 + upperCore * 1.10) * dust;
          const crimson = Math.max(0, (cloud * 1.08 + fine * 0.50 - 0.44)) * warmCluster * dust;
          const amber = Math.max(0, (fine * 0.98 + cloud * 0.44 - 0.54)) * warmCluster * dust;

          if (light) {
            const wash = (indigo * 0.14 + violet * 0.10 + bandMask * 0.05 * cloud) * centerAtten;
            data[idx] = 48;
            data[idx + 1] = 68;
            data[idx + 2] = 128;
            data[idx + 3] = Math.min(48, Math.round(wash * 255));
          } else {
            const coolR = indigo * 36 + violet * 68 + starCloud * 148;
            const coolG = indigo * 46 + violet * 56 + starCloud * 168;
            const coolB = indigo * 98 + violet * 118 + starCloud * 214;
            const coolA = Math.min(0.46, (indigo * 0.44 + violet * 0.38 + starCloud * 0.42) * centerAtten);

            const warmR = crimson * 172 + amber * 200;
            const warmG = crimson * 34 + amber * 62;
            const warmB = crimson * 42 + amber * 28;
            const warmA = Math.min(0.50, (crimson * 0.52 + amber * 0.36) * centerAtten);

            const totalA = Math.min(0.54, Math.max(coolA, warmA) + Math.min(coolA, warmA) * 0.35);
            data[idx] = Math.min(255, Math.round((coolR + warmR) * centerAtten * 1.15));
            data[idx + 1] = Math.min(255, Math.round((coolG + warmG) * centerAtten * 1.15));
            data[idx + 2] = Math.min(255, Math.round((coolB + warmB) * centerAtten * 1.15));
            data[idx + 3] = Math.min(138, Math.round(totalA * 255));
          }
        }
      }
      nctx.putImageData(img, 0, 0);

      bctx.save();
      bctx.imageSmoothingEnabled = true;
      bctx.imageSmoothingQuality = 'high';
      if (!light) bctx.globalCompositeOperation = 'screen';
      bctx.drawImage(nebCanvas, 0, 0, width, height);
      bctx.restore();

      // Dense static micro-starfield (~850 stars), ~45% concentrated along the galaxy clutter
      const starColors = ['#FFFFFF', '#DCEBFF', '#BFDBFE', '#FEF3C7', '#DDD6FE', '#FDBA74'];
      const microCount = Math.min(950, Math.max(720, Math.round((width * height) / 1450)));
      for (let i = 0; i < microCount; i++) {
        let sx;
        let sy;
        const inCluster = rng() < 0.45;
        if (inCluster) {
          if (rng() < 0.68) {
            // Right-side galaxy/Milky Way cloud
            sx = width * (0.64 + Math.pow(rng(), 0.72) * 0.36);
            sy = height * (0.04 + rng() * 0.88);
          } else {
            // Faint diagonal Milky Way sweep
            const t = rng();
            sx = width * (0.28 + t * 0.72);
            const bandCenter = 0.38 - (sx / width - 0.65) * 0.48;
            sy = height * (bandCenter + (rng() + rng() - 1) * 0.22);
          }
        } else {
          sx = rng() * width;
          sy = rng() * height;
        }
        const r = 0.35 + Math.pow(rng(), 2.2) * 0.8;
        const alpha = light
          ? (0.06 + rng() * 0.14)
          : ((inCluster ? 0.22 : 0.16) + rng() * (inCluster ? 0.62 : 0.48));
        bctx.fillStyle = light ? '#1E3A8A' : starColors[Math.floor(rng() * starColors.length)];
        bctx.globalAlpha = alpha;
        bctx.beginPath();
        bctx.arc(sx, sy, r, 0, Math.PI * 2);
        bctx.fill();
      }
      bctx.globalAlpha = 1;
    }

    function rebuildStaticCaches() {
      buildBackdropCache();
    }

    function seedStars() {
      stars = [];
      const tints = ['#FFFFFF', '#DCEBFF', '#BFDBFE', '#FEF3C7', '#DDD6FE', '#FDBA74'];
      const count = Math.min(240, Math.max(180, Math.round((width * height) / 6800)));
      const sparkleBudget = 20;
      for (let i = 0; i < count; i++) {
        const isSparkle = i < sparkleBudget;
        stars.push({
          x: Math.random() * width,
          y: Math.random() * height,
          r: isSparkle
            ? (1.25 + Math.random() * 0.65)
            : (Math.random() < 0.16 ? 1.4 : (0.55 + Math.random() * 0.75)),
          alpha: isSparkle ? (0.72 + Math.random() * 0.26) : (0.28 + Math.random() * 0.66),
          phase: Math.random() * Math.PI * 2,
          speed: 0.45 + Math.random() * 1.35,
          color: tints[Math.floor(Math.random() * tints.length)],
          sparkle: isSparkle,
        });
      }
    }

    function resize() {
      if (!canvas) return;
      dpr = Math.min(window.devicePixelRatio || 1, 2);
      width = window.innerWidth;
      height = window.innerHeight;
      canvas.width = Math.round(width * dpr);
      canvas.height = Math.round(height * dpr);
      canvas.style.width = `${width}px`;
      canvas.style.height = `${height}px`;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      cam.x = width * 0.5;
      cam.y = height * 0.5;
      cam.targetX = width * 0.5;
      cam.targetY = height * 0.5;
      seedStars();
      rebuildStaticCaches();
    }

    function easeOutCubic(t) {
      return 1 - Math.pow(1 - t, 3);
    }

    function easeInOutCubic(t) {
      return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
    }

    function clampCameraCenter(cx, cy, z) {
      if (z <= 1.001) return { x: width * 0.5, y: height * 0.5 };
      const halfW = (width * 0.5) / z;
      const halfH = (height * 0.5) / z;
      return {
        x: Math.max(halfW, Math.min(width - halfW, cx)),
        y: Math.max(halfH, Math.min(height - halfH, cy)),
      };
    }

    function getSparkleSprite(color) {
      if (sparkleSprites[color]) return sparkleSprites[color];
      const size = 40;
      const off = document.createElement('canvas');
      off.width = size;
      off.height = size;
      const sctx = off.getContext('2d');
      const mid = size * 0.5;
      const g = sctx.createRadialGradient(mid, mid, 0, mid, mid, mid * 0.92);
      g.addColorStop(0, color);
      g.addColorStop(0.35, 'rgba(220, 235, 255, 0.36)');
      g.addColorStop(1, 'rgba(220, 235, 255, 0)');
      sctx.fillStyle = g;
      sctx.beginPath();
      sctx.arc(mid, mid, mid * 0.92, 0, Math.PI * 2);
      sctx.fill();
      sctx.strokeStyle = color;
      sctx.lineWidth = 1.4;
      sctx.beginPath();
      sctx.moveTo(0, mid);
      sctx.lineTo(size, mid);
      sctx.moveTo(mid, 0);
      sctx.lineTo(mid, size);
      sctx.stroke();
      sparkleSprites[color] = off;
      return off;
    }

    function updateRulerDom() {
      if (!rulerDom) {
        const ruler = document.getElementById('solar-ruler');
        if (!ruler) return;
        rulerDom = {
          ruler,
          indicator: document.getElementById('ruler-indicator'),
          valEl: document.getElementById('ruler-au-val'),
          stops: Array.from(ruler.querySelectorAll('[data-ruler-planet]')).map((el) => ({
            el,
            key: el.getAttribute('data-ruler-planet'),
          })),
        };
      }

      const activeKey = flight.targetKey || flight.landedKey;

      let pct = 4;
      if (activeKey) {
        const idx = PLANETS.findIndex((p) => p.key === activeKey);
        if (idx >= 0) {
          const targetPct = ((idx + 1) / PLANETS.length) * 92 + 4;
          const flyFrac = flight.active ? getFlyProgress() : 1;
          pct = 4 + (targetPct - 4) * flyFrac;
        }
      } else {
        pct = Math.max(4, Math.min(96, (currentAu / 45) * 92 + 4));
      }

      if (rulerDom.indicator && Math.abs(pct - lastRulerPct) >= 0.05) {
        lastRulerPct = pct;
        rulerDom.indicator.style.bottom = `${pct}%`;
      }

      const auText = `${currentAu.toFixed(1)} AU`;
      if (rulerDom.valEl && auText !== lastRulerAuText) {
        lastRulerAuText = auText;
        rulerDom.valEl.textContent = auText;
      }

      if (activeKey !== lastRulerActiveKey) {
        lastRulerActiveKey = activeKey;
        for (let i = 0; i < rulerDom.stops.length; i++) {
          const stop = rulerDom.stops[i];
          stop.el.classList.toggle('is-active', stop.key === activeKey);
        }
      }
    }

    function getFlyProgress() {
      if (!flight.active) return flight.landedKey ? 1 : 0;
      const norm = Math.min(1, flight.elapsed / flight.duration);
      const ignitionEnd = flight.cinematic ? 0.19 : 0.08;
      const flyEnd = flight.cinematic ? 0.87 : 0.98;
      if (norm <= ignitionEnd) return 0;
      if (norm >= flyEnd) return 1;
      return easeInOutCubic((norm - ignitionEnd) / (flyEnd - ignitionEnd));
    }

    function getGradedSprite(key, img) {
      if (!img || !img.complete || img.naturalWidth <= 0) return img;
      const light = isLight();
      const cacheKey = `${key}_${light ? 'L' : 'D'}`;
      if (gradedSprites[cacheKey]) return gradedSprites[cacheKey];

      const w = img.naturalWidth;
      const h = img.naturalHeight;
      const off = document.createElement('canvas');
      off.width = w;
      off.height = h;
      const gctx = off.getContext('2d');
      const cx = w * 0.5;
      const cy = h * 0.5;
      const rad = Math.min(w, h) * 0.47;

      const filters = {
        sun:     'saturate(1.85) hue-rotate(-14deg) brightness(1.16) contrast(1.14)',
        mercury: 'saturate(0.85) sepia(0.24) contrast(1.16) brightness(0.96)',
        venus:   'saturate(2.25) hue-rotate(-24deg) contrast(1.24) brightness(0.86)',
        earth:   'saturate(1.32) contrast(1.14) brightness(1.06)',
        jupiter: 'saturate(1.34) contrast(1.16) brightness(1.02)',
        saturn:  'saturate(1.24) contrast(1.14) brightness(1.04) sepia(0.10)',
        pluto:   'saturate(0.92) contrast(1.12) brightness(1.02)',
      };

      gctx.filter = filters[key] || 'none';
      gctx.drawImage(img, 0, 0, w, h);
      gctx.filter = 'none';

      gctx.save();
      gctx.globalCompositeOperation = 'source-atop';

      if (key === 'sun') {
        const sg = gctx.createRadialGradient(cx, cy, rad * 0.12, cx, cy, Math.max(w, h) * 0.52);
        sg.addColorStop(0.0, 'rgba(255, 240, 145, 0.34)');
        sg.addColorStop(0.55, 'rgba(255, 112, 10, 0.50)');
        sg.addColorStop(1.0, 'rgba(225, 42, 0, 0.62)');
        gctx.fillStyle = sg;
        gctx.fillRect(0, 0, w, h);
      } else if (key === 'mercury') {
        if (!light) {
          const sh = gctx.createRadialGradient(cx - rad * 0.36, cy + rad * 0.34, rad * 0.16, cx + rad * 0.18, cy - rad * 0.18, rad * 1.18);
          sh.addColorStop(0.0, 'rgba(255, 224, 192, 0.10)');
          sh.addColorStop(0.45, 'rgba(0, 0, 0, 0)');
          sh.addColorStop(1.0, 'rgba(2, 2, 4, 0.72)');
          gctx.fillStyle = sh;
          gctx.fillRect(0, 0, w, h);
        }
      } else if (key === 'venus') {
        gctx.globalCompositeOperation = 'source-atop';
        const tint = gctx.createRadialGradient(cx - rad * 0.30, cy + rad * 0.28, rad * 0.12, cx, cy, rad * 1.05);
        tint.addColorStop(0.0, 'rgba(255, 138, 42, 0.28)');
        tint.addColorStop(0.58, 'rgba(218, 68, 16, 0.36)');
        tint.addColorStop(1.0, 'rgba(124, 24, 6, 0.44)');
        gctx.fillStyle = tint;
        gctx.fillRect(0, 0, w, h);

        if (!light) {
          const sh = gctx.createRadialGradient(cx - rad * 0.38, cy + rad * 0.38, rad * 0.18, cx + rad * 0.14, cy - rad * 0.14, rad * 1.12);
          sh.addColorStop(0.0, 'rgba(255, 184, 108, 0.18)');
          sh.addColorStop(0.42, 'rgba(0, 0, 0, 0)');
          sh.addColorStop(1.0, 'rgba(4, 2, 2, 0.76)');
          gctx.fillStyle = sh;
          gctx.fillRect(0, 0, w, h);
        }
      } else if (key === 'earth') {
        if (!light) {
          const sh = gctx.createRadialGradient(cx - rad * 0.32, cy + rad * 0.22, rad * 0.25, cx + rad * 0.20, cy - rad * 0.12, rad * 1.18);
          sh.addColorStop(0.0, 'rgba(186, 230, 255, 0.16)');
          sh.addColorStop(0.52, 'rgba(0, 0, 0, 0)');
          sh.addColorStop(1.0, 'rgba(2, 4, 10, 0.52)');
          gctx.fillStyle = sh;
          gctx.fillRect(0, 0, w, h);
        }
      } else if (key === 'jupiter') {
        if (!light) {
          const sh = gctx.createRadialGradient(cx - rad * 0.42, cy - rad * 0.12, rad * 0.22, cx + rad * 0.18, cy + rad * 0.12, rad * 1.16);
          sh.addColorStop(0.0, 'rgba(255, 232, 198, 0.12)');
          sh.addColorStop(0.46, 'rgba(0, 0, 0, 0)');
          sh.addColorStop(1.0, 'rgba(3, 2, 4, 0.80)');
          gctx.fillStyle = sh;
          gctx.fillRect(0, 0, w, h);
        }
      } else if (key === 'pluto') {
        // Keep authentic icy pale silver-white New Horizons Pluto (not blue Neptune)
        if (!light) {
          const sh = gctx.createRadialGradient(cx - rad * 0.34, cy + rad * 0.30, rad * 0.18, cx + rad * 0.18, cy - rad * 0.16, rad * 1.16);
          sh.addColorStop(0.0, 'rgba(241, 245, 249, 0.12)');
          sh.addColorStop(0.50, 'rgba(0, 0, 0, 0)');
          sh.addColorStop(1.0, 'rgba(4, 6, 14, 0.64)');
          gctx.fillStyle = sh;
          gctx.fillRect(0, 0, w, h);
        }
      }

      gctx.restore();
      gctx.globalCompositeOperation = 'source-over';
      gradedSprites[cacheKey] = off;
      return off;
    }

    function drawBackdrop() {
      const light = isLight();
      if (backdropCanvas) {
        ctx.drawImage(backdropCanvas, 0, 0, width, height);
      } else {
        ctx.fillStyle = light ? '#E5EDF8' : '#020203';
        ctx.fillRect(0, 0, width, height);
      }

      for (let i = 0; i < stars.length; i++) {
        const s = stars[i];
        const twinkle = reducedMotion ? 1.0 : (0.62 + 0.38 * Math.sin(elapsed * s.speed + s.phase));
        ctx.globalAlpha = s.alpha * twinkle * (light ? 0.20 : 0.92);

        if (s.sparkle && !light) {
          const haloR = s.r * 4.2;
          ctx.drawImage(getSparkleSprite(s.color), s.x - haloR, s.y - haloR, haloR * 2, haloR * 2);
        }

        ctx.fillStyle = light ? '#1E3A8A' : s.color;
        ctx.beginPath();
        ctx.arc(s.x, s.y, s.r, 0, Math.PI * 2);
        ctx.fill();
      }
      ctx.globalAlpha = 1;
    }

    function drawOrbits() {
      const sun = getSunPos();
      const light = isLight();
      const activeKey = flight.targetKey || flight.landedKey;

      for (const p of PLANETS) {
        const pos = getPlanetPos(p);
        const isTarget = p.key === activeKey;
        ctx.save();
        ctx.beginPath();
        ctx.arc(sun.x, sun.y, pos.dist, -Math.PI * 0.6, 0.3);
        if (isTarget) {
          ctx.strokeStyle = light ? 'rgba(220, 38, 38, 0.46)' : 'rgba(239, 68, 68, 0.52)';
          ctx.lineWidth = 1.3;
        } else {
          ctx.strokeStyle = light ? 'rgba(15, 23, 42, 0.09)' : 'rgba(255, 255, 255, 0.13)';
          ctx.lineWidth = 1;
        }
        ctx.stroke();
        ctx.restore();
      }
    }

    function drawSunAndWaves() {
      const sun = getSunPos();
      const light = isLight();
      const pulse = 1 + Math.sin(elapsed * 1.4) * 0.025;

      // Blazing molten orange-red solar corona glow lighting the lower-left sky & Earth limb
      const glowR = sun.r * 2.85 * pulse;
      const glow = ctx.createRadialGradient(sun.x, sun.y, sun.r * 0.58, sun.x, sun.y, glowR);
      glow.addColorStop(0, light ? 'rgba(255, 132, 32, 0.48)' : 'rgba(255, 118, 18, 0.70)');
      glow.addColorStop(0.34, light ? 'rgba(251, 146, 60, 0.18)' : 'rgba(235, 58, 12, 0.30)');
      glow.addColorStop(0.68, light ? 'rgba(234, 88, 12, 0.05)' : 'rgba(155, 24, 6, 0.08)');
      glow.addColorStop(1, 'rgba(120, 15, 0, 0)');
      ctx.fillStyle = glow;
      ctx.beginPath();
      ctx.arc(sun.x, sun.y, glowR, 0, Math.PI * 2);
      ctx.fill();

      // Photorealistic molten-orange Sun sprite slowly rotating
      const sunImg = sprites && sprites.sun;
      if (sunImg && sunImg.complete && sunImg.naturalWidth > 0) {
        const gradedSun = getGradedSprite('sun', sunImg);
        // Disk occupies ~68% of sun.png width, so scale up cleanly so disk matches sun.r
        const drawR = sun.r / 0.68;
        ctx.save();
        ctx.translate(sun.x, sun.y);
        ctx.rotate(elapsed * 0.015);
        ctx.drawImage(gradedSun, -drawR, -drawR, drawR * 2, drawR * 2);
        ctx.restore();
      }

      // Ignition shockwave ring off the Sun when rocket fires
      if (flight.ignitionPulse > 0) {
        const a = (1 - flight.ignitionPulse) * 0.72;
        ctx.save();
        ctx.strokeStyle = `rgba(254, 215, 170, ${a})`;
        ctx.lineWidth = 3 * (1 - flight.ignitionPulse * 0.6);
        ctx.beginPath();
        ctx.arc(sun.x, sun.y, sun.r * (0.98 + flight.ignitionPulse * 0.85), -Math.PI * 0.6, 0.25);
        ctx.stroke();
        ctx.restore();
      }

      if (flight.missPulse > 0) {
        ctx.save();
        ctx.strokeStyle = `rgba(251, 113, 133, ${(1 - flight.missPulse) * 0.7})`;
        ctx.lineWidth = 2.2;
        ctx.beginPath();
        ctx.arc(sun.x, sun.y, sun.r + 14 + flight.missPulse * 52, 0, Math.PI * 2);
        ctx.stroke();
        ctx.restore();
      }
    }

    function drawPlanet(p) {
      const pos = getPlanetPos(p);
      const isTarget = p.key === (flight.targetKey || flight.landedKey);
      const r = p.radius * getScale();
      const img = sprites ? sprites[p.key] : null;
      const phase = p.xFrac * 9.7 + p.yFrac * 5.3;
      const breathe = 1 + Math.sin(elapsed * 1.45 + phase) * 0.09;
      const spritePulse = 1 + Math.sin(elapsed * 1.45 + phase) * 0.024;
      const tilt = Math.sin(elapsed * (p.isWide ? 0.85 : 1.05) + phase) * (p.isWide ? 0.075 : 0.11);

      ctx.save();

      // Breathing atmospheric / target halo
      const hasStrongHalo = isTarget || p.key === 'pluto' || p.key === 'earth' || p.key === 'venus';
      const haloR = r * (isTarget ? 2.45 : hasStrongHalo ? 1.78 : 1.48) * breathe;
      const halo = ctx.createRadialGradient(pos.x, pos.y, r * 0.68, pos.x, pos.y, haloR);
      const col = isTarget
        ? '239, 68, 68'
        : p.key === 'pluto'
          ? '226, 232, 240'
          : p.key === 'venus'
            ? '234, 88, 12'
            : p.key === 'jupiter'
              ? '251, 191, 36'
              : p.key === 'saturn'
                ? '253, 224, 71'
                : p.key === 'mercury'
                  ? '148, 163, 184'
                  : '125, 211, 252';
      const baseAlpha = isTarget ? 0.34 : hasStrongHalo ? 0.17 : 0.09;
      const alphaPulse = 0.85 + 0.15 * Math.sin(elapsed * 1.4 + phase);
      halo.addColorStop(0, `rgba(${col}, ${(baseAlpha * alphaPulse).toFixed(3)})`);
      halo.addColorStop(1, `rgba(${col}, 0)`);
      ctx.fillStyle = halo;
      ctx.beginPath();
      ctx.arc(pos.x, pos.y, haloR, 0, Math.PI * 2);
      ctx.fill();

      const moons = p.key === 'earth'
        ? [{ dist: 1.50, speed: 0.95, size: 3.2, color: '226, 232, 240', tiltY: 0.42, rot: -0.25, offset: 0.4 }]
        : p.key === 'jupiter'
          ? [
              { dist: 1.38, speed: 1.15, size: 3.0, color: '253, 224, 71', tiltY: 0.35, rot: 0.18, offset: 1.2 },
              { dist: 1.66, speed: -0.78, size: 2.5, color: '186, 230, 253', tiltY: 0.35, rot: 0.18, offset: 3.9 },
            ]
          : p.key === 'saturn'
            ? [{ dist: 2.25, speed: 0.72, size: 3.1, color: '253, 230, 138', tiltY: 0.32, rot: -0.34, offset: 2.1 }]
            : null;

      function drawMoons(frontPass) {
        if (!moons) return;
        const sc = getScale();
        for (const m of moons) {
          const a = elapsed * m.speed + m.offset;
          const inFront = Math.sin(a) >= 0;
          if (inFront !== frontPass) continue;
          const lx = Math.cos(a) * r * m.dist;
          const ly = Math.sin(a) * r * m.dist * m.tiltY;
          const cosR = Math.cos(m.rot);
          const sinR = Math.sin(m.rot);
          const mx = pos.x + lx * cosR - ly * sinR;
          const my = pos.y + lx * sinR + ly * cosR;
          const mr = m.size * sc;
          ctx.fillStyle = `rgba(${m.color}, ${inFront ? 0.25 : 0.12})`;
          ctx.beginPath();
          ctx.arc(mx, my, mr * 2.1, 0, Math.PI * 2);
          ctx.fill();
          ctx.fillStyle = `rgba(${m.color}, ${inFront ? 0.95 : 0.60})`;
          ctx.beginPath();
          ctx.arc(mx, my, mr, 0, Math.PI * 2);
          ctx.fill();
        }
      }

      drawMoons(false);

      if (img && img.complete && img.naturalWidth > 0) {
        const graded = getGradedSprite(p.key, img);
        ctx.save();
        ctx.translate(pos.x, pos.y);
        ctx.rotate(tilt);
        ctx.scale(spritePulse, spritePulse);
        if (p.isWide) {
          // Saturn PNG includes wide tilted rings (~460x260)
          const halfW = r * 2.55;
          const halfH = halfW * (img.naturalHeight / img.naturalWidth);
          ctx.drawImage(graded, -halfW, -halfH, halfW * 2, halfH * 2);
        } else {
          // Spherical planet PNGs have ~6% transparent padding around the globe
          const drawR = r * 1.12;
          ctx.drawImage(graded, -drawR, -drawR, drawR * 2, drawR * 2);
        }
        ctx.restore();
      }

      drawMoons(true);

      // Arrival shockwave ring
      if (isTarget && flight.arrivalPulse > 0) {
        const pAlpha = (1 - flight.arrivalPulse) * 0.85;
        ctx.strokeStyle = p.key === 'pluto'
          ? `rgba(251, 191, 36, ${pAlpha})`
          : `rgba(239, 68, 68, ${pAlpha})`;
        ctx.lineWidth = 2.2;
        ctx.beginPath();
        ctx.arc(pos.x, pos.y, r + 6 + flight.arrivalPulse * 46, 0, Math.PI * 2);
        ctx.stroke();
      }

      ctx.restore();
    }

    function drawFireBlast(intensity) {
      // Drawn in rocket-local coordinates behind the nozzles (x < -14)
      if (intensity <= 0.02) return;
      const flicker = 0.88 + Math.random() * 0.28;
      const len = (30 + 36 * intensity) * flicker;
      const spread = (6 + 5 * intensity) * (0.9 + Math.random() * 0.2);

      // Fiery ambient glow behind nozzles
      const glow = ctx.createRadialGradient(-16, 0, 2, -16 - len * 0.3, 0, len * 0.95);
      glow.addColorStop(0, `rgba(255, 245, 200, ${0.75 * intensity})`);
      glow.addColorStop(0.35, `rgba(251, 146, 60, ${0.55 * intensity})`);
      glow.addColorStop(0.75, `rgba(239, 68, 68, ${0.22 * intensity})`);
      glow.addColorStop(1, 'rgba(239, 68, 68, 0)');
      ctx.fillStyle = glow;
      ctx.beginPath();
      ctx.arc(-16 - len * 0.2, 0, len * 0.95, 0, Math.PI * 2);
      ctx.fill();

      // Outer roaring orange-red flame cone
      const outer = ctx.createLinearGradient(-13, 0, -13 - len, 0);
      outer.addColorStop(0, `rgba(255, 196, 60, ${0.95 * intensity})`);
      outer.addColorStop(0.45, `rgba(249, 115, 22, ${0.88 * intensity})`);
      outer.addColorStop(0.82, `rgba(220, 38, 38, ${0.55 * intensity})`);
      outer.addColorStop(1, 'rgba(220, 38, 38, 0)');
      ctx.fillStyle = outer;
      ctx.beginPath();
      ctx.moveTo(-13, -spread);
      ctx.quadraticCurveTo(-13 - len * 0.55, -spread * 0.85, -13 - len, 0);
      ctx.quadraticCurveTo(-13 - len * 0.55, spread * 0.85, -13, spread);
      ctx.closePath();
      ctx.fill();

      // Mid bright golden-yellow jet
      const midLen = len * 0.68;
      const mid = ctx.createLinearGradient(-13, 0, -13 - midLen, 0);
      mid.addColorStop(0, `rgba(255, 255, 245, ${0.98 * intensity})`);
      mid.addColorStop(0.5, `rgba(253, 224, 71, ${0.92 * intensity})`);
      mid.addColorStop(1, 'rgba(251, 146, 60, 0)');
      ctx.fillStyle = mid;
      ctx.beginPath();
      ctx.moveTo(-13, -spread * 0.58);
      ctx.quadraticCurveTo(-13 - midLen * 0.5, -spread * 0.45, -13 - midLen, 0);
      ctx.quadraticCurveTo(-13 - midLen * 0.5, spread * 0.45, -13, spread * 0.58);
      ctx.closePath();
      ctx.fill();

      // Blinding white-hot nozzle core
      const coreLen = len * 0.34;
      ctx.fillStyle = `rgba(255, 255, 255, ${0.96 * intensity})`;
      ctx.beginPath();
      ctx.ellipse(-14 - coreLen * 0.35, 0, coreLen * 0.48, spread * 0.28, 0, 0, Math.PI * 2);
      ctx.fill();
    }

    function drawSpaceship(x, y, heading, fireIntensity) {
      const shipImg = sprites && sprites.spaceship;
      const size = 40 * getScale();

      ctx.save();
      ctx.translate(x, y);
      ctx.rotate(heading);

      // Dynamic fiery rocket blast behind the engines!
      drawFireBlast(fireIntensity);

      if (shipImg && shipImg.complete && shipImg.naturalWidth > 0) {
        ctx.drawImage(shipImg, -size * 0.52, -size * 0.52, size * 1.04, size * 1.04);
      } else {
        ctx.fillStyle = '#F8FAFC';
        ctx.beginPath();
        ctx.moveTo(15, 0);
        ctx.lineTo(-10, -8);
        ctx.lineTo(-6, 0);
        ctx.lineTo(-10, 8);
        ctx.closePath();
        ctx.fill();
      }

      ctx.restore();
    }

    function spawnExhaustEmbers(x, y, heading, count, intense) {
      if (particles.length >= 140) return;
      const room = 140 - particles.length;
      const spawnCount = Math.min(count, room);
      const bx = x - Math.cos(heading) * 16;
      const by = y - Math.sin(heading) * 16;
      for (let i = 0; i < spawnCount; i++) {
        const spread = (Math.random() - 0.5) * (intense ? 0.85 : 0.45);
        const speed = (intense ? 90 : 55) + Math.random() * (intense ? 110 : 65);
        const ang = heading + Math.PI + spread;
        const pick = Math.random();
        const color = pick < 0.35
          ? '254, 240, 138'
          : pick < 0.78
            ? '251, 146, 60'
            : '239, 68, 68';
        particles.push({
          x: bx + (Math.random() - 0.5) * 4,
          y: by + (Math.random() - 0.5) * 4,
          vx: Math.cos(ang) * speed,
          vy: Math.sin(ang) * speed,
          life: 0.35 + Math.random() * 0.45,
          maxLife: 0.8,
          r: (intense ? 1.8 : 1.3) + Math.random() * 2.2,
          color,
        });
      }
    }

    function drawTrajectoryAndShip(dt) {
      const targetPlanet = PLANETS.find((p) => p.key === (flight.targetKey || flight.landedKey));
      const light = isLight();

      if (flight.active && targetPlanet) {
        const norm = Math.min(1, flight.elapsed / flight.duration);
        const flyT = getFlyProgress();
        const pt = getFlightPoint(flyT, targetPlanet);

        // Compute fire blast intensity: roars up during ignition, full blaze in flight, throttles down on arrival
        let fireIntensity = 0;
        if (flight.cinematic) {
          if (norm < 0.19) {
            fireIntensity = 0.45 + (norm / 0.19) * 0.85;
          } else if (norm < 0.84) {
            fireIntensity = 1.15;
          } else {
            fireIntensity = Math.max(0, 1.15 * (1 - (norm - 0.84) / 0.14));
          }
        } else {
          fireIntensity = norm < 0.88 ? 0.95 : Math.max(0, (1 - norm) / 0.12);
        }

        // Draw projected dashed orbit arc + luminous traveled trajectory
        ctx.save();
        ctx.strokeStyle = light ? 'rgba(37, 99, 235, 0.16)' : 'rgba(148, 163, 184, 0.20)';
        ctx.lineWidth = 1.2;
        ctx.setLineDash([4, 5]);
        ctx.beginPath();
        ctx.moveTo(pt.sx, pt.sy);
        ctx.quadraticCurveTo(pt.cx, pt.cy, pt.ex, pt.ey);
        ctx.stroke();
        ctx.setLineDash([]);

        if (flyT > 0.005) {
          const arcGrad = ctx.createLinearGradient(pt.sx, pt.sy, pt.ex, pt.ey);
          arcGrad.addColorStop(0, 'rgba(251, 146, 60, 0.28)');
          arcGrad.addColorStop(0.45, light ? 'rgba(37, 99, 235, 0.90)' : 'rgba(56, 189, 248, 0.95)');
          arcGrad.addColorStop(1, '#FBBF24');

          const qx = pt.sx + (pt.cx - pt.sx) * flyT;
          const qy = pt.sy + (pt.cy - pt.sy) * flyT;
          ctx.strokeStyle = arcGrad;
          ctx.lineWidth = 2.6;
          ctx.beginPath();
          ctx.moveTo(pt.sx, pt.sy);
          ctx.quadraticCurveTo(qx, qy, pt.x, pt.y);
          ctx.stroke();
        }
        ctx.restore();

        // Spawn fiery blast embers continuously during ignition & flight
        if (fireIntensity > 0.12) {
          const burstCount = norm < 0.28 ? 5 : 3;
          spawnExhaustEmbers(pt.x, pt.y, pt.heading, burstCount, norm < 0.30);
        }

        // Slight vibration during ignition roar at the Sun
        const vib = (flight.cinematic && norm < 0.20) ? 1.8 : 0;
        const rx = pt.x + (Math.random() - 0.5) * vib;
        const ry = pt.y + (Math.random() - 0.5) * vib;
        drawSpaceship(rx, ry, pt.heading, fireIntensity);

        // Update cinematic camera targets:
        // Zoom tight into the Sun ignition -> track the rocket mid-flight -> zoom smoothly back out on arrival
        if (flight.cinematic) {
          if (norm < 0.19) {
            cam.targetZoom = 2.45;
            const sun = getSunPos();
            cam.targetX = (sun.x + pt.x) * 0.5 + 36;
            cam.targetY = (sun.y + pt.y) * 0.5 - 24;
            cam.shake = 2.6 * (norm / 0.19);
          } else if (norm < 0.85) {
            const midFrac = (norm - 0.19) / 0.66;
            cam.targetZoom = 2.45 - midFrac * 0.75; // 2.45x -> 1.70x while tracking flight
            cam.targetX = pt.x;
            cam.targetY = pt.y;
            cam.shake = 1.2 * (1 - midFrac);
          } else {
            const outFrac = (norm - 0.85) / 0.15;
            cam.targetZoom = 1.70 - outFrac * 0.70; // smoothly eases back to 1.0x
            cam.targetX = pt.x + (width * 0.5 - pt.x) * easeOutCubic(outFrac);
            cam.targetY = pt.y + (height * 0.5 - pt.y) * easeOutCubic(outFrac);
            cam.shake = 0;
          }
        }
      } else if (flight.landedKey && targetPlanet) {
        cam.targetZoom = 1;
        cam.targetX = width * 0.5;
        cam.targetY = height * 0.5;
        cam.shake = 0;

        const ptEnd = getFlightPoint(1, targetPlanet);
        ctx.save();
        const arcGrad = ctx.createLinearGradient(ptEnd.sx, ptEnd.sy, ptEnd.ex, ptEnd.ey);
        arcGrad.addColorStop(0, 'rgba(251, 146, 60, 0.14)');
        arcGrad.addColorStop(0.55, light ? 'rgba(37, 99, 235, 0.42)' : 'rgba(56, 189, 248, 0.50)');
        arcGrad.addColorStop(1, 'rgba(251, 191, 36, 0.72)');
        ctx.strokeStyle = arcGrad;
        ctx.lineWidth = 1.8;
        ctx.beginPath();
        ctx.moveTo(ptEnd.sx, ptEnd.sy);
        ctx.quadraticCurveTo(ptEnd.cx, ptEnd.cy, ptEnd.ex, ptEnd.ey);
        ctx.stroke();
        ctx.restore();

        const pos = getPlanetPos(targetPlanet);
        const orbitR = targetPlanet.radius * getScale() + (targetPlanet.isWide ? 30 : 22);
        const orbAng = elapsed * 0.75;
        const sx = pos.x + Math.cos(orbAng) * orbitR;
        const sy = pos.y + Math.sin(orbAng) * orbitR;
        drawSpaceship(sx, sy, orbAng + Math.PI * 0.5, 0);
      } else {
        cam.targetZoom = 1;
        cam.targetX = width * 0.5;
        cam.targetY = height * 0.5;
        cam.shake = 0;

        // Idle spacecraft hovering at the Sun launchpad ready to ignite
        const pad = getLaunchPadPos();
        const hover = Math.sin(elapsed * 2.1) * 4;
        drawSpaceship(pad.x, pad.y + hover, -0.58, 0.18);
      }

      // Draw particles (embers + arrival burst)
      for (let i = particles.length - 1; i >= 0; i--) {
        const pt = particles[i];
        pt.life -= dt;
        if (pt.life <= 0) {
          particles[i] = particles[particles.length - 1];
          particles.pop();
          continue;
        }
        pt.x += pt.vx * dt;
        pt.y += pt.vy * dt;
        pt.vx *= 0.96;
        pt.vy *= 0.96;
        const a = Math.max(0, pt.life / pt.maxLife) * 0.92;
        ctx.fillStyle = `rgba(${pt.color}, ${a})`;
        ctx.beginPath();
        ctx.arc(pt.x, pt.y, pt.r * (0.4 + 0.6 * (pt.life / pt.maxLife)), 0, Math.PI * 2);
        ctx.fill();
      }
    }

    function frame(ts) {
      if (!lastTime) lastTime = ts;
      const dt = Math.min(0.05, (ts - lastTime) / 1000);
      lastTime = ts;
      elapsed += dt;

      currentAu += (targetAu - currentAu) * Math.min(1, dt * 4.5);
      if (Math.abs(targetAu - currentAu) < 0.02) currentAu = targetAu;

      if (flight.active) {
        const prevFlyT = getFlyProgress();
        flight.elapsed += dt;
        const nextFlyT = getFlyProgress();

        // Trigger arrival burst right as the rocket reaches the planet!
        if (prevFlyT < 0.995 && nextFlyT >= 0.995 && flight.arrivalPulse === 0) {
          flight.arrivalPulse = 0.01;
          const p = PLANETS.find((x) => x.key === flight.targetKey);
          if (p) {
            const pos = getPlanetPos(p);
            for (let i = 0; i < 26; i++) {
              const a = (i / 26) * Math.PI * 2;
              const spd = 34 + Math.random() * 68;
              particles.push({
                x: pos.x,
                y: pos.y,
                vx: Math.cos(a) * spd,
                vy: Math.sin(a) * spd,
                life: 0.75,
                maxLife: 0.75,
                r: 1.8,
                color: p.key === 'pluto' ? '251, 191, 36' : '56, 189, 248',
              });
            }
          }
        }

        if (flight.elapsed >= flight.duration) {
          flight.active = false;
          flight.cinematic = false;
          flight.landedKey = flight.targetKey;
        }
      }

      if (flight.ignitionPulse > 0) {
        flight.ignitionPulse += dt * 0.55;
        if (flight.ignitionPulse >= 1) flight.ignitionPulse = 0;
      }

      if (flight.arrivalPulse > 0) {
        flight.arrivalPulse += dt * 0.6;
        if (flight.arrivalPulse >= 1) flight.arrivalPulse = 0;
      }

      if (flight.missPulse > 0) {
        flight.missPulse += dt * 1.6;
        if (flight.missPulse >= 1) flight.missPulse = 0;
      }

      // Smoothly interpolate cinematic camera zoom & pan
      const clamped = clampCameraCenter(cam.targetX, cam.targetY, cam.targetZoom);
      const lerp = Math.min(1, dt * 5.2);
      cam.zoom += (cam.targetZoom - cam.zoom) * lerp;
      cam.x += (clamped.x - cam.x) * lerp;
      cam.y += (clamped.y - cam.y) * lerp;
      if (Math.abs(cam.zoom - 1) < 0.002 && cam.targetZoom === 1) {
        cam.zoom = 1;
        cam.x = width * 0.5;
        cam.y = height * 0.5;
      }

      drawBackdrop();

      // Apply cinematic camera transform to the Solar System world
      ctx.save();
      const sx = cam.shake > 0 ? (Math.random() - 0.5) * cam.shake : 0;
      const sy = cam.shake > 0 ? (Math.random() - 0.5) * cam.shake : 0;
      ctx.translate(width * 0.5 + sx, height * 0.5 + sy);
      ctx.scale(cam.zoom, cam.zoom);
      ctx.translate(-cam.x, -cam.y);

      drawOrbits();
      drawSunAndWaves();
      for (const p of PLANETS) {
        drawPlanet(p);
      }
      drawTrajectoryAndShip(dt);

      ctx.restore();

      updateRulerDom();
      for (const fn of rulerListeners) {
        fn(currentAu);
      }

      rafId = requestAnimationFrame(frame);
    }

    return {
      PLANETS,
      TIER_TO_PLANET,
      init() {
        canvas = document.getElementById('space-canvas');
        if (!canvas) return;
        ctx = canvas.getContext('2d', { alpha: false }) || canvas.getContext('2d');
        sprites = loadSprites((name, img) => {
          if (name !== 'spaceship') getGradedSprite(name, img);
        });
        resize();
        window.addEventListener('resize', resize);
        if (!rafId) rafId = requestAnimationFrame(frame);
      },
      setTheme(nextTheme) {
        const resolved = nextTheme === 'light' ? 'light' : 'dark';
        if (theme !== resolved) {
          theme = resolved;
          rebuildStaticCaches();
        }
      },
      setLandingMode(isLanding) {
        landingMode = Boolean(isLanding);
      },
      setAu(au) {
        targetAu = Math.max(0, Number(au) || 0);
      },
      getAu() {
        return currentAu;
      },
      launchToTier(tierKey, durationSec = 5.6, cinematic = true) {
        const planet = TIER_TO_PLANET[tierKey];
        if (!planet) {
          flight.active = false;
          flight.cinematic = false;
          flight.targetKey = null;
          flight.landedKey = null;
          flight.missPulse = 0.01;
          return;
        }
        flight.active = true;
        flight.cinematic = Boolean(cinematic);
        flight.elapsed = 0;
        flight.duration = Math.max(0.65, durationSec);
        flight.targetKey = planet.key;
        flight.landedKey = null;
        flight.ignitionPulse = 0.01;
        flight.arrivalPulse = 0;
      },
      finishLaunchNow() {
        if (flight.active) {
          flight.active = false;
          flight.cinematic = false;
          flight.landedKey = flight.targetKey;
          cam.targetZoom = 1;
          cam.targetX = width * 0.5;
          cam.targetY = height * 0.5;
          cam.shake = 0;
        }
      },
      resetToSun() {
        flight.active = false;
        flight.cinematic = false;
        flight.elapsed = 0;
        flight.targetKey = null;
        flight.landedKey = null;
        flight.ignitionPulse = 0;
        flight.arrivalPulse = 0;
        cam.targetZoom = 1;
        cam.targetX = width * 0.5;
        cam.targetY = height * 0.5;
        cam.shake = 0;
      },
      onAuChange(fn) {
        if (typeof fn === 'function') rulerListeners.push(fn);
      },
    };
  })();

  window.OutlierAudio = AudioEngine;
  window.OutlierSpace = SpaceStage;
})();
