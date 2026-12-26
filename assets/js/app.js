/* Outlier — Krillion Deep-Sea UI Controller (keeps 100% existing PHP/MySQL API). */
(function () {
  'use strict';

  const Icons = window.OutlierIcons;
  const API = window.OutlierAPI;
  const Sea = window.OutlierSea;
  const Audio = window.OutlierAudio;

  const METERS_PER_POINT = 10;

  const TIER_INFO = {
    plankton: { label: 'PLANKTON', note: 'Still splashing near the surface.', creature: 'plankton' },
    too_clever: { label: 'TOO CLEVER', note: 'A clever pick, but still in the shallows.', creature: 'too_clever' },
    schooler: { label: 'SCHOOLER', note: 'Comfortably mid-water.', creature: 'schooler' },
    rare: { label: 'RARE', note: 'Past the crowd. Solid depth.', creature: 'rare' },
    deep_cut: { label: 'DEEP CUT', note: 'Few divers ever reach these depths.', creature: 'deep_cut' },
    outlier: { label: 'OUTLIER', note: 'Trench dweller. Rare signal locked.', creature: 'outlier' },
  };

  const VALID_TIERS = ['plankton', 'too_clever', 'schooler', 'rare', 'deep_cut', 'outlier'];

  const MODE_ACCENTS = {
    mixed: 'green',
    geography: 'cyan',
    'general-knowledge': 'green',
    movies: 'coral',
    sports: 'gold',
    history: 'orange',
  };

  const HERO_SAMPLES = [
    { answer: 'France', pts: 15, tier: 'plankton', pct: '78.4%' },
    { answer: 'Switzerland', pts: 31, tier: 'too_clever', pct: '46.5%' },
    { answer: 'Iceland', pts: 49, tier: 'schooler', pct: '21.8%' },
    { answer: 'Croatia', pts: 58, tier: 'rare', pct: '14.8%' },
    { answer: 'Luxembourg', pts: 78, tier: 'deep_cut', pct: '4.6%' },
    { answer: 'Liechtenstein', pts: 96, tier: 'outlier', pct: '0.6%' },
  ];

  const COMPANION_TIPS = [
    'rarer answers sink deeper',
    '1 point = 10m depth',
    'hard mode gives 1.5x depth',
    'watch the sonar ring',
    'aliases count too',
  ];

  const state = {
    player: null,
    modes: [],
    difficulties: [],
    questionsPerRound: 5,
    selectedModeSlug: 'geography',
    selectedDifficulty: 'medium',
    showSignalGuide: false,
    heroSampleIdx: 5,
    activeGame: null,
    authTab: 'login',
    leaderboardMode: 'all',
    tipIdx: 0,
    submitting: false,
    suggestTimer: null,
    suggestSeq: 0,
    suggestions: [],
    lastSuggestedQuery: '',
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
    muteBtn: document.getElementById('btn-mute-sound'),
    companionBtn: document.getElementById('sea-companion-btn'),
    companionSprite: document.getElementById('companion-sprite'),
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

  function toMeters(points) {
    return Math.round((Number(points) || 0) * METERS_PER_POINT);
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

  function syncMuteIcon() {
    const muted = Audio.isMuted();
    els.muteBtn.innerHTML = Icons.get(muted ? 'soundOff' : 'soundOn', 18);
    els.muteBtn.setAttribute('aria-pressed', String(muted));
    els.muteBtn.setAttribute('aria-label', muted ? 'Unmute sound' : 'Mute sound');
  }

  function setDivingMode(isDiving) {
    document.body.classList.toggle('is-diving', Boolean(isDiving));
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
        <a href="#profile" class="crt-auth-btn" aria-label="Profile for ${name}">
          <span class="auth-dot" aria-hidden="true"></span>
          <span>${name}</span>
        </a>
        <button type="button" class="crt-auth-btn" id="btn-logout">SIGN OUT</button>
      `;
      document.getElementById('btn-logout').addEventListener('click', handleLogout);
    } else {
      els.headerAuth.innerHTML = `
        <button type="button" class="crt-auth-btn" id="btn-open-auth">
          <span class="auth-dot" aria-hidden="true"></span>
          <span>SIGN IN</span>
        </button>
      `;
      document.getElementById('btn-open-auth').addEventListener('click', () => {
        Audio.click();
        openAuthModal('login');
      });
    }
  }

  /* ---------- Timer (Wall-Clock + Sonar Ring + Drain Bar) ---------- */
  const RING_CIRCUMFERENCE = 2 * Math.PI * 25;

  function clearSuggestions(resetConfirm = false) {
    if (state.suggestTimer) {
      clearTimeout(state.suggestTimer);
      state.suggestTimer = null;
    }
    state.suggestSeq++;
    state.suggestions = [];
    state.lastSuggestedQuery = '';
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
      input.classList.remove('is-corrected');
      // Force reflow so rapid consecutive corrections re-flash cleanly.
      void input.offsetWidth;
      input.classList.add('is-corrected');
    }
  }

  function applySuggestion(value) {
    const input = document.getElementById('answer-input');
    if (!input) return;
    input.value = value;
    state.autocorrectConfirmed = value.trim().toLowerCase();
    Audio.click();
    clearSuggestions(false);
    input.classList.remove('is-corrected');
    input.focus();
  }

  function renderSuggestions(list, rawInput) {
    const bar = document.getElementById('suggest-bar');
    if (!bar) return;

    const cleanInput = String(rawInput || '').trim().toLowerCase();
    const cleaned = (Array.isArray(list) ? list : []).slice(0, 2);

    // Hide cleanly if input already matches the top suggestion exactly.
    if (cleaned.length === 0 || (cleaned[0].trim().toLowerCase() === cleanInput && cleaned.length === 1)) {
      state.suggestions = [];
      bar.hidden = true;
      bar.innerHTML = '';
      return;
    }

    state.suggestions = cleaned;
    bar.innerHTML = cleaned.map((text, idx) => `
      <button type="button" role="option" class="suggest-chip ${idx === 0 ? 'is-primary' : ''}" data-suggest-val="${escapeHtml(text)}">
        <span>${escapeHtml(text)}</span>
        ${idx === 0 ? '<kbd class="suggest-kbd">TAB</kbd>' : ''}
      </button>
    `).join('');
    bar.hidden = false;

    bar.querySelectorAll('[data-suggest-val]').forEach((btn) => {
      btn.addEventListener('mousedown', (e) => {
        // Keep focus inside input so keyboard flow stays unbroken.
        e.preventDefault();
        applySuggestion(btn.getAttribute('data-suggest-val'));
      });
    });
  }

  function scheduleSuggestions(rawVal) {
    if (state.suggestTimer) {
      clearTimeout(state.suggestTimer);
      state.suggestTimer = null;
    }
    const trimmed = String(rawVal || '').trim();
    if (!state.activeGame || state.activeGame.verdict || trimmed.length < 4) {
      clearSuggestions(false);
      return;
    }

    const token = state.activeGame.sessionToken;
    const seq = ++state.suggestSeq;
    state.suggestTimer = setTimeout(async () => {
      try {
        const res = await API.suggestAnswers(token, trimmed);
        if (seq !== state.suggestSeq || !state.activeGame || state.activeGame.verdict) return;
        const input = document.getElementById('answer-input');
        if (!input || input.value.trim().length < 4) return;
        state.lastSuggestedQuery = trimmed.toLowerCase();
        renderSuggestions(res.suggestions || [], input.value);
      } catch {
        // Ignore transient autocomplete errors without interrupting gameplay.
      }
    }, 130);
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
        if (!state.timer.expired && state.activeGame && !state.activeGame.verdict) {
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
    if (!document.hidden && state.activeGame && !state.activeGame.verdict && state.timer.deadlineMs > 0) {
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
    els.authTitle.textContent = reg ? 'CREATE LOG' : 'SIGN IN';
    els.authDisplayGroup.hidden = !reg;
    els.authSubmitBtn.textContent = reg ? 'CREATE ACCOUNT' : 'SIGN IN';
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

  /* ---------- View: Surface Landing (#play) ---------- */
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

    // Preview depth gently when the signal guide is open, otherwise float at surface (0m).
    Sea.setDepth(state.showSignalGuide ? toMeters(sample.pts) : 0);

    const diffButtons = state.difficulties.map((d) => `
      <button type="button" class="mini-diff ${d.key === state.selectedDifficulty ? 'is-active' : ''}" data-diff="${escapeHtml(d.key)}" aria-pressed="${d.key === state.selectedDifficulty}">
        ${escapeHtml(d.label.toUpperCase())}
      </button>
    `).join('');

    const guideHtml = state.showSignalGuide
      ? `
        <div class="disclosure-panel">
          <p class="disclosure-copy">Six depth tiers from surface to trench (<strong>1 point = 10 meters</strong>). Preview answers for “Name a country in Europe”:</p>
          <div class="sample-row">
            ${HERO_SAMPLES.map((item, idx) => `
              <button type="button" class="sample-btn ${idx === state.heroSampleIdx ? 'is-active' : ''}" data-sample-idx="${idx}">
                <span class="sample-ans">${escapeHtml(item.answer)}</span>
                <span class="sample-tier-mini tier-text-${item.tier}">${TIER_INFO[item.tier].label}</span>
              </button>
            `).join('')}
          </div>
          <div class="sample-readout">
            <span class="sample-readout-left">
              <span class="sample-creature-mini">${Icons.creature(TIER_INFO[sample.tier].creature)}</span>
              <span>${escapeHtml(sample.answer)} · ${escapeHtml(sample.pct)} pick rate · <strong class="tier-text-${sample.tier}">${TIER_INFO[sample.tier].label}</strong></span>
            </span>
            <span class="sample-depth">${toMeters(sample.pts)}m · +${sample.pts} pts</span>
          </div>
        </div>
      `
      : '';

    els.viewRoot.innerHTML = `
      <section class="surface-screen">
        <div class="surface-logo-wrap">
          <h1 class="krill-logo">OUTLIER</h1>
        </div>

        <div class="surface-stack">
          <div class="signal-disclosure">
            <button type="button" class="disclosure-toggle" id="btn-toggle-guide" aria-expanded="${state.showSignalGuide}">
              <span>${state.showSignalGuide ? '▾' : '▸'}</span>
              <span>HOW DOES THE SIGNAL WORK?</span>
            </button>
            ${guideHtml}
          </div>

          <div class="frequency-pill">
            <div class="frequency-left">
              <span class="frequency-icon">${selectedMode ? Icons.emblem(selectedMode.icon_key) : ''}</span>
              <span class="frequency-name">${selectedMode ? escapeHtml(selectedMode.name.toUpperCase()) : 'GEOGRAPHY'}</span>
              <span class="frequency-badge">${state.questionsPerRound}Q</span>
            </div>
            <div class="frequency-diffs" role="group" aria-label="Difficulty">
              ${diffButtons}
            </div>
          </div>

          <button type="button" class="pixel-btn-cyan" id="btn-start-dive">
            <span class="cta-tri" aria-hidden="true">▼</span>
            <span>START TRANSMISSION</span>
            <span class="cta-tri" aria-hidden="true">▼</span>
          </button>

          <div class="surface-secondary">
            <a href="#modes" class="surface-sub-btn">MODES</a>
            <a href="#leaderboard" class="surface-sub-btn">LEADERBOARD</a>
          </div>

          <p class="surface-caption">
            OUTLIER · ${themedModeCount} THEMES + MIXED DIVE · ${totalPrompts} PROMPTS · 6 DEPTH TIERS.
          </p>
        </div>
      </section>
    `;

    document.getElementById('btn-toggle-guide').addEventListener('click', () => {
      Audio.click();
      state.showSignalGuide = !state.showSignalGuide;
      renderSurfaceView();
    });

    els.viewRoot.querySelectorAll('[data-sample-idx]').forEach((btn) => {
      btn.addEventListener('click', () => {
        Audio.ping();
        state.heroSampleIdx = Number(btn.getAttribute('data-sample-idx'));
        const item = HERO_SAMPLES[state.heroSampleIdx];
        Sea.setDepth(toMeters(item.pts));
        Sea.triggerDiveBurst(item.tier);
        Sea.setCompanionText(`${toMeters(item.pts)}m · ${TIER_INFO[item.tier].label.toLowerCase()}`, 2600);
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

  /* ---------- View: Modes Pack Picker (#modes) ---------- */
  function renderModesView() {
    stopTimer();
    setDivingMode(false);
    updateHeaderNav('modes');
    Sea.setDepth(520);

    const diffPills = state.difficulties.map((d) => `
      <button type="button" class="diff-pill ${d.key === state.selectedDifficulty ? 'is-active' : ''}" data-diff="${escapeHtml(d.key)}" aria-pressed="${d.key === state.selectedDifficulty}">
        <span>${escapeHtml(d.label.toUpperCase())}</span>
        <strong>${escapeHtml(d.time_limit_sec)}s · ${escapeHtml(d.multiplier)}x</strong>
      </button>
    `).join('');

    const mixedMode = state.modes.find((m) => m.slug === 'mixed');
    const themedModes = state.modes.filter((m) => m.slug !== 'mixed');

    const featuredHtml = mixedMode
      ? `
        <button type="button" class="pack-card pack-card--featured ${mixedMode.slug === state.selectedModeSlug ? 'is-selected' : ''}" data-accent="green" data-pick-mode="mixed">
          <span class="pack-emblem">${Icons.emblem(mixedMode.icon_key)}</span>
          <span class="pack-featured-copy">
            <span class="pack-name">${escapeHtml(mixedMode.name)} <span class="pack-featured-badge">DAILY STYLE</span></span>
            <span class="pack-desc">${escapeHtml(mixedMode.description)}</span>
          </span>
          <span class="pack-featured-meta">
            <span>${mixedMode.best_score !== null ? `BEST ${toMeters(mixedMode.best_score)}m` : `${mixedMode.question_count} PROMPTS`}</span>
            <strong>${mixedMode.slug === state.selectedModeSlug ? 'SELECTED →' : 'LAUNCH →'}</strong>
          </span>
        </button>
      `
      : '';

    const cards = themedModes.map((m) => {
      const accent = MODE_ACCENTS[m.slug] || 'cyan';
      const selected = m.slug === state.selectedModeSlug;
      const metaRight = m.best_score !== null ? `BEST ${toMeters(m.best_score)}m` : `${m.question_count} PROMPTS`;
      return `
        <button type="button" class="pack-card ${selected ? 'is-selected' : ''}" data-accent="${accent}" data-pick-mode="${escapeHtml(m.slug)}">
          <span class="pack-emblem">${Icons.emblem(m.icon_key)}</span>
          <span class="pack-name">${escapeHtml(m.name)}</span>
          <span class="pack-desc">${escapeHtml(m.description)}</span>
          <span class="pack-meta">
            <span>${selected ? 'SELECTED' : 'LAUNCH DIVE'}</span>
            <span>${escapeHtml(metaRight)}</span>
          </span>
        </button>
      `;
    }).join('');

    els.viewRoot.innerHTML = `
      <section class="panel-screen">
        <div class="panel-head-centered">
          <div class="krill-logo krill-logo--compact">OUTLIER</div>
          <h1 class="panel-title">Pick your frequency</h1>
          <p class="panel-lead">Shuffle all 40 prompts in Mixed Dive, or pick one themed topic bank below.</p>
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
        history: [],
      };
      if (Sea.getDepth() > 5) {
        Sea.setDepth(0);
      } else {
        Sea.triggerDiveBurst('uncommon');
      }
      Sea.setCompanionText('signal live', 2200);
      location.hash = '#game';
      renderGameView();
    } catch (err) {
      showToast(err.message || 'Could not start dive.');
      if (startBtn) startBtn.disabled = false;
    }
  }

  /* ---------- View: Active Ocean Dive (#game) ---------- */
  function renderGameView() {
    if (!state.activeGame) {
      location.hash = '#play';
      return;
    }

    setDivingMode(true);
    const g = state.activeGame;
    const q = g.question;
    const v = g.verdict;
    const depthMeters = Math.round(Sea.getDepth());

    let squaresHtml = '';
    for (let i = 1; i <= g.totalQuestions; i++) {
      let cls = 'sig-sq';
      const past = g.history[i - 1];
      if (past) {
        cls += past.status === 'valid' ? ` is-${past.rarity_tier || 'plankton'}` : ' is-miss';
      } else if (i === q.number) {
        cls += ' is-current';
      }
      squaresHtml += `<span class="${cls}"></span>`;
    }

    let centerHtml = '';
    if (!v) {
      centerHtml = `
        <div class="question-card pixel-box">
          <div class="question-meta">SIGNAL ${q.number} / ${g.totalQuestions} · ${escapeHtml(g.mode.name.toUpperCase())}</div>
          <h1 class="question-prompt">${escapeHtml(q.prompt)}</h1>
          ${q.hint ? `<p class="question-hint">HINT: ${escapeHtml(q.hint.toUpperCase())}</p>` : ''}
        </div>
      `;
    } else {
      const isValid = v.status === 'valid';
      const tier = isValid ? (v.rarity_tier || 'plankton') : 'miss';
      const tierMeta = isValid
        ? (TIER_INFO[tier] || TIER_INFO.plankton)
        : {
            label: v.status === 'duplicate' ? 'DUPLICATE' : v.status === 'timeout' ? 'MISS' : 'MISS',
            note: v.status === 'duplicate'
              ? 'Already transmitted earlier in this dive.'
              : v.status === 'timeout'
                ? 'Only static answered.'
                : 'Signal did not match the archive.',
            creature: 'miss',
          };

      const quoteText = isValid
        ? `“${escapeHtml(v.matched_answer)}”`
        : (v.status === 'timeout' ? '“radio silence”' : `“${escapeHtml(v.submitted_text || 'no signal')}”`);

      const detailParts = [];
      if (isValid && v.popularity_pct !== null) detailParts.push(`${Number(v.popularity_pct).toFixed(1)}% pick rate`);
      if (isValid && v.typo_corrected) detailParts.push('typo forgiven');
      if (isValid && v.common_halved) detailParts.push('halved on hard');
      detailParts.push(`${formatSeconds(v.time_taken_ms)}`);

      const rareChips = (v.rare_examples && v.rare_examples.length > 0)
        ? `
          <div class="rare-chips">
            ${v.rare_examples.map((ex) => `
              <span class="rare-chip">${escapeHtml(ex.answer)}<em>${toMeters(ex.rarity_score)}m</em></span>
            `).join('')}
          </div>
        `
        : '';

      centerHtml = `
        <div class="verdict-float" role="status">
          <div class="verdict-creature">${Icons.creature(tierMeta.creature)}</div>
          <div class="verdict-tier-title tier-${tier}">${tierMeta.label}</div>
          <div class="verdict-quote">${quoteText}</div>
          <div class="verdict-points-line">
            +${v.points_awarded} pts · <span>+${toMeters(v.points_awarded)}m</span>
          </div>
          <p class="verdict-sub">${tierMeta.note} · ${detailParts.join(' · ')}</p>
          ${isValid ? renderMeterTicks(v.base_rarity_score, tier) : ''}
          ${rareChips}
        </div>
      `;
    }

    const dockHtml = !v
      ? `
        <div class="suggest-bar" id="suggest-bar" role="listbox" aria-label="Spelling suggestions" hidden></div>
        <form class="transmission-form" id="answer-form" autocomplete="off">
          <div class="sonar-timer" aria-label="Time remaining">
            <svg viewBox="0 0 58 58" aria-hidden="true">
              <circle class="sonar-track" cx="29" cy="29" r="25"></circle>
              <circle class="sonar-progress" id="sonar-progress" cx="29" cy="29" r="25" stroke-dasharray="${RING_CIRCUMFERENCE.toFixed(2)}" stroke-dashoffset="0"></circle>
            </svg>
            <span class="sonar-num" id="sonar-num">${q.time_limit_sec}</span>
          </div>
          <div class="input-wrap">
            <label for="answer-input" class="sr-only">Your answer</label>
            <input id="answer-input" class="transmission-input" type="text" maxlength="120" placeholder="Transmit an answer..." enterkeyhint="send" spellcheck="true" autocomplete="off">
            <div class="drain-bar"><div class="drain-fill" id="drain-fill"></div></div>
          </div>
          <button type="submit" class="pixel-btn-coral pixel-box" id="btn-submit-answer">Send</button>
        </form>
        <div class="dive-aux-row">
          <span>${escapeHtml(g.rules.label.toUpperCase())} · ${escapeHtml(g.rules.multiplier)}x · Enter autocorrects typos first · Enter again to submit</span>
          <button type="button" class="aux-link" id="btn-quit-dive">Surface</button>
        </div>
      `
      : `
        <button type="button" class="pixel-btn-next" id="btn-next-signal">
          ${v.is_complete ? 'VIEW DIVE LOG' : 'NEXT SIGNAL'}
        </button>
      `;

    els.viewRoot.innerHTML = `
      <section class="dive-screen">
        <div class="dive-hud">
          <div class="hud-box hud-box--left pixel-box">
            <span class="hud-label">DEPTH</span>
            <span class="hud-val-cyan" id="hud-depth-val">${depthMeters}m</span>
          </div>
          <div class="hud-center">
            <div class="signal-squares" aria-hidden="true">${squaresHtml}</div>
            <span class="signal-counter">SIGNAL ${q.number}/${g.totalQuestions}</span>
          </div>
          <div class="hud-box hud-box--right pixel-box">
            <span class="hud-label">SCORE</span>
            <span class="hud-val-coral">${g.totalScore}</span>
          </div>
        </div>

        <div class="dive-center">${centerHtml}</div>

        <div class="dive-dock">${dockHtml}</div>
      </section>
    `;

    if (!v) {
      state.autocorrectConfirmed = '';
      const form = document.getElementById('answer-form');
      const input = document.getElementById('answer-input');
      input.addEventListener('input', () => {
        if (input.value.trim().toLowerCase() !== state.autocorrectConfirmed) {
          state.autocorrectConfirmed = '';
          input.classList.remove('is-corrected');
        }
        scheduleSuggestions(input.value);
      });
      input.addEventListener('keydown', (e) => {
        if (e.key === 'Tab' && state.suggestions.length > 0) {
          e.preventDefault();
          applySuggestion(state.suggestions[0]);
        }
      });
      form.addEventListener('submit', (e) => {
        e.preventDefault();
        handleSubmitAnswer(false);
      });
      document.getElementById('btn-quit-dive').addEventListener('click', () => {
        clearSuggestions(true);
        stopTimer();
        state.activeGame = null;
        location.hash = '#play';
      });
      setTimeout(() => input.focus(), 20);
      startWallClockTimer(q.time_limit_sec);
    } else {
      clearSuggestions(true);
      const nextBtn = document.getElementById('btn-next-signal');
      nextBtn.addEventListener('click', handleAdvanceSignal);
      setTimeout(() => nextBtn.focus(), 20);
    }
  }

  async function handleSubmitAnswer(timedOut = false) {
    if (!state.activeGame || state.activeGame.verdict || state.submitting) return;

    const input = document.getElementById('answer-input');
    const submitBtn = document.getElementById('btn-submit-answer');
    const answerText = input ? input.value.trim() : '';

    if (!timedOut && answerText === '') {
      if (input) input.focus();
      showToast('Transmit an answer first.');
      return;
    }

    state.submitting = true;

    // Two-step Enter autocorrect: if user typed a misspelling, replace & pause
    // so they see the corrected spelling and press Enter again to submit.
    const answerLower = answerText.toLowerCase();
    if (!timedOut && answerText.length >= 4 && answerLower !== state.autocorrectConfirmed) {
      let topSuggestion = null;
      if (state.lastSuggestedQuery === answerLower) {
        topSuggestion = state.suggestions[0] || null;
      } else {
        if (submitBtn) submitBtn.disabled = true;
        try {
          const check = await API.suggestAnswers(state.activeGame.sessionToken, answerText);
          const list = Array.isArray(check.suggestions) ? check.suggestions : [];
          topSuggestion = list[0] || null;
          state.suggestions = list;
          state.lastSuggestedQuery = answerLower;
        } catch {
          topSuggestion = null;
        }
      }

      if (
        !state.timer.expired
        && state.activeGame
        && !state.activeGame.verdict
        && topSuggestion
        && topSuggestion.trim().toLowerCase() !== answerLower
      ) {
        const corrected = topSuggestion.trim();
        if (input) {
          input.value = corrected;
          input.disabled = false;
          input.focus();
        }
        if (submitBtn) submitBtn.disabled = false;
        state.autocorrectConfirmed = corrected.toLowerCase();
        state.suggestions = [];
        Audio.click();
        showAutocorrectNotice(corrected);
        announce(`Autocorrected to ${corrected}. Press Enter again to submit.`);
        state.submitting = false;
        return;
      }

      if (submitBtn) submitBtn.disabled = false;
    }

    clearSuggestions(true);
    stopTimer();
    if (input) input.disabled = true;
    if (submitBtn) submitBtn.disabled = true;

    try {
      const res = await API.submitAnswer(state.activeGame.sessionToken, answerText, timedOut);
      state.activeGame.totalScore = res.total_score;
      state.activeGame.verdict = res;
      state.activeGame.history.push({ status: res.status, rarity_tier: res.rarity_tier });

      const tierKey = res.status === 'valid' ? (res.rarity_tier || 'plankton') : 'miss';
      const deltaMeters = toMeters(res.points_awarded);
      Sea.setDepth(toMeters(res.total_score));
      Sea.triggerDiveBurst(tierKey);
      if (deltaMeters > 0) {
        Audio.dive(deltaMeters);
      }
      Audio.verdict(res.status, res.rarity_tier);

      if (res.status === 'valid') {
        const lbl = TIER_INFO[tierKey] ? TIER_INFO[tierKey].label.toLowerCase() : 'valid';
        Sea.setCompanionText(`${lbl} · +${toMeters(res.points_awarded)}m`, 3000);
        announce(`${lbl}. Plus ${res.points_awarded} points.`);
      } else {
        Sea.setCompanionText(res.status === 'timeout' ? 'radio silence' : 'missed signal', 3000);
        announce(`Zero points. ${res.status}.`);
      }

      renderGameView();
    } catch (err) {
      showToast(err.message || 'Transmission failed.');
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
      renderGameView();
    } catch (err) {
      showToast(err.message || 'Could not load next signal.');
      if (nextBtn) nextBtn.disabled = false;
    }
  }

  /* ---------- View: Dive Results (#results/:token) ---------- */
  async function renderResultsView(token) {
    stopTimer();
    setDivingMode(false);
    updateHeaderNav('results');
    els.viewRoot.innerHTML = `<div class="panel-screen"><div class="loading-box">RETRIEVING DIVE LOG...</div></div>`;

    try {
      const data = await API.getSummary(token);
      const totalDepth = toMeters(data.total_score);
      Sea.setDepth(Math.max(450, totalDepth));

      const guestCallout = data.is_guest && !state.player
        ? `
          <div class="guest-note">
            <span>Played as guest. Sign in to save dives and appear on the leaderboard.</span>
            <button type="button" class="surface-sub-btn" id="results-signin">SIGN IN</button>
          </div>
        `
        : '';

      const rows = data.breakdown.map((row) => {
        const isValid = row.status === 'valid';
        const tier = isValid ? (row.rarity_tier || 'plankton') : 'miss';
        const tagLabel = isValid
          ? (TIER_INFO[tier]?.label || 'VALID')
          : row.status.toUpperCase();
        const ansText = isValid ? escapeHtml(row.matched_answer) : escapeHtml(row.submitted_text || 'no signal');
        const rarest = (row.rarest_examples && row.rarest_examples.length > 0)
          ? `Deepest options: ${row.rarest_examples.map((ex) => `${escapeHtml(ex.answer)} (${toMeters(ex.rarity_score)}m)`).join(', ')}`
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
              </div>
              ${isValid ? renderMeterTicks(row.base_rarity_score, tier) : `<span class="breakdown-rarest">${formatSeconds(row.time_taken_ms)}</span>`}
            </div>
            <div class="breakdown-pts">+${row.points_awarded}<small>+${toMeters(row.points_awarded)}m</small></div>
          </article>
        `;
      }).join('');

      els.viewRoot.innerHTML = `
        <section class="panel-screen">
          <div class="terminal-card pixel-box">
            <div class="results-banner">
              <div>
                ${data.is_personal_best ? `<span class="pb-badge">★ NEW RECORD DEPTH</span>` : ''}
                <div class="results-depth">${totalDepth}m</div>
                <p class="results-sub">${escapeHtml(data.mode.name.toUpperCase())} · ${escapeHtml(data.difficulty_label.toUpperCase())} (${escapeHtml(data.multiplier)}x) · ${escapeHtml(data.player_name)}</p>
              </div>
              <dl class="results-kpis">
                <div><dt>SCORE</dt><dd>${data.total_score}</dd></div>
                <div><dt>VALID</dt><dd>${data.valid_count}/${data.total_questions}</dd></div>
                <div><dt>OUTLIERS</dt><dd>${data.outlier_count}</dd></div>
              </dl>
            </div>

            ${guestCallout}

            <div class="breakdown-list">${rows}</div>

            <div class="results-actions">
              <button type="button" class="pixel-btn-coral pixel-box" id="btn-dive-again">DIVE AGAIN</button>
              <a href="#modes" class="surface-sub-btn">MODES</a>
              <a href="#leaderboard" class="surface-sub-btn">LEADERBOARD</a>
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
    } catch (err) {
      els.viewRoot.innerHTML = `
        <section class="panel-screen">
          <div class="empty-card">
            <h3>DIVE LOG UNAVAILABLE</h3>
            <p>${escapeHtml(err.message || 'Could not load this round summary.')}</p>
            <a href="#play" class="surface-sub-btn">RETURN TO SURFACE</a>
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
    Sea.setDepth(920);

    const tabs = [
      { slug: 'all', name: 'ALL MODES' },
      ...state.modes.map((m) => ({ slug: m.slug, name: m.name.toUpperCase() })),
    ].map((t) => `
      <button type="button" role="tab" aria-selected="${t.slug === state.leaderboardMode}" class="filter-tab ${t.slug === state.leaderboardMode ? 'is-active' : ''}" data-lb="${escapeHtml(t.slug)}">${escapeHtml(t.name)}</button>
    `).join('');

    els.viewRoot.innerHTML = `
      <section class="panel-screen">
        <div class="panel-head-centered">
          <div class="krill-logo krill-logo--compact">OUTLIER</div>
          <h1 class="panel-title">Depth rankings</h1>
          <p class="panel-lead">Deepest completed dives by registered captains across all modes.</p>
        </div>

        <div class="filter-tabs" role="tablist" aria-label="Filter by mode">${tabs}</div>
        <div id="lb-slot"><div class="loading-box">SCANNING SONAR...</div></div>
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
            <h3>NO LOGGED DIVES</h3>
            <p>Sign in and complete a dive in this mode to claim the deepest record.</p>
            <a href="#play" class="surface-sub-btn">START DIVE</a>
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
          <td class="score-cell">${toMeters(e.total_score)}m</td>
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
                <th>CAPTAIN</th>
                <th>MODE</th>
                <th>DIFF</th>
                <th>DEPTH</th>
                <th>SCORE</th>
                <th>OUTLIERS</th>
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

  /* ---------- View: Player Log / Profile (#profile) ---------- */
  async function renderProfileView() {
    stopTimer();
    setDivingMode(false);
    updateHeaderNav('profile');
    Sea.setDepth(840);

    if (!state.player) {
      els.viewRoot.innerHTML = `
        <section class="panel-screen">
          <div class="panel-head-centered">
            <div class="krill-logo krill-logo--compact">OUTLIER</div>
            <h1 class="panel-title">Captain log</h1>
            <p class="panel-lead">Save dive histories, record depths, and outlier discoveries in MySQL.</p>
          </div>
          <div class="empty-card">
            <h3>NO ACTIVE SESSION</h3>
            <p>Sign in or create an account to record your dives. Guest play still works on the surface.</p>
            <button type="button" class="pixel-btn-coral pixel-box" id="profile-signin">SIGN IN</button>
          </div>
        </section>
      `;
      document.getElementById('profile-signin').addEventListener('click', () => openAuthModal('login'));
      return;
    }

    els.viewRoot.innerHTML = `<div class="panel-screen"><div class="loading-box">LOADING LOG...</div></div>`;

    try {
      const data = await API.getProfile();
      const s = data.stats;

      const modeRows = data.by_mode.map((m) => `
        <tr>
          <td><strong>${escapeHtml(m.name)}</strong></td>
          <td class="tabular">${m.rounds_played}</td>
          <td class="score-cell">${toMeters(m.best_score)}m</td>
          <td class="tabular">${m.avg_score} pts</td>
          <td class="tabular">${m.outliers_found}</td>
        </tr>
      `).join('');

      const histRows = data.recent_rounds.length > 0
        ? data.recent_rounds.map((r) => `
            <tr class="is-clickable" data-round-token="${escapeHtml(r.session_token)}">
              <td><strong>${escapeHtml(r.mode_name)}</strong></td>
              <td>${escapeHtml(r.difficulty.toUpperCase())}</td>
              <td class="score-cell">${toMeters(r.total_score)}m</td>
              <td class="tabular">${r.total_score}</td>
              <td class="tabular">${r.valid_count}/${r.total_questions}</td>
              <td>${escapeHtml(formatDate(r.completed_at))}</td>
            </tr>
          `).join('')
        : `<tr><td colspan="6">No dives recorded yet.</td></tr>`;

      els.viewRoot.innerHTML = `
        <section class="panel-screen">
          <div class="panel-head-centered">
            <h1 class="panel-title">${escapeHtml(data.player.display_name)}</h1>
            <p class="panel-lead">@${escapeHtml(data.player.username)} · Member since ${escapeHtml(formatDate(data.player.created_at))}</p>
          </div>

          <dl class="stats-grid">
            <div class="stat-card"><dt>DIVES</dt><dd>${s.games_played}</dd></div>
            <div class="stat-card is-accent"><dt>MAX DEPTH</dt><dd>${toMeters(s.best_score)}m</dd></div>
            <div class="stat-card"><dt>ACCURACY</dt><dd>${s.accuracy_pct}%</dd></div>
            <div class="stat-card"><dt>OUTLIERS</dt><dd>${s.outliers_found}</dd></div>
          </dl>

          <h2 class="section-heading">BY FREQUENCY</h2>
          <div class="table-wrap">
            <table class="data-table">
              <thead><tr><th>MODE</th><th>DIVES</th><th>MAX DEPTH</th><th>AVG</th><th>OUTLIERS</th></tr></thead>
              <tbody>${modeRows}</tbody>
            </table>
          </div>

          <h2 class="section-heading">RECENT DIVES</h2>
          <div class="table-wrap">
            <table class="data-table">
              <thead><tr><th>MODE</th><th>DIFF</th><th>DEPTH</th><th>SCORE</th><th>VALID</th><th>DATE</th></tr></thead>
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
    document.getElementById('nav-ico-dive').innerHTML = Icons.get('dive', 15);
    document.getElementById('nav-ico-modes').innerHTML = Icons.get('modes', 15);
    document.getElementById('nav-ico-lb').innerHTML = Icons.get('trophy', 15);
    document.getElementById('nav-ico-log').innerHTML = Icons.get('log', 15);
    els.btnCloseAuth.innerHTML = Icons.get('x', 16);
    els.companionSprite.innerHTML = Icons.companion();

    syncMuteIcon();
    els.muteBtn.addEventListener('click', () => {
      Audio.toggleMute();
      syncMuteIcon();
    });

    els.companionBtn.addEventListener('click', () => {
      Audio.ping();
      const tip = COMPANION_TIPS[state.tipIdx % COMPANION_TIPS.length];
      state.tipIdx++;
      Sea.setCompanionText(tip, 3200);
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

    Sea.init();
    Sea.onDepthChange((meters) => {
      const depthEl = document.getElementById('hud-depth-val');
      if (depthEl) {
        depthEl.textContent = `${meters}m`;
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
