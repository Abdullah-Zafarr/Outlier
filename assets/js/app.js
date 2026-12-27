/* Outlier — Sleek Astronomical Solar System UI Controller (Sun -> Pluto). */
(function () {
  'use strict';

  const Icons = window.OutlierIcons;
  const API = window.OutlierAPI;
  const Space = window.OutlierSpace;
  const Audio = window.OutlierAudio;

  const POINTS_PER_AU = 10;
  const LAUNCH_DURATION_MS = 5700;

  const TIER_INFO = {
    plankton:   { label: 'MERCURY',         short: 'MERCURY', note: 'Barely left the Sun. Super common pick.', planet: 'mercury' },
    too_clever: { label: 'VENUS',           short: 'VENUS',   note: 'Warming up, still in the inner crowd.',   planet: 'venus' },
    schooler:   { label: 'EARTH',           short: 'EARTH',   note: 'Right in the middle — comfortable pick.', planet: 'earth' },
    rare:       { label: 'JUPITER',         short: 'JUPITER', note: 'Past the asteroid belt. Solid rare pick.', planet: 'jupiter' },
    deep_cut:   { label: 'SATURN',          short: 'SATURN',  note: 'Way out in the outer rings. Deep cut!',   planet: 'saturn' },
    outlier:    { label: 'PLUTO · OUTLIER', short: 'PLUTO',   note: 'Dwarf planet, giant brain. True Outlier!', planet: 'pluto' },
  };

  const VALID_TIERS = ['plankton', 'too_clever', 'schooler', 'rare', 'deep_cut', 'outlier'];

  const HERO_SAMPLES = [
    { answer: 'France',        pts: 15, tier: 'plankton',   pct: '78.4%' },
    { answer: 'Switzerland',   pts: 31, tier: 'too_clever', pct: '46.5%' },
    { answer: 'Iceland',       pts: 49, tier: 'schooler',   pct: '21.8%' },
    { answer: 'Croatia',       pts: 58, tier: 'rare',       pct: '14.8%' },
    { answer: 'Luxembourg',    pts: 78, tier: 'deep_cut',   pct: '4.6%' },
    { answer: 'Liechtenstein', pts: 96, tier: 'outlier',    pct: '0.6%' },
  ];

  const state = {
    theme: 'dark',
    player: null,
    modes: [],
    difficulties: [],
    questionsPerRound: 5,
    selectedModeSlug: 'geography',
    selectedDifficulty: 'medium',
    showSignalGuide: false,
    heroSampleIdx: 5,
    activeGame: null,
    justCompletedToken: null,
    authTab: 'login',
    leaderboardMode: 'all',
    submitting: false,
    autocorrectConfirmed: '',
    timer: {
      rafId: null,
      deadlineMs: 0,
      durationMs: 0,
      expired: false,
      lastShownSec: null,
    },
  };

  const els = {
    viewRoot: document.getElementById('view-root'),
    headerAuth: document.getElementById('header-auth'),
    themeBtn: document.getElementById('btn-toggle-theme'),
    muteBtn: document.getElementById('btn-mute-sound'),
    srLive: document.getElementById('sr-live'),
    toastRoot: document.getElementById('toast-root'),
    authModal: document.getElementById('auth-modal'),
    authTitle: document.getElementById('auth-modal-title'),
    authForm: document.getElementById('auth-form'),
    authUsername: document.getElementById('auth-username'),
    authDisplayGroup: document.getElementById('auth-display-group'),
    authDisplayName: document.getElementById('auth-display-name'),
    authPassword: document.getElementById('auth-password'),
    authError: document.getElementById('auth-error'),
    authSubmitBtn: document.getElementById('auth-submit-btn'),
    btnCloseAuth: document.getElementById('btn-close-auth'),
    tabLogin: document.getElementById('tab-login'),
    tabRegister: document.getElementById('tab-register'),
  };

  function escapeHtml(val) {
    return String(val ?? '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function announce(text) {
    els.srLive.textContent = '';
    setTimeout(() => {
      els.srLive.textContent = text;
    }, 25);
  }

  function showToast(msg) {
    const el = document.createElement('div');
    el.className = 'toast';
    el.textContent = msg;
    els.toastRoot.appendChild(el);
    setTimeout(() => el.remove(), 3200);
  }

  function toAu(points) {
    return (Number(points) || 0) / POINTS_PER_AU;
  }

  function formatAu(points) {
    return `${toAu(points).toFixed(1)} AU`;
  }

  function formatSeconds(ms) {
    return `${(Math.max(0, Number(ms) || 0) / 1000).toFixed(1)}s`;
  }

  function formatDate(mysqlDate) {
    if (!mysqlDate) return '';
    const d = new Date(mysqlDate.replace(' ', 'T'));
    if (Number.isNaN(d.getTime())) return mysqlDate;
    return d.toLocaleDateString(undefined, { month: 'short', day: 'numeric' });
  }

  function renderMeterTicks(score, tier) {
    const filled = Math.max(0, Math.min(10, Math.round((Number(score) || 0) / 10)));
    const safeTier = VALID_TIERS.includes(tier) ? tier : 'plankton';
    let out = '';
    for (let i = 1; i <= 10; i++) {
      out += `<span class="meter-tick ${i <= filled ? `is-filled tier-${safeTier}` : ''}"></span>`;
    }
    return `<span class="verdict-meter" role="img" aria-label="Rarity ${score} out of 100">${out}</span>`;
  }

  /* ---------- Theme & Audio Toggles ---------- */
  function applyTheme(nextTheme) {
    state.theme = nextTheme === 'light' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', state.theme);
    Space.setTheme(state.theme);
    try {
      localStorage.setItem('outlier_theme', state.theme);
    } catch {}
    if (els.themeBtn) {
      els.themeBtn.innerHTML = Icons.get(state.theme === 'dark' ? 'sun' : 'moon', 17);
      els.themeBtn.setAttribute(
        'aria-label',
        state.theme === 'dark' ? 'Switch to light mode' : 'Switch to dark mode'
      );
    }
  }

  function syncMuteIcon() {
    const muted = Audio.isMuted();
    els.muteBtn.innerHTML = Icons.get(muted ? 'soundOff' : 'soundOn', 17);
    els.muteBtn.setAttribute('aria-pressed', String(muted));
    els.muteBtn.setAttribute('aria-label', muted ? 'Unmute sound' : 'Mute sound');
  }

  function setDivingMode(isDiving) {
    document.body.classList.toggle('is-diving', Boolean(isDiving));
  }

  function setLaunchingMode(isLaunching) {
    document.body.classList.toggle('is-launching', Boolean(isLaunching));
  }

  function updateHeaderNav(route) {
    document.querySelectorAll('.nav-link').forEach((link) => {
      const target = link.getAttribute('data-nav');
      const active = target === route || (route === 'results' && target === 'play');
      link.classList.toggle('is-active', active);
    });
  }

  function renderHeaderAuth() {
    if (state.player) {
      const name = escapeHtml(state.player.display_name || state.player.username);
      els.headerAuth.innerHTML = `
        <a href="#profile" class="auth-pill-btn" aria-label="Profile for ${name}">
          <span class="auth-dot" aria-hidden="true"></span>
          <span>${name}</span>
        </a>
        <button type="button" class="auth-pill-btn" id="btn-logout">Sign Out</button>
      `;
      document.getElementById('btn-logout').addEventListener('click', handleLogout);
    } else {
      els.headerAuth.innerHTML = `
        <button type="button" class="auth-pill-btn" id="btn-open-auth">Sign In</button>
      `;
      document.getElementById('btn-open-auth').addEventListener('click', () => {
        Audio.click();
        openAuthModal('login');
      });
    }
  }

  /* ---------- Timer & Notices ---------- */
  const RING_CIRCUMFERENCE = 2 * Math.PI * 19;

  function clearAutocorrectNotice(resetConfirm = false) {
    if (resetConfirm) {
      state.autocorrectConfirmed = '';
    }
    const bar = document.getElementById('suggest-bar');
    if (bar) {
      bar.hidden = true;
      bar.innerHTML = '';
    }
  }

  function showAutocorrectNotice(corrected) {
    const bar = document.getElementById('suggest-bar');
    const input = document.getElementById('answer-input');
    if (bar) {
      bar.innerHTML = `<div class="autocorrect-notice" role="status">Autocorrected to <strong>${escapeHtml(corrected)}</strong> — press <kbd class="suggest-kbd">ENTER</kbd> again to submit</div>`;
      bar.hidden = false;
    }
    if (input) {
      input.classList.remove('is-corrected', 'is-rejected');
      void input.offsetWidth;
      input.classList.add('is-corrected');
    }
  }

  function showRejectNotice(submittedText, message) {
    const bar = document.getElementById('suggest-bar');
    const input = document.getElementById('answer-input');
    if (bar) {
      const label = submittedText ? `<strong>“${escapeHtml(submittedText)}”</strong> — ` : '';
      bar.innerHTML = `<div class="reject-notice" role="status">${label}${escapeHtml(message || 'Not recognized — try another answer!')}</div>`;
      bar.hidden = false;
    }
    if (input) {
      input.classList.remove('is-corrected', 'is-rejected');
      void input.offsetWidth;
      input.classList.add('is-rejected');
    }
  }

  function stopTimer() {
    if (state.timer.rafId !== null) {
      cancelAnimationFrame(state.timer.rafId);
      state.timer.rafId = null;
    }
    state.timer.deadlineMs = 0;
    state.timer.durationMs = 0;
    state.timer.expired = false;
    state.timer.lastShownSec = null;
  }

  function startWallClockTimer(seconds) {
    stopTimer();
    const durationMs = Math.max(1000, Number(seconds) * 1000);
    state.timer.durationMs = durationMs;
    state.timer.deadlineMs = Date.now() + durationMs;
    state.timer.expired = false;

    const tick = () => {
      const remainingMs = Math.max(0, state.timer.deadlineMs - Date.now());
      const ratio = Math.max(0, Math.min(1, remainingMs / state.timer.durationMs));
      const shownSec = Math.ceil(remainingMs / 1000);
      const urgent = remainingMs <= 5000;

      const numEl = document.getElementById('sonar-num');
      const ringEl = document.getElementById('sonar-progress');
      const drainEl = document.getElementById('drain-fill');

      if (numEl && state.timer.lastShownSec !== shownSec) {
        numEl.textContent = String(shownSec);
        numEl.classList.toggle('is-urgent', urgent);
        state.timer.lastShownSec = shownSec;
      }
      if (ringEl) {
        ringEl.style.strokeDashoffset = String(RING_CIRCUMFERENCE * (1 - ratio));
        ringEl.classList.toggle('is-urgent', urgent);
      }
      if (drainEl) {
        drainEl.style.transform = `scaleX(${ratio})`;
        drainEl.classList.toggle('is-urgent', urgent);
      }

      if (remainingMs <= 0) {
        state.timer.rafId = null;
        if (!state.timer.expired && state.activeGame && !state.activeGame.verdict && !state.activeGame.launching) {
          state.timer.expired = true;
          handleSubmitAnswer(true);
        }
        return;
      }
      state.timer.rafId = requestAnimationFrame(tick);
    };

    state.timer.rafId = requestAnimationFrame(tick);
  }

  document.addEventListener('visibilitychange', () => {
    if (!document.hidden && state.activeGame && !state.activeGame.verdict && !state.activeGame.launching && state.timer.deadlineMs > 0) {
      if (state.timer.deadlineMs - Date.now() <= 0 && !state.timer.expired) {
        state.timer.expired = true;
        handleSubmitAnswer(true);
      }
    }
  });

  /* ---------- Auth Modal ---------- */
  function openAuthModal(tab = 'login') {
    state.authTab = tab;
    syncAuthTab();
    els.authError.hidden = true;
    els.authForm.reset();
    els.authModal.hidden = false;
    setTimeout(() => els.authUsername.focus(), 20);
  }

  function closeAuthModal() {
    els.authModal.hidden = true;
    els.authError.hidden = true;
  }

  function syncAuthTab() {
    const reg = state.authTab === 'register';
    els.tabLogin.classList.toggle('is-active', !reg);
    els.tabRegister.classList.toggle('is-active', reg);
    els.tabLogin.setAttribute('aria-selected', String(!reg));
    els.tabRegister.setAttribute('aria-selected', String(reg));
    els.authTitle.textContent = reg ? 'Create Account' : 'Sign In';
    els.authDisplayGroup.hidden = !reg;
    els.authSubmitBtn.textContent = reg ? 'Create Account' : 'Sign In';
    els.authPassword.setAttribute('autocomplete', reg ? 'new-password' : 'current-password');
  }

  async function handleAuthSubmit(e) {
    e.preventDefault();
    els.authError.hidden = true;
    els.authSubmitBtn.disabled = true;

    try {
      const data = state.authTab === 'register'
        ? await API.register(els.authUsername.value.trim(), els.authDisplayName.value.trim(), els.authPassword.value)
        : await API.login(els.authUsername.value.trim(), els.authPassword.value);

      state.player = data.player;
      renderHeaderAuth();
      closeAuthModal();
      Audio.ping();
      showToast(`Signed in as ${data.player.display_name}.`);
      await loadModes();
      handleRoute();
    } catch (err) {
      els.authError.textContent = err.message || 'Authentication failed.';
      els.authError.hidden = false;
    } finally {
      els.authSubmitBtn.disabled = false;
    }
  }

  async function handleLogout() {
    try {
      await API.logout();
      state.player = null;
      renderHeaderAuth();
      showToast('Signed out.');
      await loadModes();
      handleRoute();
    } catch (err) {
      showToast(err.message || 'Could not sign out.');
    }
  }

  async function loadModes() {
    const data = await API.getModes();
    state.modes = data.modes || [];
    state.difficulties = data.difficulties || [];
    state.questionsPerRound = data.questions_per_round || 5;
    if (state.modes.length > 0 && !state.modes.some((m) => m.slug === state.selectedModeSlug)) {
      state.selectedModeSlug = state.modes[0].slug;
    }
  }

  /* ---------- View: Home / Landing (#play) ---------- */
  function renderSurfaceView() {
    stopTimer();
    setDivingMode(false);
    updateHeaderNav('play');

    const selectedMode = state.modes.find((m) => m.slug === state.selectedModeSlug) || state.modes[0];
    const sample = HERO_SAMPLES[state.heroSampleIdx];
    const totalPrompts = state.modes
      .filter((m) => m.slug !== 'mixed')
      .reduce((s, m) => s + (m.question_count || 0), 0) || 40;
    const themedModeCount = state.modes.filter((m) => m.slug !== 'mixed').length || 5;

    if (!state.showSignalGuide) {
      Space.resetToSun();
      Space.setAu(0);
    }

    const diffButtons = state.difficulties.map((d) => `
      <button type="button" class="mini-diff ${d.key === state.selectedDifficulty ? 'is-active' : ''}" data-diff="${escapeHtml(d.key)}" aria-pressed="${d.key === state.selectedDifficulty}">
        ${escapeHtml(d.label)}
      </button>
    `).join('');

    const guideHtml = state.showSignalGuide
      ? `
        <div class="disclosure-panel">
          <p class="disclosure-copy">Every prompt launches from the <strong>Sun</strong>. Rarer answers carry your probe further — all the way to <strong>Pluto</strong>. Preview answers for “Name a country in Europe”:</p>
          <div class="sample-row">
            ${HERO_SAMPLES.map((item, idx) => `
              <button type="button" class="sample-btn ${idx === state.heroSampleIdx ? 'is-active' : ''}" data-sample-idx="${idx}">
                <span class="sample-ans">${escapeHtml(item.answer)}</span>
                <span class="sample-tier-mini tier-text-${item.tier}">${TIER_INFO[item.tier].short}</span>
              </button>
            `).join('')}
          </div>
          <div class="sample-readout">
            <span class="sample-readout-left">
              <span>${Icons.planet(TIER_INFO[sample.tier].planet, 34)}</span>
              <span>${escapeHtml(sample.answer)} · ${escapeHtml(sample.pct)} pick rate · <strong class="tier-text-${sample.tier}">${TIER_INFO[sample.tier].label}</strong></span>
            </span>
            <span class="sample-depth">${formatAu(sample.pts)} · +${sample.pts} pts</span>
          </div>
        </div>
      `
      : '';

    els.viewRoot.innerHTML = `
      <section class="surface-screen">
        <span class="hero-eyebrow">SUN → MERCURY → EARTH → SATURN → PLUTO</span>
        <h1 class="hero-title">OUTLIER</h1>
        <p class="hero-subtitle">Answer open-ended trivia with the rarest valid picks. Common answers stop at Mercury — true Outliers reach Pluto.</p>

        <div class="surface-stack">
          <div class="launch-card">
            <div class="launch-row">
              <div class="mode-chip">
                <span>${selectedMode ? Icons.emblem(selectedMode.icon_key) : ''}</span>
                <span class="mode-chip-name">${selectedMode ? escapeHtml(selectedMode.name) : 'Geography'}</span>
                <span class="mode-chip-count">${state.questionsPerRound}Q</span>
              </div>
              <div class="diff-segment" role="group" aria-label="Difficulty">
                ${diffButtons}
              </div>
            </div>

            <button type="button" class="btn-primary btn-block" id="btn-start-dive">
              <span>Start Mission</span>
              ${Icons.get('arrowRight', 16)}
            </button>
          </div>

          <div class="signal-disclosure">
            <button type="button" class="disclosure-toggle" id="btn-toggle-guide" aria-expanded="${state.showSignalGuide}">
              <span>${state.showSignalGuide ? '▾' : '▸'}</span>
              <span>HOW RARITY TRAJECTORIES WORK</span>
            </button>
            ${guideHtml}
          </div>

          <div class="surface-actions">
            <a href="#modes" class="btn-secondary">Browse Modes</a>
            <a href="#leaderboard" class="btn-secondary">Leaderboard</a>
          </div>

          <p class="surface-caption">
            ${themedModeCount} TOPIC MODES + MIXED ORBIT · ${totalPrompts} PROMPTS · 6 PLANETARY TIERS
          </p>
        </div>
      </section>
    `;

    document.getElementById('btn-toggle-guide').addEventListener('click', () => {
      Audio.click();
      state.showSignalGuide = !state.showSignalGuide;
      if (state.showSignalGuide) {
        const item = HERO_SAMPLES[state.heroSampleIdx];
        Space.launchToTier(item.tier, 2.7, false);
        Space.setAu(toAu(item.pts));
      } else {
        Space.resetToSun();
        Space.setAu(0);
      }
      renderSurfaceView();
    });

    els.viewRoot.querySelectorAll('[data-sample-idx]').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.heroSampleIdx = Number(btn.getAttribute('data-sample-idx'));
        const item = HERO_SAMPLES[state.heroSampleIdx];
        Audio.launch(item.tier, 2.7);
        Space.launchToTier(item.tier, 2.7, false);
        Space.setAu(toAu(item.pts));
        renderSurfaceView();
      });
    });

    els.viewRoot.querySelectorAll('[data-diff]').forEach((btn) => {
      btn.addEventListener('click', () => {
        Audio.click();
        state.selectedDifficulty = btn.getAttribute('data-diff');
        renderSurfaceView();
      });
    });

    document.getElementById('btn-start-dive').addEventListener('click', startSelectedDive);
  }

  /* ---------- View: Modes Picker (#modes) ---------- */
  function renderModesView() {
    stopTimer();
    setDivingMode(false);
    updateHeaderNav('modes');
    Space.resetToSun();

    const diffPills = state.difficulties.map((d) => `
      <button type="button" class="diff-pill ${d.key === state.selectedDifficulty ? 'is-active' : ''}" data-diff="${escapeHtml(d.key)}" aria-pressed="${d.key === state.selectedDifficulty}">
        <span>${escapeHtml(d.label)}</span>
        <strong>${escapeHtml(d.time_limit_sec)}s · ${escapeHtml(d.multiplier)}x</strong>
      </button>
    `).join('');

    const mixedMode = state.modes.find((m) => m.slug === 'mixed');
    const themedModes = state.modes.filter((m) => m.slug !== 'mixed');

    const featuredHtml = mixedMode
      ? `
        <button type="button" class="pack-card pack-card--featured ${mixedMode.slug === state.selectedModeSlug ? 'is-selected' : ''}" data-pick-mode="mixed">
          <span class="pack-emblem">${Icons.emblem(mixedMode.icon_key)}</span>
          <span class="pack-featured-copy">
            <span class="pack-name">${escapeHtml(mixedMode.name)} <span class="pack-featured-badge">ALL TOPICS</span></span>
            <span class="pack-desc">${escapeHtml(mixedMode.description)}</span>
          </span>
          <span class="pack-featured-meta">
            <span>${mixedMode.best_score !== null ? `BEST ${formatAu(mixedMode.best_score)}` : `${mixedMode.question_count} PROMPTS`}</span>
            <strong>${mixedMode.slug === state.selectedModeSlug ? 'SELECTED →' : 'LAUNCH →'}</strong>
          </span>
        </button>
      `
      : '';

    const cards = themedModes.map((m) => {
      const selected = m.slug === state.selectedModeSlug;
      const metaRight = m.best_score !== null ? `BEST ${formatAu(m.best_score)}` : `${m.question_count} PROMPTS`;
      return `
        <button type="button" class="pack-card ${selected ? 'is-selected' : ''}" data-pick-mode="${escapeHtml(m.slug)}">
          <span class="pack-emblem">${Icons.emblem(m.icon_key)}</span>
          <span class="pack-name">${escapeHtml(m.name)}</span>
          <span class="pack-desc">${escapeHtml(m.description)}</span>
          <span class="pack-meta">
            <span>${selected ? 'SELECTED' : 'LAUNCH MISSION'}</span>
            <span>${escapeHtml(metaRight)}</span>
          </span>
        </button>
      `;
    }).join('');

    els.viewRoot.innerHTML = `
      <section class="panel-screen">
        <div class="panel-head-centered">
          <h1 class="panel-title">Choose a Mission</h1>
          <p class="panel-lead">Shuffle all 40 prompts in Mixed mode, or focus on one topic bank below.</p>
        </div>

        <div class="difficulty-strip" role="group" aria-label="Difficulty">
          ${diffPills}
        </div>

        ${featuredHtml}
        <div class="pack-grid">${cards}</div>
      </section>
    `;

    els.viewRoot.querySelectorAll('[data-diff]').forEach((btn) => {
      btn.addEventListener('click', () => {
        Audio.click();
        state.selectedDifficulty = btn.getAttribute('data-diff');
        renderModesView();
      });
    });

    els.viewRoot.querySelectorAll('[data-pick-mode]').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.selectedModeSlug = btn.getAttribute('data-pick-mode');
        startSelectedDive();
      });
    });
  }

  /* ---------- Start Game ---------- */
  async function startSelectedDive() {
    const startBtn = document.getElementById('btn-start-dive');
    if (startBtn) startBtn.disabled = true;

    try {
      Audio.start();
      const data = await API.startGame(state.selectedModeSlug, state.selectedDifficulty);
      state.activeGame = {
        sessionToken: data.session_token,
        mode: data.mode,
        difficulty: data.difficulty,
        rules: data.rules,
        totalQuestions: data.total_questions,
        totalScore: 0,
        question: data.question,
        verdict: null,
        launching: false,
        launchTargetLabel: '',
        history: [],
      };
      Space.resetToSun();
      Space.setAu(0);
      location.hash = '#game';
      renderGameView();
    } catch (err) {
      showToast(err.message || 'Could not start mission.');
      if (startBtn) startBtn.disabled = false;
    }
  }

  /* ---------- View: Active Mission (#game) ---------- */
  function renderGameView() {
    if (!state.activeGame) {
      location.hash = '#play';
      return;
    }

    setDivingMode(true);
    updateHeaderNav('play');
    const g = state.activeGame;
    setLaunchingMode(Boolean(g.launching));
    const q = g.question;
    const v = g.verdict;

    let dotsHtml = '';
    for (let i = 1; i <= g.totalQuestions; i++) {
      let cls = 'sig-dot';
      const past = g.history[i - 1];
      if (past) {
        cls += past.status === 'valid' ? ` is-${past.rarity_tier || 'plankton'}` : ' is-miss';
      } else if (i === q.number) {
        cls += ' is-current';
      }
      dotsHtml += `<span class="${cls}"></span>`;
    }

    let centerHtml = '';
    if (g.launching) {
      centerHtml = '';
    } else if (!v) {
      centerHtml = `
        <div class="question-card" id="question-card">
          <div class="question-mode-tag">${escapeHtml(g.mode.name.toUpperCase())}</div>
          <h1 class="question-prompt">${escapeHtml(q.prompt)}</h1>
          ${q.hint ? `<p class="question-hint">Hint: ${escapeHtml(q.hint)}</p>` : ''}
        </div>
      `;
    } else {
      const isValid = v.status === 'valid';
      const tier = isValid ? (v.rarity_tier || 'plankton') : 'miss';
      const tierMeta = isValid
        ? (TIER_INFO[tier] || TIER_INFO.plankton)
        : {
            label: v.status === 'timeout' ? 'SIGNAL LOST' : 'MISSED',
            note: v.status === 'timeout'
              ? 'Time ran out'
              : 'Not in archive',
            planet: 'miss',
          };

      const answerText = isValid
        ? escapeHtml(v.matched_answer)
        : (v.status === 'timeout' ? 'No transmission' : escapeHtml(v.submitted_text || 'No signal'));

      const metaNote = (isValid && v.popularity_pct !== null)
        ? `${Number(v.popularity_pct).toFixed(1)}% picked`
        : (!isValid ? tierMeta.note : '');

      const flags = [];
      if (isValid && v.typo_corrected) flags.push('Typo forgiven');
      if (isValid && v.common_halved) flags.push('Halved on hard');
      const flagNote = flags.join(', ');
      const aiBadgeHtml = (isValid && v.ai_evaluated)
        ? `<span class="ai-badge" title="Verified and scored by Groq AI">AI VERIFIED</span>`
        : '';
      const tierLineHtml = isValid && tierMeta.note
        ? `<p class="verdict-tier-note">${escapeHtml(tierMeta.note)}</p>`
        : '';
      const answerNoteText = (isValid && v.ai_evaluated && v.ai_reason)
        ? v.ai_reason
        : (isValid ? `Answered in ${formatSeconds(v.time_taken_ms)} · +${formatAu(v.points_awarded)}` : '');
      const answerNoteHtml = answerNoteText
        ? `<p class="verdict-ai-reason">${escapeHtml(answerNoteText)}</p>`
        : '';

      const rareChipsHtml = (v.rare_examples && v.rare_examples.length > 0)
        ? `
          <div class="verdict-rare-wrap">
            <span class="verdict-rare-label">OUTLIER PICKS</span>
            <div class="rare-chips">
              ${v.rare_examples.map((ex) => `
                <span class="rare-chip">${escapeHtml(ex.answer)}<em>${formatAu(ex.rarity_score)}</em></span>
              `).join('')}
            </div>
          </div>
        `
        : '';

      centerHtml = `
        <div class="verdict-card" role="status">
          <div class="verdict-head">
            <span class="verdict-planet" aria-hidden="true">${Icons.planet(tierMeta.planet, 36)}</span>
            <div class="verdict-tier-title tier-${tier}">${tierMeta.label}</div>
          </div>
          ${tierLineHtml}
          <div class="verdict-quote">${answerText}${aiBadgeHtml}</div>
          ${answerNoteHtml}
          <div class="verdict-meta">
            <span class="verdict-pts">${isValid ? `+${v.points_awarded}` : '0'} PTS</span>
            ${metaNote ? `<span class="verdict-sep" aria-hidden="true"></span><span class="verdict-stat">${metaNote}</span>` : ''}
          </div>
          ${flagNote ? `<div class="verdict-flag">${flagNote}</div>` : ''}
          ${rareChipsHtml}
        </div>
      `;
    }

    const dockHtml = g.launching
      ? `
        <button type="button" class="flight-banner" id="btn-skip-launch" role="status">
          <span class="flight-banner-dot" aria-hidden="true"></span>
          <span>LAUNCHING FROM SUN → ${escapeHtml(g.launchTargetLabel)}</span>
          <span class="flight-skip-hint">SKIP</span>
        </button>
      `
      : !v
        ? `
          <div class="suggest-bar" id="suggest-bar" aria-live="polite" hidden></div>
          <form class="transmission-form" id="answer-form" autocomplete="off">
            <div class="sonar-timer" aria-label="Time remaining">
              <svg viewBox="0 0 44 44" aria-hidden="true">
                <circle class="sonar-track" cx="22" cy="22" r="19"></circle>
                <circle class="sonar-progress" id="sonar-progress" cx="22" cy="22" r="19" stroke-dasharray="${RING_CIRCUMFERENCE.toFixed(2)}" stroke-dashoffset="0"></circle>
              </svg>
              <span class="sonar-num" id="sonar-num">${q.time_limit_sec}</span>
            </div>
            <div class="input-wrap">
              <label for="answer-input" class="sr-only">Your answer</label>
              <input id="answer-input" class="transmission-input" type="text" maxlength="120" placeholder="Type an answer..." enterkeyhint="send" spellcheck="false" autocomplete="off">
              <div class="drain-bar"><div class="drain-fill" id="drain-fill"></div></div>
            </div>
            <button type="submit" class="btn-primary" id="btn-submit-answer">Submit</button>
          </form>
          <div class="dive-aux-row">
            <span>${escapeHtml(g.rules.label)} · ${escapeHtml(g.rules.multiplier)}x · Wrong answers let you keep trying until time runs out</span>
            <button type="button" class="aux-link" id="btn-quit-dive">Exit</button>
          </div>
        `
        : `
          <button type="button" class="btn-primary" id="btn-next-signal">
            <span>${v.is_complete ? 'View Mission Summary' : 'Next Prompt'}</span>
            ${Icons.get('arrowRight', 16)}
          </button>
        `;

    els.viewRoot.innerHTML = `
      <section class="dive-screen">
        <div class="dive-hud">
          <div class="hud-pill hud-pill--au">
            <span class="hud-dot" aria-hidden="true"></span>
            <span id="hud-au-val">${formatAu(g.totalScore)}</span>
          </div>
          <div class="hud-progress-pill">
            <div class="signal-dots" aria-hidden="true">${dotsHtml}</div>
            <span class="signal-counter">${q.number} / ${g.totalQuestions}</span>
          </div>
          <div class="hud-pill hud-pill--score">
            <span>${g.totalScore} PTS</span>
          </div>
        </div>

        <div class="dive-center">${centerHtml}</div>

        <div class="dive-dock">${dockHtml}</div>
      </section>
    `;

    if (g.launching) {
      const skipBtn = document.getElementById('btn-skip-launch');
      if (skipBtn && typeof g.finishLaunch === 'function') {
        skipBtn.addEventListener('click', g.finishLaunch);
      }
      return;
    }

    if (!v) {
      state.autocorrectConfirmed = '';
      const form = document.getElementById('answer-form');
      const input = document.getElementById('answer-input');
      input.addEventListener('input', () => {
        if (input.value.trim().toLowerCase() !== state.autocorrectConfirmed) {
          clearAutocorrectNotice(true);
          input.classList.remove('is-corrected', 'is-rejected');
        }
      });
      form.addEventListener('submit', (e) => {
        e.preventDefault();
        handleSubmitAnswer(false);
      });
      document.getElementById('btn-quit-dive').addEventListener('click', () => {
        clearAutocorrectNotice(true);
        stopTimer();
        state.activeGame = null;
        Space.resetToSun();
        location.hash = '#play';
      });
      setTimeout(() => input.focus(), 20);
      startWallClockTimer(q.time_limit_sec);
    } else {
      clearAutocorrectNotice(true);
      const nextBtn = document.getElementById('btn-next-signal');
      nextBtn.addEventListener('click', handleAdvanceSignal);
      setTimeout(() => nextBtn.focus(), 20);
    }
  }

  async function handleSubmitAnswer(timedOut = false) {
    if (!state.activeGame || state.activeGame.verdict || state.activeGame.launching || state.submitting) return;

    const input = document.getElementById('answer-input');
    const submitBtn = document.getElementById('btn-submit-answer');
    const answerText = input ? input.value.trim() : '';

    if (!timedOut && answerText === '') {
      if (input) input.focus();
      showToast('Type an answer first.');
      return;
    }

    state.submitting = true;

    // Two-step Enter autocorrect (zero spoilers while typing)
    const answerLower = answerText.toLowerCase();
    if (!timedOut && answerText.length >= 4 && answerLower !== state.autocorrectConfirmed) {
      let topCorrection = null;
      if (submitBtn) submitBtn.disabled = true;
      try {
        const check = await API.suggestAnswers(state.activeGame.sessionToken, answerText);
        const list = Array.isArray(check.suggestions) ? check.suggestions : [];
        topCorrection = list[0] || null;
      } catch {
        topCorrection = null;
      }

      if (
        !state.timer.expired
        && state.activeGame
        && !state.activeGame.verdict
        && topCorrection
        && topCorrection.trim().toLowerCase() !== answerLower
      ) {
        const corrected = topCorrection.trim();
        if (input) {
          input.value = corrected;
          input.disabled = false;
          input.focus();
        }
        if (submitBtn) submitBtn.disabled = false;
        state.autocorrectConfirmed = corrected.toLowerCase();
        Audio.click();
        showAutocorrectNotice(corrected);
        announce(`Autocorrected to ${corrected}. Press Enter again to submit.`);
        state.submitting = false;
        return;
      }

      if (state.timer.expired && state.activeGame && !state.activeGame.verdict) {
        state.submitting = false;
        setTimeout(() => handleSubmitAnswer(true), 0);
        return;
      }

      if (submitBtn) submitBtn.disabled = false;
    }

    clearAutocorrectNotice(true);
    if (timedOut) {
      stopTimer();
      if (input) input.disabled = true;
    }
    if (submitBtn) submitBtn.disabled = true;

    try {
      const res = await API.submitAnswer(state.activeGame.sessionToken, answerText, timedOut);

      // Invalid or duplicate answer while time remains: keep prompt & timer alive.
      if (res.retry) {
        if (state.timer.expired && state.activeGame && !state.activeGame.verdict) {
          setTimeout(() => handleSubmitAnswer(true), 0);
          return;
        }
        state.autocorrectConfirmed = '';
        if (input) {
          input.disabled = false;
          input.value = '';
          input.focus();
        }
        if (submitBtn) submitBtn.disabled = false;
        Audio.verdict(res.status, null);
        showRejectNotice(res.submitted_text || answerText, res.message);
        announce(res.message || 'Not recognized. Try another answer.');
        return;
      }

      stopTimer();
      if (input) input.disabled = true;

      state.activeGame.totalScore = res.total_score;
      state.activeGame.history.push({ status: res.status, rarity_tier: res.rarity_tier });

      if (res.status === 'valid') {
        const tierKey = res.rarity_tier || 'plankton';
        const planetLabel = TIER_INFO[tierKey] ? TIER_INFO[tierKey].short : 'ORBIT';

        // Play the zoomed-in cinematic Sun -> Planet rocket launch with fiery blast!
        const currentToken = state.activeGame.sessionToken;
        let finished = false;
        const finishLaunch = () => {
          if (finished) return;
          finished = true;
          clearTimeout(launchTimer);
          Space.finishLaunchNow();
          setLaunchingMode(false);
          if (!state.activeGame || state.activeGame.sessionToken !== currentToken) return;
          state.activeGame.launching = false;
          state.activeGame.finishLaunch = null;
          state.activeGame.verdict = res;
          Audio.verdict('valid', tierKey);
          announce(`${planetLabel}. Plus ${res.points_awarded} points.`);
          renderGameView();
        };

        state.activeGame.launching = true;
        state.activeGame.launchTargetLabel = planetLabel;
        state.activeGame.finishLaunch = finishLaunch;
        Space.setAu(toAu(res.total_score));
        Space.launchToTier(tierKey, LAUNCH_DURATION_MS / 1000, true);
        Audio.launch(tierKey, LAUNCH_DURATION_MS / 1000);
        renderGameView();

        const launchTimer = setTimeout(finishLaunch, LAUNCH_DURATION_MS);
      } else {
        Space.launchToTier(null);
        Audio.verdict(res.status, null);
        state.activeGame.verdict = res;
        announce(`Zero points. ${res.status}.`);
        renderGameView();
      }
    } catch (err) {
      showToast(err.message || 'Submission failed.');
      if (input) input.disabled = false;
      if (submitBtn) submitBtn.disabled = false;
    } finally {
      state.submitting = false;
    }
  }

  async function handleAdvanceSignal() {
    if (!state.activeGame || !state.activeGame.verdict) return;
    Audio.click();
    const token = state.activeGame.sessionToken;

    if (state.activeGame.verdict.is_complete) {
      state.justCompletedToken = token;
      state.activeGame = null;
      location.hash = `#results/${token}`;
      return;
    }

    const nextBtn = document.getElementById('btn-next-signal');
    if (nextBtn) nextBtn.disabled = true;

    try {
      const data = await API.nextQuestion(token);
      state.activeGame.question = data.question;
      state.activeGame.totalScore = data.total_score;
      state.activeGame.verdict = null;
      state.activeGame.launching = false;
      Space.resetToSun();
      renderGameView();
    } catch (err) {
      showToast(err.message || 'Could not load next prompt.');
      if (nextBtn) nextBtn.disabled = false;
    }
  }

  /* ---------- View: Mission Summary (#results/:token) ---------- */
  async function renderResultsView(token) {
    stopTimer();
    setDivingMode(false);
    updateHeaderNav('results');
    els.viewRoot.innerHTML = `<div class="panel-screen"><div class="loading-box">Loading mission summary...</div></div>`;

    try {
      const data = await API.getSummary(token);
      Space.setAu(toAu(data.total_score));

      // Launch ship to the furthest planet reached in this round
      let bestTierIdx = -1;
      for (const row of data.breakdown) {
        if (row.status === 'valid' && row.rarity_tier) {
          const idx = VALID_TIERS.indexOf(row.rarity_tier);
          if (idx > bestTierIdx) bestTierIdx = idx;
        }
      }
      const showSummaryCard = () => {
        setLaunchingMode(false);
        setDivingMode(false);

        const guestCallout = data.is_guest && !state.player
          ? `
            <div class="guest-note">
              <span>Played as guest. Sign in to save missions and appear on the leaderboard.</span>
              <button type="button" class="btn-secondary" id="results-signin">Sign In</button>
            </div>
          `
          : '';

        const rows = data.breakdown.map((row) => {
          const isValid = row.status === 'valid';
          const tier = isValid ? (row.rarity_tier || 'plankton') : 'miss';
          const tagLabel = isValid
            ? (TIER_INFO[tier]?.short || 'VALID')
            : row.status.toUpperCase();
          const ansText = isValid ? escapeHtml(row.matched_answer) : escapeHtml(row.submitted_text || 'no answer');
          const rarest = (row.rarest_examples && row.rarest_examples.length > 0)
            ? `Outlier picks: ${row.rarest_examples.map((ex) => `${escapeHtml(ex.answer)} (${formatAu(ex.rarity_score)})`).join(', ')}`
            : '';

          return `
            <article class="breakdown-row">
              <div class="breakdown-num">0${row.question_number}</div>
              <div>
                <p class="breakdown-prompt">${escapeHtml(row.prompt)}</p>
                ${rarest ? `<p class="breakdown-rarest">${rarest}</p>` : ''}
              </div>
              <div>
                <div class="breakdown-ans">
                  <span>${ansText}</span>
                  <span class="tier-tag tier-${tier}">${tagLabel}</span>
                  ${isValid && row.ai_evaluated ? `<span class="ai-badge ai-badge--sm" title="${escapeHtml(row.ai_reason || 'Verified by Groq AI')}">AI</span>` : ''}
                </div>
                ${isValid ? renderMeterTicks(row.base_rarity_score, tier) : `<span class="breakdown-rarest">${formatSeconds(row.time_taken_ms)}</span>`}
              </div>
              <div class="breakdown-pts">+${row.points_awarded}<small>+${formatAu(row.points_awarded)}</small></div>
            </article>
          `;
        }).join('');

        els.viewRoot.innerHTML = `
          <section class="panel-screen">
            <div class="terminal-card">
              <div class="results-banner">
                <div>
                  ${data.is_personal_best ? `<span class="pb-badge">NEW PERSONAL BEST</span>` : ''}
                  <div class="results-depth">${formatAu(data.total_score)}</div>
                  <p class="results-sub">${escapeHtml(data.mode.name)} · ${escapeHtml(data.difficulty_label)} (${escapeHtml(data.multiplier)}x) · ${escapeHtml(data.player_name)}</p>
                </div>
                <dl class="results-kpis">
                  <div><dt>SCORE</dt><dd>${data.total_score}</dd></div>
                  <div><dt>VALID</dt><dd>${data.valid_count}/${data.total_questions}</dd></div>
                  <div><dt>PLUTO HITS</dt><dd>${data.outlier_count}</dd></div>
                </dl>
              </div>

              ${guestCallout}

              <div class="breakdown-list">${rows}</div>

              <div class="results-actions">
                <button type="button" class="btn-primary" id="btn-dive-again">Play Again</button>
                <a href="#modes" class="btn-secondary">Modes</a>
                <a href="#leaderboard" class="btn-secondary">Leaderboard</a>
              </div>
            </div>
          </section>
        `;

        const si = document.getElementById('results-signin');
        if (si) si.addEventListener('click', () => openAuthModal('register'));

        document.getElementById('btn-dive-again').addEventListener('click', () => {
          state.selectedModeSlug = data.mode.slug;
          state.selectedDifficulty = data.difficulty;
          startSelectedDive();
        });
      };

      const isFreshFinish = state.justCompletedToken === token;
      state.justCompletedToken = null;

      if (bestTierIdx >= 0 && isFreshFinish) {
        const bestTier = VALID_TIERS[bestTierIdx];
        const planetLabel = TIER_INFO[bestTier] ? TIER_INFO[bestTier].short : 'ORBIT';
        let done = false;
        const finishFinal = () => {
          if (done) return;
          done = true;
          clearTimeout(finalTimer);
          Space.finishLaunchNow();
          if ((location.hash || '') !== `#results/${token}`) {
            setLaunchingMode(false);
            return;
          }
          showSummaryCard();
        };

        setDivingMode(true);
        setLaunchingMode(true);
        els.viewRoot.innerHTML = `
          <section class="dive-screen">
            <div class="final-summary-intro" role="status">
              <span class="final-summary-eyebrow">MISSION COMPLETE · FINAL SUMMARY</span>
              <h1 class="final-summary-headline">${formatAu(data.total_score)} · ${data.total_score} PTS</h1>
              <p class="final-summary-sub">Furthest planet reached: <strong class="tier-text-${bestTier}">${escapeHtml(planetLabel)}</strong> (${data.valid_count}/${data.total_questions} valid) — launching final summary flight...</p>
            </div>
            <div class="dive-center"></div>
            <div class="dive-dock">
              <button type="button" class="flight-banner" id="btn-skip-final">
                <span class="flight-banner-dot" aria-hidden="true"></span>
                <span>FINAL FLIGHT → ${escapeHtml(planetLabel)}</span>
                <span class="flight-skip-hint">VIEW BREAKDOWN</span>
              </button>
            </div>
          </section>
        `;
        const skipBtn = document.getElementById('btn-skip-final');
        if (skipBtn) skipBtn.addEventListener('click', finishFinal);

        Space.launchToTier(bestTier, LAUNCH_DURATION_MS / 1000, true);
        Audio.launch(bestTier, LAUNCH_DURATION_MS / 1000);
        const finalTimer = setTimeout(finishFinal, LAUNCH_DURATION_MS);
      } else {
        if (bestTierIdx >= 0) {
          Space.launchToTier(VALID_TIERS[bestTierIdx], 2.5, false);
        } else {
          Space.resetToSun();
        }
        showSummaryCard();
      }
    } catch (err) {
      els.viewRoot.innerHTML = `
        <section class="panel-screen">
          <div class="empty-card">
            <h3>Mission Summary Unavailable</h3>
            <p>${escapeHtml(err.message || 'Could not load this round summary.')}</p>
            <a href="#play" class="btn-secondary">Return Home</a>
          </div>
        </section>
      `;
    }
  }

  /* ---------- View: Leaderboard (#leaderboard) ---------- */
  async function renderLeaderboardView() {
    stopTimer();
    setDivingMode(false);
    updateHeaderNav('leaderboard');
    Space.resetToSun();

    const tabs = [
      { slug: 'all', name: 'All Modes' },
      ...state.modes.map((m) => ({ slug: m.slug, name: m.name })),
    ].map((t) => `
      <button type="button" role="tab" aria-selected="${t.slug === state.leaderboardMode}" class="filter-tab ${t.slug === state.leaderboardMode ? 'is-active' : ''}" data-lb="${escapeHtml(t.slug)}">${escapeHtml(t.name)}</button>
    `).join('');

    els.viewRoot.innerHTML = `
      <section class="panel-screen">
        <div class="panel-head-centered">
          <h1 class="panel-title">Leaderboard</h1>
          <p class="panel-lead">Furthest completed missions by registered players across all modes.</p>
        </div>

        <div class="filter-tabs" role="tablist" aria-label="Filter by mode">${tabs}</div>
        <div id="lb-slot"><div class="loading-box">Loading rankings...</div></div>
      </section>
    `;

    els.viewRoot.querySelectorAll('[data-lb]').forEach((btn) => {
      btn.addEventListener('click', () => {
        Audio.click();
        state.leaderboardMode = btn.getAttribute('data-lb');
        renderLeaderboardView();
      });
    });

    try {
      const data = await API.getLeaderboard(state.leaderboardMode);
      const slot = document.getElementById('lb-slot');
      if (!slot) return;

      if (!data.entries || data.entries.length === 0) {
        slot.innerHTML = `
          <div class="empty-card">
            <h3>No Recorded Missions</h3>
            <p>Sign in and complete a mission in this mode to claim the top rank.</p>
            <a href="#play" class="btn-primary">Start Mission</a>
          </div>
        `;
        return;
      }

      const rows = data.entries.map((e) => `
        <tr class="is-clickable" data-round-token="${escapeHtml(e.session_token)}">
          <td><span class="rank-num ${e.rank <= 3 ? 'is-top' : ''}">#${e.rank}</span></td>
          <td><strong>${escapeHtml(e.display_name)}</strong></td>
          <td>${escapeHtml(e.mode_name)}</td>
          <td>${escapeHtml(e.difficulty.toUpperCase())}</td>
          <td class="score-cell">${formatAu(e.total_score)}</td>
          <td class="tabular">${e.total_score}</td>
          <td class="tabular">${e.outlier_count}</td>
          <td class="tabular">${formatSeconds(e.total_time_ms)}</td>
        </tr>
      `).join('');

      slot.innerHTML = `
        <div class="table-wrap">
          <table class="data-table">
            <thead>
              <tr>
                <th>RANK</th>
                <th>PLAYER</th>
                <th>MODE</th>
                <th>DIFF</th>
                <th>DISTANCE</th>
                <th>SCORE</th>
                <th>PLUTO</th>
                <th>TIME</th>
              </tr>
            </thead>
            <tbody>${rows}</tbody>
          </table>
        </div>
      `;

      slot.querySelectorAll('[data-round-token]').forEach((row) => {
        row.addEventListener('click', () => {
          location.hash = `#results/${row.getAttribute('data-round-token')}`;
        });
      });
    } catch (err) {
      const slot = document.getElementById('lb-slot');
      if (slot) slot.innerHTML = `<div class="error-banner">${escapeHtml(err.message)}</div>`;
    }
  }

  /* ---------- View: Profile (#profile) ---------- */
  async function renderProfileView() {
    stopTimer();
    setDivingMode(false);
    updateHeaderNav('profile');
    Space.resetToSun();

    if (!state.player) {
      els.viewRoot.innerHTML = `
        <section class="panel-screen">
          <div class="panel-head-centered">
            <h1 class="panel-title">Mission Log</h1>
            <p class="panel-lead">Save your mission history, best distances, and Pluto outliers.</p>
          </div>
          <div class="empty-card">
            <h3>Not Signed In</h3>
            <p>Sign in or create an account to record your stats. Guest play is always available.</p>
            <button type="button" class="btn-primary" id="profile-signin">Sign In</button>
          </div>
        </section>
      `;
      document.getElementById('profile-signin').addEventListener('click', () => openAuthModal('login'));
      return;
    }

    els.viewRoot.innerHTML = `<div class="panel-screen"><div class="loading-box">Loading mission log...</div></div>`;

    try {
      const data = await API.getProfile();
      const s = data.stats;

      const modeRows = data.by_mode.map((m) => `
        <tr>
          <td><strong>${escapeHtml(m.name)}</strong></td>
          <td class="tabular">${m.rounds_played}</td>
          <td class="score-cell">${formatAu(m.best_score)}</td>
          <td class="tabular">${m.avg_score} pts</td>
          <td class="tabular">${m.outliers_found}</td>
        </tr>
      `).join('');

      const histRows = data.recent_rounds.length > 0
        ? data.recent_rounds.map((r) => `
            <tr class="is-clickable" data-round-token="${escapeHtml(r.session_token)}">
              <td><strong>${escapeHtml(r.mode_name)}</strong></td>
              <td>${escapeHtml(r.difficulty.toUpperCase())}</td>
              <td class="score-cell">${formatAu(r.total_score)}</td>
              <td class="tabular">${r.total_score}</td>
              <td class="tabular">${r.valid_count}/${r.total_questions}</td>
              <td>${escapeHtml(formatDate(r.completed_at))}</td>
            </tr>
          `).join('')
        : `<tr><td colspan="6">No missions recorded yet.</td></tr>`;

      els.viewRoot.innerHTML = `
        <section class="panel-screen">
          <div class="panel-head-centered">
            <h1 class="panel-title">${escapeHtml(data.player.display_name)}</h1>
            <p class="panel-lead">@${escapeHtml(data.player.username)} · Member since ${escapeHtml(formatDate(data.player.created_at))}</p>
          </div>

          <dl class="stats-grid">
            <div class="stat-card"><dt>MISSIONS</dt><dd>${s.games_played}</dd></div>
            <div class="stat-card is-accent"><dt>MAX DISTANCE</dt><dd>${formatAu(s.best_score)}</dd></div>
            <div class="stat-card"><dt>ACCURACY</dt><dd>${s.accuracy_pct}%</dd></div>
            <div class="stat-card"><dt>PLUTO HITS</dt><dd>${s.outliers_found}</dd></div>
          </dl>

          <h2 class="section-heading">BY MODE</h2>
          <div class="table-wrap">
            <table class="data-table">
              <thead><tr><th>MODE</th><th>MISSIONS</th><th>BEST DIST</th><th>AVG</th><th>PLUTO</th></tr></thead>
              <tbody>${modeRows}</tbody>
            </table>
          </div>

          <h2 class="section-heading">RECENT MISSIONS</h2>
          <div class="table-wrap">
            <table class="data-table">
              <thead><tr><th>MODE</th><th>DIFF</th><th>DISTANCE</th><th>SCORE</th><th>VALID</th><th>DATE</th></tr></thead>
              <tbody>${histRows}</tbody>
            </table>
          </div>
        </section>
      `;

      els.viewRoot.querySelectorAll('[data-round-token]').forEach((row) => {
        row.addEventListener('click', () => {
          location.hash = `#results/${row.getAttribute('data-round-token')}`;
        });
      });
    } catch (err) {
      els.viewRoot.innerHTML = `<section class="panel-screen"><div class="error-banner">${escapeHtml(err.message)}</div></section>`;
    }
  }

  /* ---------- Router & Boot ---------- */
  function handleRoute() {
    setLaunchingMode(false);
    const raw = (location.hash || '#play').slice(1);
    if (raw.startsWith('results/')) {
      const token = raw.slice('results/'.length).trim();
      if (token) {
        renderResultsView(token);
        window.scrollTo(0, 0);
        return;
      }
    }
    if (raw === 'game') {
      if (state.activeGame) renderGameView();
      else location.hash = '#play';
      window.scrollTo(0, 0);
      return;
    }
    if (raw === 'modes') {
      renderModesView();
      window.scrollTo(0, 0);
      return;
    }
    if (raw === 'leaderboard') {
      renderLeaderboardView();
      window.scrollTo(0, 0);
      return;
    }
    if (raw === 'profile') {
      renderProfileView();
      window.scrollTo(0, 0);
      return;
    }
    renderSurfaceView();
  }

  async function init() {
    document.getElementById('nav-ico-play').innerHTML = Icons.get('orbit', 15);
    document.getElementById('nav-ico-modes').innerHTML = Icons.get('modes', 15);
    document.getElementById('nav-ico-lb').innerHTML = Icons.get('trophy', 15);
    document.getElementById('nav-ico-log').innerHTML = Icons.get('log', 15);
    els.btnCloseAuth.innerHTML = Icons.get('x', 16);

    let savedTheme = 'dark';
    try {
      savedTheme = localStorage.getItem('outlier_theme') || 'dark';
    } catch {}
    applyTheme(savedTheme);

    els.themeBtn.addEventListener('click', () => {
      Audio.click();
      applyTheme(state.theme === 'dark' ? 'light' : 'dark');
    });

    syncMuteIcon();
    els.muteBtn.addEventListener('click', () => {
      Audio.toggleMute();
      syncMuteIcon();
    });

    els.btnCloseAuth.addEventListener('click', closeAuthModal);
    els.authModal.addEventListener('click', (e) => {
      if (e.target === els.authModal) closeAuthModal();
    });
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && !els.authModal.hidden) closeAuthModal();
    });

    els.tabLogin.addEventListener('click', () => {
      state.authTab = 'login';
      syncAuthTab();
    });
    els.tabRegister.addEventListener('click', () => {
      state.authTab = 'register';
      syncAuthTab();
    });
    els.authForm.addEventListener('submit', handleAuthSubmit);

    Space.init();
    Space.onAuChange((au) => {
      const auEl = document.getElementById('hud-au-val');
      if (auEl) {
        auEl.textContent = `${au.toFixed(1)} AU`;
      }
    });

    try {
      const [authRes] = await Promise.all([API.getSession(), loadModes()]);
      state.player = authRes.player || null;
      renderHeaderAuth();
    } catch (err) {
      els.viewRoot.innerHTML = `
        <section class="panel-screen">
          <div class="error-banner">
            Backend unreachable: ${escapeHtml(err.message)}. Ensure MySQL and PHP are running.
          </div>
        </section>
      `;
      return;
    }

    window.addEventListener('hashchange', handleRoute);
    handleRoute();
  }

  init();
})();
