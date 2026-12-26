/* Living Ocean Canvas Renderer & Retro Web Audio Sonar Synth for Outlier. */
(function () {
  'use strict';

  // Keep the core gameplay dive transition active even on OS "reduced effects"
  // presets so players see the boat submerge; soften rapid rush streaks below.
  const reducedMotion = false;
  const softMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ---------- Retro Web Audio Synthesizer ---------- */
  const AudioEngine = (function () {
    let ctx = null;
    let muted = false;
    try {
      muted = localStorage.getItem('outlier_muted') === '1';
    } catch {
      muted = false;
    }

    function ensureContext() {
      if (muted) return null;
      if (!ctx) {
        const AudioCtx = window.AudioContext || window.webkitAudioContext;
        if (!AudioCtx) return null;
        try {
          ctx = new AudioCtx();
        } catch {
          return null;
        }
      }
      if (ctx.state === 'suspended') {
        ctx.resume().catch(() => {});
      }
      return ctx;
    }

    function playTone(freq, duration, type = 'sine', gainPeak = 0.06, delay = 0) {
      const c = ensureContext();
      if (!c) return;
      const now = c.currentTime + delay;
      const osc = c.createOscillator();
      const gain = c.createGain();
      osc.type = type;
      osc.frequency.setValueAtTime(freq, now);
      gain.gain.setValueAtTime(0.0001, now);
      gain.gain.linearRampToValueAtTime(gainPeak, now + 0.015);
      gain.gain.exponentialRampToValueAtTime(0.0001, now + duration);
      osc.connect(gain);
      gain.connect(c.destination);
      osc.start(now);
      osc.stop(now + duration + 0.02);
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
        if (!muted) {
          playTone(620, 0.09, 'square', 0.035);
        }
        return muted;
      },
      click() {
        playTone(540, 0.045, 'square', 0.025);
      },
      ping() {
        playTone(760, 0.14, 'sine', 0.045, 0);
        playTone(1040, 0.22, 'sine', 0.04, 0.09);
      },
      start() {
        playTone(440, 0.18, 'triangle', 0.055, 0);
        playTone(660, 0.26, 'sine', 0.05, 0.11);
      },
      dive(deltaMeters = 300) {
        const c = ensureContext();
        if (!c) return;
        const now = c.currentTime;
        const osc = c.createOscillator();
        const filter = c.createBiquadFilter();
        const gain = c.createGain();
        const dur = Math.min(0.95, 0.42 + Math.abs(deltaMeters) / 2200);
        osc.type = 'triangle';
        osc.frequency.setValueAtTime(240, now);
        osc.frequency.exponentialRampToValueAtTime(68, now + dur);
        filter.type = 'lowpass';
        filter.frequency.setValueAtTime(720, now);
        filter.frequency.exponentialRampToValueAtTime(180, now + dur);
        gain.gain.setValueAtTime(0.0001, now);
        gain.gain.linearRampToValueAtTime(0.06, now + 0.06);
        gain.gain.exponentialRampToValueAtTime(0.0001, now + dur);
        osc.connect(filter);
        filter.connect(gain);
        gain.connect(c.destination);
        osc.start(now);
        osc.stop(now + dur + 0.04);
      },
      verdict(status, tier) {
        if (status !== 'valid') {
          playTone(190, 0.22, 'sawtooth', 0.045, 0);
          playTone(135, 0.28, 'triangle', 0.05, 0.12);
          return;
        }
        if (tier === 'outlier') {
          playTone(523.25, 0.18, 'triangle', 0.055, 0);
          playTone(659.25, 0.2, 'triangle', 0.055, 0.09);
          playTone(783.99, 0.24, 'sine', 0.055, 0.18);
          playTone(1046.5, 0.42, 'sine', 0.06, 0.28);
        } else if (tier === 'deep_cut') {
          playTone(493.88, 0.16, 'sine', 0.05, 0);
          playTone(739.99, 0.26, 'sine', 0.05, 0.1);
          playTone(987.77, 0.34, 'sine', 0.05, 0.2);
        } else if (tier === 'rare') {
          playTone(466.16, 0.16, 'sine', 0.048, 0);
          playTone(698.46, 0.24, 'sine', 0.048, 0.1);
          playTone(880, 0.28, 'sine', 0.042, 0.2);
        } else if (tier === 'schooler') {
          playTone(440, 0.14, 'triangle', 0.045, 0);
          playTone(587.33, 0.22, 'sine', 0.045, 0.09);
        } else if (tier === 'too_clever') {
          playTone(392, 0.12, 'triangle', 0.04, 0);
          playTone(493.88, 0.18, 'sine', 0.038, 0.08);
        } else {
          playTone(330, 0.14, 'sine', 0.038, 0);
        }
      },
    };
  })();

  /* ---------- Ocean Depth Camera & Pixel Canvas Renderer ---------- */
  const SeaEngine = (function () {
    let canvas = null;
    let ctx = null;
    let rulerEl = null;
    let zoneBadgeEl = null;
    let companionBubbleEl = null;
    let companionTimer = null;

    let W = 1280;
    let H = 720;
    let currentDepth = 0;
    let targetDepth = 0;
    let prevDepth = 0;
    let diveVelocity = 0;
    let diveAnim = {
      active: false,
      fromDepth: 0,
      toDepth: 0,
      elapsed: 0,
      duration: 1.0,
    };
    let depthListener = null;
    let lastNotifiedDepth = -1;
    let bubbleCooldown = 0;
    let rafId = null;
    let time = 0;
    let lastZoneText = '';
    let lastRulerKey = -1;

    const clouds = [
      { x: 0.08, y: 0.13, w: 72, h: 12, speed: 0.004, tint: 'rgba(255,255,255,0.68)' },
      { x: 0.14, y: 0.16, w: 120, h: 16, speed: 0.006, tint: 'rgba(255,255,255,0.88)' },
      { x: 0.19, y: 0.09, w: 84, h: 14, speed: 0.003, tint: 'rgba(255,255,255,0.74)' },
      { x: 0.44, y: 0.07, w: 96, h: 14, speed: 0.005, tint: 'rgba(255,255,255,0.86)' },
      { x: 0.42, y: 0.11, w: 164, h: 18, speed: 0.007, tint: 'rgba(255,255,255,0.92)' },
      { x: 0.72, y: 0.21, w: 108, h: 12, speed: 0.0045, tint: 'rgba(255,244,214,0.82)' },
      { x: 0.77, y: 0.18, w: 76, h: 10, speed: 0.0032, tint: 'rgba(255,244,214,0.68)' },
      { x: 0.02, y: 0.28, w: 80, h: 10, speed: 0.0052, tint: 'rgba(235,248,255,0.58)' },
    ];

    const fishes = [];
    for (let i = 0; i < 14; i++) {
      fishes.push({
        x: Math.random(),
        depth: 120 + i * 165 + (Math.random() * 60 - 30),
        speed: (0.008 + Math.random() * 0.016) * (i % 2 === 0 ? 1 : -1),
        scale: 0.8 + Math.random() * 0.9,
        phase: Math.random() * Math.PI * 2,
      });
    }

    const jellies = [];
    for (let i = 0; i < 7; i++) {
      jellies.push({
        x: 0.08 + Math.random() * 0.84,
        depth: 1350 + i * 480 + Math.random() * 200,
        speed: 0.1 + Math.random() * 0.2,
        phase: Math.random() * Math.PI * 2,
        color: i % 2 === 0 ? '#3CE5FF' : '#FF4F7B',
      });
    }

    const spores = [];
    for (let i = 0; i < 64; i++) {
      spores.push({
        x: Math.random(),
        y: Math.random(),
        size: Math.random() > 0.7 ? 3 : 2,
        speedY: 0.008 + Math.random() * 0.024,
        phase: Math.random() * Math.PI * 2,
        warm: i % 5 === 0,
      });
    }

    const bursts = [];
    const sonarRings = [];
    const boatBubbles = [];
    const rushStreaks = [];
    for (let i = 0; i < 24; i++) {
      rushStreaks.push({
        x: Math.random(),
        y: Math.random(),
        len: 14 + Math.random() * 28,
        speed: 0.75 + Math.random() * 1.1,
      });
    }

    function easeInOutCubic(t) {
      return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
    }

    function clamp(val, min, max) {
      return Math.max(min, Math.min(max, val));
    }

    function spawnSurfaceSplash(x, y) {
      if (reducedMotion) return;
      for (let i = 0; i < 22; i++) {
        const angle = -Math.PI + Math.random() * Math.PI;
        const speed = 55 + Math.random() * 145;
        const maxLife = 0.45 + Math.random() * 0.48;
        bursts.push({
          x: x + (Math.random() * 48 - 24),
          y: y + (Math.random() * 6 - 3),
          vx: Math.cos(angle) * speed * 0.75,
          vy: Math.sin(angle) * speed - 20,
          size: Math.random() > 0.55 ? 4 : 3,
          life: maxLife,
          maxLife,
          rgb: i % 3 === 0 ? '242, 247, 255' : '155, 232, 255',
        });
      }
    }

    function zoneInfoForDepth(d) {
      const meters = Math.round(d);
      if (meters < 450) {
        return `${meters} m · SURFACE FREQUENCY`;
      }
      if (meters < 1200) {
        return `${meters} m · TWILIGHT ZONE · light is fading`;
      }
      if (meters < 2500) {
        return `${meters} m · MIDNIGHT ZONE · beyond sunlight`;
      }
      if (meters < 4000) {
        return `${meters} m · ABYSSAL PLAIN · high pressure`;
      }
      return `${meters} m · OUTLIER TRENCH · uncharted floor`;
    }

    function resize() {
      if (!canvas) return;
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      W = window.innerWidth;
      H = window.innerHeight;
      canvas.width = Math.floor(W * dpr);
      canvas.height = Math.floor(H * dpr);
      canvas.style.width = `${W}px`;
      canvas.style.height = `${H}px`;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      ctx.imageSmoothingEnabled = false;
      buildDepthRuler();
    }

    function buildDepthRuler() {
      if (!rulerEl) return;
      const marks = [0, 300, 600, 1000, 1500, 2000, 2500, 3000, 4000, 5000, 6000];
      rulerEl.innerHTML = marks.map((m) => (
        `<div class="ruler-mark" data-depth="${m}"><span></span><em>${m}m</em></div>`
      )).join('');
      lastRulerKey = -1;
    }

    function syncChrome(horizonY) {
      if (zoneBadgeEl) {
        const text = zoneInfoForDepth(currentDepth);
        if (text !== lastZoneText) {
          zoneBadgeEl.textContent = text;
          lastZoneText = text;
        }
        // Keep badge just beneath waterline at surface, pinned near lower-right deep down.
        const clampedTop = Math.max(82, Math.min(H - 130, horizonY + 18));
        zoneBadgeEl.style.top = `${Math.round(currentDepth < 450 ? clampedTop : H - 150)}px`;
      }

      if (rulerEl) {
        const rounded = Math.round(currentDepth * 2);
        if (rounded !== lastRulerKey) {
          lastRulerKey = rounded;
          const children = rulerEl.children;
          for (let i = 0; i < children.length; i++) {
            const el = children[i];
            const m = Number(el.getAttribute('data-depth'));
            const y = horizonY + m * 0.65;
            if (y < 60 || y > H - 40) {
              el.style.opacity = '0';
            } else {
              el.style.opacity = '0.58';
              el.style.transform = `translateY(${Math.round(y)}px)`;
            }
          }
        }
      }
    }

    function lerp(a, b, t) {
      return a + (b - a) * t;
    }

    function lerpHex(hexA, hexB, t) {
      const a = parseInt(hexA.slice(1), 16);
      const b = parseInt(hexB.slice(1), 16);
      const ar = (a >> 16) & 255;
      const ag = (a >> 8) & 255;
      const ab = a & 255;
      const br = (b >> 16) & 255;
      const bg = (b >> 8) & 255;
      const bb = b & 255;
      const rr = Math.round(lerp(ar, br, t));
      const rg = Math.round(lerp(ag, bg, t));
      const rb = Math.round(lerp(ab, bb, t));
      return `rgb(${rr}, ${rg}, ${rb})`;
    }

    function drawBoat(x, y, t, pitchRad, depth) {
      const submerged = depth > 1;
      const bobAmp = submerged ? 2.4 : 3.2;
      const bob = Math.sin(t * (submerged ? 1.15 : 1.45)) * bobAmp;
      const bx = Math.round(x);
      const by = Math.round(y + bob);

      // Wake shimmer on surface waterline only
      if (!submerged || depth < 32) {
        const wakeAlpha = clamp(1 - depth / 32, 0, 1);
        ctx.fillStyle = `rgba(205, 244, 255, ${(0.34 * wakeAlpha).toFixed(3)})`;
        ctx.fillRect(bx - 52, Math.round(y) + 1, 108, 2);
        ctx.fillStyle = `rgba(130, 214, 240, ${(0.22 * wakeAlpha).toFixed(3)})`;
        ctx.fillRect(bx - 36, Math.round(y) + 4, 76, 2);
      }

      ctx.save();
      ctx.translate(bx, by);
      ctx.rotate(pitchRad);

      // Underwater searchlight beam from the bow (turns on once submerged)
      if (depth > 30) {
        const beamStrength = clamp((depth - 30) / 380, 0, 1);
        const sway = Math.sin(t * 1.1) * 10;
        const beamLen = 190 + Math.min(120, depth * 0.08);
        const grad = ctx.createLinearGradient(28, -8, 28 + beamLen, -2 + sway);
        grad.addColorStop(0, `rgba(255, 236, 179, ${(0.28 * beamStrength).toFixed(3)})`);
        grad.addColorStop(0.35, `rgba(60, 229, 255, ${(0.14 * beamStrength).toFixed(3)})`);
        grad.addColorStop(1, 'rgba(60, 229, 255, 0)');
        ctx.fillStyle = grad;
        ctx.beginPath();
        ctx.moveTo(28, -10);
        ctx.lineTo(28 + beamLen, -52 + sway);
        ctx.lineTo(28 + beamLen, 36 + sway);
        ctx.lineTo(28, -4);
        ctx.closePath();
        ctx.fill();
      }

      // Hull silhouette
      ctx.fillStyle = '#1E3147';
      ctx.fillRect(-32, -10, 64, 10);
      ctx.fillRect(-26, -4, 52, 6);
      ctx.fillStyle = '#2A435F';
      ctx.fillRect(-30, -12, 60, 3);
      if (depth > 25) {
        // Subtle cyan rim highlight so hull reads crisply in deep abyssal water
        ctx.fillStyle = 'rgba(60, 229, 255, 0.35)';
        ctx.fillRect(-30, -12, 60, 1);
      }

      // Wheelhouse cabin
      ctx.fillStyle = '#243A52';
      ctx.fillRect(-16, -24, 26, 12);
      // Warm porthole window
      ctx.fillStyle = '#FFD27A';
      ctx.fillRect(-10, -20, 6, 4);
      ctx.fillRect(0, -20, 4, 4);

      // Smokestack / antenna mast
      ctx.fillStyle = '#1A2B3F';
      ctx.fillRect(-2, -58, 5, 34);
      // Crossbeam
      ctx.fillRect(-9, -48, 19, 3);

      // Small pixel flag fluttering gently
      const wave = Math.sin(t * (submerged ? 4.4 : 3.2)) > 0 ? 0 : 2;
      ctx.fillStyle = '#334E6B';
      ctx.fillRect(3, -52, 12, 7);
      ctx.fillRect(15, -52 + wave, 6, 5);

      // Blinking masthead sonar beacon
      const pulse = 0.55 + 0.45 * Math.sin(t * 2.8);
      ctx.fillStyle = `rgba(255, 79, 123, ${(0.24 * pulse).toFixed(3)})`;
      ctx.fillRect(-8, -69, 17, 15);
      ctx.fillStyle = `rgba(60, 229, 255, ${(0.38 * pulse).toFixed(3)})`;
      ctx.fillRect(-5, -66, 11, 9);
      ctx.fillStyle = pulse > 0.5 ? '#FF6B91' : '#3CE5FF';
      ctx.fillRect(-2, -63, 5, 5);

      ctx.restore();
    }

    function drawPixelFish(x, y, scale, dir, alpha) {
      ctx.save();
      ctx.translate(Math.round(x), Math.round(y));
      ctx.scale(dir * scale, scale);
      ctx.fillStyle = `rgba(5, 14, 24, ${alpha})`;
      // Tapered pixel fish body facing +x
      ctx.fillRect(-10, -5, 20, 10);
      ctx.fillRect(-6, -7, 12, 2);
      ctx.fillRect(-6, 5, 12, 2);
      ctx.fillRect(10, -3, 5, 6);
      ctx.fillRect(15, -1, 3, 2);
      // Forked tail fin behind -x
      ctx.fillRect(-14, -3, 4, 6);
      ctx.fillRect(-19, -7, 5, 5);
      ctx.fillRect(-19, 2, 5, 5);
      ctx.restore();
    }

    function drawJelly(x, y, phase, color, alpha) {
      const pulse = Math.sin(phase) * 2;
      const jx = Math.round(x);
      const jy = Math.round(y);
      ctx.save();
      ctx.fillStyle = color;
      ctx.globalAlpha = alpha * 0.14;
      ctx.fillRect(jx - 24, jy - 20, 48, 42);
      ctx.globalAlpha = alpha * 0.45;
      ctx.fillRect(jx - 12, jy - 8, 24, 12);
      ctx.fillRect(jx - 8, jy - 12, 16, 4);
      // Tentacles
      ctx.globalAlpha = alpha * 0.32;
      ctx.fillRect(jx - 9, jy + 4, 2, Math.round(14 + pulse));
      ctx.fillRect(jx - 3, jy + 4, 2, Math.round(18 - pulse));
      ctx.fillRect(jx + 3, jy + 4, 2, Math.round(16 + pulse));
      ctx.fillRect(jx + 9, jy + 4, 2, Math.round(12 - pulse));
      ctx.restore();
    }

    function drawFrame(dt) {
      if (!ctx) return;

      prevDepth = currentDepth;
      if (!reducedMotion) {
        if (diveAnim.active) {
          diveAnim.elapsed += dt;
          const t = clamp(diveAnim.elapsed / diveAnim.duration, 0, 1);
          const eased = easeInOutCubic(t);
          currentDepth = lerp(diveAnim.fromDepth, diveAnim.toDepth, eased);
          diveVelocity = dt > 0 ? (currentDepth - prevDepth) / dt : 0;
          if (t >= 1) {
            currentDepth = diveAnim.toDepth;
            diveAnim.active = false;
            diveVelocity = 0;
          }
        } else {
          diveVelocity *= Math.pow(0.08, dt);
          if (Math.abs(diveVelocity) < 0.5) diveVelocity = 0;
        }
        time += dt;
      } else {
        currentDepth = targetDepth;
        diveAnim.active = false;
        diveVelocity = 0;
      }

      if (depthListener) {
        const roundedDepth = Math.round(currentDepth);
        if (roundedDepth !== lastNotifiedDepth) {
          lastNotifiedDepth = roundedDepth;
          depthListener(roundedDepth);
        }
      }
      document.body.classList.toggle('is-deep', currentDepth > 220);

      const depthRatio = Math.min(1, currentDepth / 4500);
      const baseHorizon = H * 0.47;
      const horizonY = baseHorizon - currentDepth * 0.65;
      const boatX = W < 640 ? W * 0.14 : W * 0.21;
      const boatY = currentDepth <= 1
        ? horizonY
        : Math.max(horizonY, H * 0.45) + clamp(diveVelocity * 0.035, -26, 44);
      const boatPitch = clamp(diveVelocity * 0.00055, -0.26, 0.36);

      // Surface splash foam when crossing 15m waterline either direction
      if ((prevDepth < 15 && currentDepth >= 15) || (prevDepth >= 15 && currentDepth < 15)) {
        spawnSurfaceSplash(boatX, Math.max(12, horizonY));
      }

      // 1. Deep ocean background fill
      const topCol = lerpHex('#122F47', '#020610', Math.min(1, currentDepth / 2200));
      const botCol = lerpHex('#061120', '#010206', depthRatio);
      const seaGrad = ctx.createLinearGradient(0, Math.max(0, horizonY), 0, H);
      seaGrad.addColorStop(0, topCol);
      seaGrad.addColorStop(0.28, lerpHex('#0B1E32', '#030814', Math.min(1, currentDepth / 2400)));
      seaGrad.addColorStop(1, botCol);
      ctx.fillStyle = seaGrad;
      ctx.fillRect(0, 0, W, H);

      // 2. Sky band when waterline is on screen
      if (horizonY > -20) {
        const skyGrad = ctx.createLinearGradient(0, 0, W, 0);
        skyGrad.addColorStop(0, '#69A9C5');
        skyGrad.addColorStop(0.42, '#9CCEDC');
        skyGrad.addColorStop(0.78, '#CBE2DC');
        skyGrad.addColorStop(1, '#E6E2C5');
        ctx.fillStyle = skyGrad;
        ctx.fillRect(0, 0, W, Math.max(0, horizonY));

        // Vertical mist darkening towards waterline
        const mistGrad = ctx.createLinearGradient(0, horizonY - 190, 0, horizonY);
        mistGrad.addColorStop(0, 'rgba(30, 56, 78, 0)');
        mistGrad.addColorStop(0.65, 'rgba(30, 56, 78, 0.36)');
        mistGrad.addColorStop(1, 'rgba(18, 42, 62, 0.85)');
        ctx.fillStyle = mistGrad;
        ctx.fillRect(0, Math.max(0, horizonY - 190), W, 190);

        // Pixel square sun upper-right
        const sunX = Math.round(W * 0.85);
        const sunY = Math.round(horizonY - H * 0.34);
        if (sunY > -120) {
          ctx.fillStyle = 'rgba(255, 248, 214, 0.22)';
          ctx.fillRect(sunX - 42, sunY - 42, 84, 84);
          ctx.fillStyle = 'rgba(255, 248, 214, 0.72)';
          ctx.fillRect(sunX - 20, sunY - 20, 40, 40);
        }

        // Drifting pixel cloud bars
        for (let i = 0; i < clouds.length; i++) {
          const c = clouds[i];
          const cx = ((c.x + time * c.speed) % 1.25 - 0.12) * W;
          const cy = horizonY - H * (0.47 - c.y);
          if (cy + c.h > 0 && cy < horizonY - 30) {
            ctx.fillStyle = c.tint;
            ctx.fillRect(Math.round(cx), Math.round(cy), c.w, c.h);
          }
        }

        // Waterline shimmer bar & shallow surface reflection band
        ctx.fillStyle = 'rgba(155, 224, 245, 0.62)';
        ctx.fillRect(0, Math.round(horizonY), W, 2);

        // Tick notches across the horizon line
        ctx.fillStyle = 'rgba(205, 244, 255, 0.28)';
        for (let tx = 40; tx < W; tx += 84) {
          ctx.fillRect(tx, Math.round(horizonY) - 2, 2, 6);
        }

        const shallowGrad = ctx.createLinearGradient(0, horizonY + 2, 0, horizonY + 115);
        shallowGrad.addColorStop(0, 'rgba(92, 162, 188, 0.34)');
        shallowGrad.addColorStop(1, 'rgba(10, 26, 44, 0)');
        ctx.fillStyle = shallowGrad;
        ctx.fillRect(0, Math.round(horizonY) + 2, W, 115);
      }

      // 3. Angled underwater light shafts (surface through twilight)
      const shaftAlpha = Math.max(0, 1 - currentDepth / 1550) * 0.065;
      if (shaftAlpha > 0.004) {
        const shafts = [
          { x: 0.16, w: 96, skew: 0.22 },
          { x: 0.38, w: 140, skew: 0.24 },
          { x: 0.64, w: 112, skew: 0.2 },
          { x: 0.86, w: 84, skew: 0.22 },
        ];
        ctx.fillStyle = `rgba(170, 232, 255, ${shaftAlpha.toFixed(4)})`;
        for (let i = 0; i < shafts.length; i++) {
          const s = shafts[i];
          const topX = s.x * W + Math.sin(time * 0.4 + i) * 18;
          const topY = Math.max(0, horizonY);
          const h = H - topY;
          ctx.beginPath();
          ctx.moveTo(topX, topY);
          ctx.lineTo(topX + s.w, topY);
          ctx.lineTo(topX + s.w - h * s.skew, H);
          ctx.lineTo(topX - h * s.skew, H);
          ctx.closePath();
          ctx.fill();
        }
      }

      // 4. Silhouetted swimming fish in shallow & twilight water
      for (let i = 0; i < fishes.length; i++) {
        const f = fishes[i];
        const fy = horizonY + f.depth * 0.65;
        if (fy < Math.max(horizonY + 26, -30) || fy > H + 30) continue;
        const progress = ((f.x + time * f.speed) % 1.3 + 1.3) % 1.3 - 0.15;
        const fx = progress * W;
        const bobY = Math.sin(time * 1.8 + f.phase) * 5;
        drawPixelFish(fx, fy + bobY, f.scale, f.speed >= 0 ? 1 : -1, 0.38);
      }

      // 5. Bioluminescent jellyfish in midnight/abyss zones
      for (let i = 0; i < jellies.length; i++) {
        const j = jellies[i];
        const jy = horizonY + j.depth * 0.65;
        if (jy < -60 || jy > H + 60) continue;
        const jx = j.x * W + Math.sin(time * 0.7 + j.phase) * 24;
        const floatY = jy + Math.cos(time * 0.9 + j.phase) * 12;
        drawJelly(jx, floatY, time * 2.2 + j.phase, j.color, 0.8);
      }

      // 6. Vertical kinetic rush streaks while plunging or surfacing fast
      if (!softMotion && Math.abs(diveVelocity) > 80) {
        const streakAlpha = clamp((Math.abs(diveVelocity) - 80) / 700, 0, 0.24);
        const dir = diveVelocity >= 0 ? -1 : 1;
        ctx.fillStyle = `rgba(170, 232, 255, ${streakAlpha.toFixed(3)})`;
        for (let i = 0; i < rushStreaks.length; i++) {
          const st = rushStreaks[i];
          st.y = ((st.y + dir * st.speed * dt * (1 + Math.abs(diveVelocity) / 600)) % 1 + 1) % 1;
          const sy = st.y * H;
          if (sy < horizonY + 8) continue;
          ctx.fillRect(Math.round(st.x * W), Math.round(sy), 2, Math.round(st.len));
        }
      }

      // 7. Faint expanding sonar rings
      for (let i = sonarRings.length - 1; i >= 0; i--) {
        const r = sonarRings[i];
        r.radius += dt * 190;
        r.alpha -= dt * 0.55;
        if (r.alpha <= 0) {
          sonarRings.splice(i, 1);
          continue;
        }
        ctx.strokeStyle = `rgba(${r.rgb}, ${r.alpha.toFixed(3)})`;
        ctx.lineWidth = 2;
        ctx.beginPath();
        ctx.arc(r.x, r.y, r.radius, 0, Math.PI * 2);
        ctx.stroke();
      }

      // 7. Ambient marine snow & deep trench warm spores
      const sporeVis = 0.25 + depthRatio * 0.55;
      for (let i = 0; i < spores.length; i++) {
        const p = spores[i];
        const py = ((p.y - time * p.speedY) % 1 + 1) % 1 * H;
        if (py < horizonY + 8) continue;
        const px = p.x * W + Math.sin(time * 0.8 + p.phase) * 10;
        const twinkle = 0.5 + 0.5 * Math.sin(time * 1.9 + p.phase);
        if (p.warm && currentDepth > 1800) {
          ctx.fillStyle = `rgba(247, 201, 72, ${(sporeVis * twinkle * 0.55).toFixed(3)})`;
        } else {
          ctx.fillStyle = `rgba(148, 224, 255, ${(sporeVis * twinkle * 0.35).toFixed(3)})`;
        }
        ctx.fillRect(Math.round(px), Math.round(py), p.size, p.size);
      }

      // 8.5. Boat stern bubbles (dense while diving, gentle idle stream submerged)
      if (!reducedMotion && (Math.abs(diveVelocity) > 25 || currentDepth > 25)) {
        bubbleCooldown -= dt;
        if (bubbleCooldown <= 0) {
          const isDivingFast = Math.abs(diveVelocity) > 25;
          const sternOffsetX = -26 * Math.cos(boatPitch);
          const sternOffsetY = -26 * Math.sin(boatPitch) - 2;
          boatBubbles.push({
            x: boatX + sternOffsetX + (Math.random() * 10 - 5),
            y: boatY + sternOffsetY + (Math.random() * 6 - 3),
            vy: isDivingFast ? -(65 + Math.random() * 95) : -(26 + Math.random() * 28),
            vx: (Math.random() - 0.5) * 20,
            size: Math.random() > 0.6 ? 5 : 3,
            life: isDivingFast ? 0.95 + Math.random() * 0.65 : 0.75 + Math.random() * 0.45,
            maxLife: 1.3,
          });
          bubbleCooldown = isDivingFast ? 0.032 : 0.34;
        }
      }
      for (let i = boatBubbles.length - 1; i >= 0; i--) {
        const bb = boatBubbles[i];
        bb.x += bb.vx * dt;
        bb.y += bb.vy * dt;
        bb.life -= dt;
        if (bb.life <= 0 || bb.y < horizonY) {
          boatBubbles.splice(i, 1);
          continue;
        }
        const a = clamp(bb.life / bb.maxLife, 0, 1) * 0.62;
        ctx.fillStyle = `rgba(195, 240, 255, ${a.toFixed(3)})`;
        ctx.fillRect(Math.round(bb.x), Math.round(bb.y), bb.size, bb.size);
      }

      // Always render the vessel (surface bobbing OR pitched diving submarine-boat with headlight)
      drawBoat(boatX, boatY, time, boatPitch, currentDepth);

      // 9. Burst bubbles / particles on answer verdict & splash
      for (let i = bursts.length - 1; i >= 0; i--) {
        const b = bursts[i];
        b.x += b.vx * dt;
        b.y += b.vy * dt;
        b.vy -= 28 * dt;
        b.life -= dt;
        if (b.life <= 0) {
          bursts.splice(i, 1);
          continue;
        }
        ctx.fillStyle = `rgba(${b.rgb}, ${(b.life / b.maxLife).toFixed(3)})`;
        ctx.fillRect(Math.round(b.x), Math.round(b.y), b.size, b.size);
      }

      syncChrome(horizonY);

      if (!reducedMotion) {
        rafId = requestAnimationFrame(loop);
      }
    }

    let lastTs = 0;
    function loop(ts) {
      if (!lastTs) lastTs = ts;
      const dt = Math.min(0.05, (ts - lastTs) / 1000);
      lastTs = ts;
      drawFrame(dt);
    }

    function init() {
      canvas = document.getElementById('sea-canvas');
      rulerEl = document.getElementById('depth-ruler');
      zoneBadgeEl = document.getElementById('zone-badge');
      companionBubbleEl = document.getElementById('companion-bubble');
      if (!canvas) return;
      ctx = canvas.getContext('2d');
      resize();
      window.addEventListener('resize', resize);
      drawFrame(0.016);
      if (!reducedMotion && rafId === null) {
        lastTs = 0;
        rafId = requestAnimationFrame(loop);
      }
    }

    function setDepth(meters, instant = false) {
      const clamped = Math.max(0, Math.min(7500, Number(meters) || 0));
      targetDepth = clamped;
      if (instant || reducedMotion) {
        currentDepth = clamped;
        prevDepth = clamped;
        diveVelocity = 0;
        diveAnim.active = false;
        if (depthListener) {
          const rounded = Math.round(clamped);
          lastNotifiedDepth = rounded;
          depthListener(rounded);
        }
        drawFrame(0.016);
        return;
      }

      const delta = clamped - currentDepth;
      if (Math.abs(delta) <= 1) {
        currentDepth = clamped;
        diveAnim.active = false;
        diveVelocity = 0;
        return;
      }

      diveAnim.active = true;
      diveAnim.fromDepth = currentDepth;
      diveAnim.toDepth = clamped;
      diveAnim.elapsed = 0;
      diveAnim.duration = clamp(0.85 + Math.abs(delta) / 1100, 0.9, 1.85);
    }

    function onDepthChange(fn) {
      depthListener = typeof fn === 'function' ? fn : null;
      if (depthListener) {
        lastNotifiedDepth = Math.round(currentDepth);
        depthListener(lastNotifiedDepth);
      }
    }

    function triggerDiveBurst(tier) {
      let rgb = '60, 229, 255';
      if (tier === 'outlier') rgb = '247, 201, 72';
      else if (tier === 'deep_cut') rgb = '60, 229, 255';
      else if (tier === 'rare') rgb = '45, 212, 191';
      else if (tier === 'schooler') rgb = '96, 165, 250';
      else if (tier === 'too_clever') rgb = '251, 146, 60';
      else if (tier === 'plankton') rgb = '148, 163, 184';
      else rgb = '255, 79, 123';

      sonarRings.push({ x: W * 0.5, y: H * 0.44, radius: 18, alpha: 0.42, rgb });

      if (reducedMotion) return;
      const count = tier === 'outlier' ? 34 : tier === 'deep_cut' ? 26 : tier === 'rare' ? 20 : 14;
      for (let i = 0; i < count; i++) {
        const angle = (Math.PI * 2 * i) / count + Math.random() * 0.3;
        const speed = 40 + Math.random() * 140;
        const maxLife = 0.7 + Math.random() * 0.7;
        bursts.push({
          x: W * 0.5 + (Math.random() * 60 - 30),
          y: H * 0.42 + (Math.random() * 40 - 20),
          vx: Math.cos(angle) * speed,
          vy: Math.sin(angle) * speed - 35,
          size: Math.random() > 0.65 ? 5 : 3,
          life: maxLife,
          maxLife,
          rgb,
        });
      }
    }

    function setCompanionText(text, resetMs = 0) {
      if (!companionBubbleEl) return;
      if (companionTimer) {
        clearTimeout(companionTimer);
        companionTimer = null;
      }
      companionBubbleEl.textContent = text;
      companionBubbleEl.classList.add('is-active');
      if (resetMs > 0) {
        companionTimer = setTimeout(() => {
          companionBubbleEl.textContent = 'beep';
          companionBubbleEl.classList.remove('is-active');
        }, resetMs);
      }
    }

    return {
      init,
      setDepth,
      onDepthChange,
      getDepth() {
        return currentDepth;
      },
      triggerDiveBurst,
      setCompanionText,
    };
  })();

  window.OutlierAudio = AudioEngine;
  window.OutlierSea = SeaEngine;
})();
