/* Sleek astronomical Solar System stage (Sun -> Pluto) using NASA-style PNG sprites,
   pulsing solar corona waves, fiery rocket ignition blast, and cinematic camera zoom tracking. */
(function () {
  'use strict';

  const PLANETS = [
    { key: 'mercury', tier: 'plankton',   label: 'MERCURY', au: 0.4,  xFrac: 0.20,  yFrac: 0.91,  radius: 24 },
    { key: 'venus',   tier: 'too_clever', label: 'VENUS',   au: 0.7,  xFrac: 0.22,  yFrac: 0.62,  radius: 38 },
    { key: 'earth',   tier: 'schooler',   label: 'EARTH',   au: 1.0,  xFrac: 0.23,  yFrac: 0.27,  radius: 44 },
    { key: 'jupiter', tier: 'rare',       label: 'JUPITER', au: 5.2,  xFrac: 0.52,  yFrac: 0.78,  radius: 74 },
    { key: 'saturn',  tier: 'deep_cut',   label: 'SATURN',  au: 9.5,  xFrac: 0.74,  yFrac: 0.68,  radius: 60, isWide: true },
    { key: 'pluto',   tier: 'outlier',    label: 'PLUTO',   au: 39.5, xFrac: 0.86,  yFrac: 0.22,  radius: 40 },
  ];

  const TIER_TO_PLANET = {};
  PLANETS.forEach((p) => { TIER_TO_PLANET[p.tier] = p; });

  /* ---------- Web Audio Space + Rocket Thrust Synthesizer ---------- */
  const AudioEngine = (function () {
    let ctx = null;
    let muted = false;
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

    function rocketRumble(durationSec = 2.0) {
      const c = ensureCtx();
      if (!c) return;
      const sampleRate = c.sampleRate;
      const length = Math.floor(sampleRate * durationSec);
      const buffer = c.createBuffer(1, length, sampleRate);
      const data = buffer.getChannelData(0);
      let last = 0;
      for (let i = 0; i < length; i++) {
        // Warm brown-ish rocket roar noise
        const white = Math.random() * 2 - 1;
        last = (last + 0.05 * white) / 1.05;
        data[i] = last * 3.2;
      }

      const src = c.createBufferSource();
      src.buffer = buffer;

      const filter = c.createBiquadFilter();
      filter.type = 'lowpass';
      const now = c.currentTime;
      filter.frequency.setValueAtTime(140, now);
      filter.frequency.exponentialRampToValueAtTime(520, now + 0.65);
      filter.frequency.exponentialRampToValueAtTime(220, now + durationSec);

      const g = c.createGain();
      g.gain.setValueAtTime(0.0001, now);
      g.gain.linearRampToValueAtTime(0.11, now + 0.25);
      g.gain.setValueAtTime(0.095, now + durationSec * 0.65);
      g.gain.exponentialRampToValueAtTime(0.0001, now + durationSec);

      src.connect(filter);
      filter.connect(g);
      g.connect(c.destination);
      src.start(now);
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
        tone(280, 0.18, 'sine', 0.05, 0, 420);
        tone(420, 0.22, 'triangle', 0.045, 0.08, 560);
      },
      launch(tierKey) {
        const chords = {
          plankton:   [330, 440],
          too_clever: [370, 494],
          schooler:   [392, 523],
          rare:       [440, 587, 659],
          deep_cut:   [494, 659, 784],
          outlier:    [523, 659, 784, 1046],
        };
        const notes = chords[tierKey] || chords.schooler;
        rocketRumble(3.15);
        tone(120, 0.75, 'sawtooth', 0.025, 0.05, 340);
        notes.forEach((n, idx) => {
          tone(n, 0.44, 'sine', 0.045, 2.75 + idx * 0.11);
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

  /* ---------- Preload NASA-Style Transparent PNG Sprites ---------- */
  function loadSprites() {
    const names = ['sun', 'mercury', 'venus', 'earth', 'jupiter', 'saturn', 'pluto', 'spaceship'];
    const map = {};
    names.forEach((name) => {
      const img = new Image();
      img.decoding = 'async';
      img.src = `assets/img/${name}.png`;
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
    let stars = [];
    let particles = [];
    let sprites = null;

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
      duration: 3.7,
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
      const r = Math.max(96, Math.min(160, Math.min(width, height) * 0.20));
      return {
        x: width * 0.015,
        y: height * 0.945,
        r,
      };
    }

    function getPlanetPos(planet) {
      const sun = getSunPos();
      const minY = Math.max(134, 88 + planet.radius * getScale() * 1.15);
      const baseX = width * planet.xFrac;
      const baseY = Math.max(minY, height * planet.yFrac);
      const dist = Math.hypot(baseX - sun.x, baseY - sun.y);
      const baseAng = Math.atan2(baseY - sun.y, baseX - sun.x);
      // Gentle slow orbital breathing
      const drift = Math.sin(elapsed * 0.10 + planet.xFrac * 10) * 0.005;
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
        x: sun.x + sun.r * 0.92,
        y: sun.y - sun.r * 0.80,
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
      const cy = Math.max(118, my + ny * lift);

      const u = 1 - t;
      const x = u * u * sx + 2 * u * t * cx + t * t * dst.x;
      const y = u * u * sy + 2 * u * t * cy + t * t * dst.y;
      const tx = 2 * u * (cx - sx) + 2 * t * (dst.x - cx);
      const ty = 2 * u * (cy - sy) + 2 * t * (dst.y - cy);
      return { x, y, heading: Math.atan2(ty, tx), sx, sy, cx, cy, ex: dst.x, ey: dst.y };
    }

    function seedStars() {
      stars = [];
      const count = Math.min(200, Math.max(100, Math.round((width * height) / 8500)));
      for (let i = 0; i < count; i++) {
        stars.push({
          x: Math.random() * width,
          y: Math.random() * height,
          r: Math.random() < 0.14 ? 1.55 : (0.55 + Math.random() * 0.85),
          alpha: 0.24 + Math.random() * 0.70,
          phase: Math.random() * Math.PI * 2,
          speed: 0.5 + Math.random() * 1.4,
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

    function updateRulerDom() {
      const ruler = document.getElementById('solar-ruler');
      if (!ruler) return;

      const indicator = document.getElementById('ruler-indicator');
      const valEl = document.getElementById('ruler-au-val');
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

      if (indicator) {
        indicator.style.bottom = `${pct}%`;
      }
      if (valEl) {
        valEl.textContent = `${currentAu.toFixed(1)} AU`;
      }

      ruler.querySelectorAll('[data-ruler-planet]').forEach((el) => {
        const k = el.getAttribute('data-ruler-planet');
        el.classList.toggle('is-active', k === activeKey);
      });
    }

    function getFlyProgress() {
      if (!flight.active) return flight.landedKey ? 1 : 0;
      const norm = Math.min(1, flight.elapsed / flight.duration);
      // With 3.7s total: 0..0.19 (0.7s ignition) -> 0.19..0.87 (2.5s flight) -> 0.87..1.0 (0.5s arrival/zoom-out)
      const ignitionEnd = flight.cinematic ? 0.19 : 0.08;
      const flyEnd = flight.cinematic ? 0.87 : 0.98;
      if (norm <= ignitionEnd) return 0;
      if (norm >= flyEnd) return 1;
      return easeInOutCubic((norm - ignitionEnd) / (flyEnd - ignitionEnd));
    }

    function drawBackdrop() {
      const light = isLight();
      const grad = ctx.createRadialGradient(
        width * 0.04, height * 0.94, 30,
        width * 0.52, height * 0.38, Math.max(width, height) * 1.18
      );
      if (light) {
        grad.addColorStop(0, '#FFF5E0');
        grad.addColorStop(0.28, '#F2F6FC');
        grad.addColorStop(0.68, '#E6EDF8');
        grad.addColorStop(1, '#D8E2F3');
      } else {
        grad.addColorStop(0, '#221B35');
        grad.addColorStop(0.26, '#0C1329');
        grad.addColorStop(0.66, '#070C1B');
        grad.addColorStop(1, '#040712');
      }
      ctx.fillStyle = grad;
      ctx.fillRect(0, 0, width, height);

      for (const s of stars) {
        const twinkle = 0.65 + 0.35 * Math.sin(elapsed * s.speed + s.phase);
        const a = s.alpha * twinkle * (light ? 0.18 : 0.85);
        ctx.fillStyle = light ? `rgba(30, 58, 138, ${a})` : `rgba(226, 238, 255, ${a})`;
        ctx.beginPath();
        ctx.arc(s.x, s.y, s.r, 0, Math.PI * 2);
        ctx.fill();
      }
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
          ctx.strokeStyle = light ? 'rgba(37, 99, 235, 0.38)' : 'rgba(56, 189, 248, 0.38)';
          ctx.lineWidth = 1.3;
        } else {
          ctx.strokeStyle = light ? 'rgba(15, 23, 42, 0.09)' : 'rgba(148, 163, 184, 0.16)';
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

      // Smooth warm ambient solar corona glow (no jagged wave lines)
      const glow = ctx.createRadialGradient(sun.x, sun.y, sun.r * 0.65, sun.x, sun.y, sun.r * 2.55 * pulse);
      glow.addColorStop(0, light ? 'rgba(251, 146, 60, 0.42)' : 'rgba(251, 146, 60, 0.50)');
      glow.addColorStop(0.40, light ? 'rgba(251, 191, 36, 0.14)' : 'rgba(245, 158, 11, 0.16)');
      glow.addColorStop(0.75, 'rgba(234, 88, 12, 0.04)');
      glow.addColorStop(1, 'rgba(245, 158, 11, 0)');
      ctx.fillStyle = glow;
      ctx.beginPath();
      ctx.arc(sun.x, sun.y, sun.r * 2.55 * pulse, 0, Math.PI * 2);
      ctx.fill();

      // Photorealistic NASA Sun sprite slowly rotating
      const sunImg = sprites && sprites.sun;
      if (sunImg && sunImg.complete && sunImg.naturalWidth > 0) {
        // Disk occupies ~68% of sun.png width, so scale up cleanly so disk matches sun.r
        const drawR = sun.r / 0.68;
        ctx.save();
        ctx.translate(sun.x, sun.y);
        ctx.rotate(elapsed * 0.015);
        ctx.drawImage(sunImg, -drawR, -drawR, drawR * 2, drawR * 2);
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

      ctx.save();

      // Subtle atmospheric / target halo
      if (isTarget || p.key === 'pluto' || p.key === 'earth') {
        const haloR = r * (isTarget ? 2.4 : 1.75);
        const halo = ctx.createRadialGradient(pos.x, pos.y, r * 0.72, pos.x, pos.y, haloR);
        const col = p.key === 'pluto' ? '251, 191, 36' : '56, 189, 248';
        halo.addColorStop(0, `rgba(${col}, ${isTarget ? 0.34 : 0.16})`);
        halo.addColorStop(1, `rgba(${col}, 0)`);
        ctx.fillStyle = halo;
        ctx.beginPath();
        ctx.arc(pos.x, pos.y, haloR, 0, Math.PI * 2);
        ctx.fill();
      }

      if (img && img.complete && img.naturalWidth > 0) {
        if (p.isWide) {
          // Saturn PNG includes wide tilted rings (~460x260)
          const halfW = r * 2.55;
          const halfH = halfW * (img.naturalHeight / img.naturalWidth);
          ctx.drawImage(img, pos.x - halfW, pos.y - halfH, halfW * 2, halfH * 2);
        } else {
          // Spherical planet PNGs have ~6% transparent padding around the globe
          const drawR = r * 1.12;
          ctx.drawImage(img, pos.x - drawR, pos.y - drawR, drawR * 2, drawR * 2);
        }
      }

      // Arrival shockwave ring
      if (isTarget && flight.arrivalPulse > 0) {
        const pAlpha = (1 - flight.arrivalPulse) * 0.85;
        ctx.strokeStyle = p.key === 'pluto'
          ? `rgba(251, 191, 36, ${pAlpha})`
          : `rgba(56, 189, 248, ${pAlpha})`;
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
      const bx = x - Math.cos(heading) * 16;
      const by = y - Math.sin(heading) * 16;
      for (let i = 0; i < count; i++) {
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

        // Compute fire blast intensity: roars up during ignition, full blaze across the 2.5s flight, throttles down on arrival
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

          ctx.strokeStyle = arcGrad;
          ctx.lineWidth = 2.6;
          ctx.beginPath();
          const steps = 36;
          for (let i = 0; i <= steps; i++) {
            const st = (i / steps) * flyT;
            const sp = getFlightPoint(st, targetPlanet);
            if (i === 0) ctx.moveTo(sp.x, sp.y);
            else ctx.lineTo(sp.x, sp.y);
          }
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
        // Zoom tight into the Sun ignition -> track the rocket across the 2.5s flight -> zoom smoothly back out on arrival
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
          particles.splice(i, 1);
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
        flight.ignitionPulse += dt * 1.1;
        if (flight.ignitionPulse >= 1) flight.ignitionPulse = 0;
      }

      if (flight.arrivalPulse > 0) {
        flight.arrivalPulse += dt * 1.2;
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
        ctx = canvas.getContext('2d');
        sprites = loadSprites();
        resize();
        window.addEventListener('resize', resize);
        if (!rafId) rafId = requestAnimationFrame(frame);
      },
      setTheme(nextTheme) {
        theme = nextTheme === 'light' ? 'light' : 'dark';
      },
      setAu(au) {
        targetAu = Math.max(0, Number(au) || 0);
      },
      getAu() {
        return currentAu;
      },
      launchToTier(tierKey, durationSec = 2.8, cinematic = true) {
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
