/* Outlier SPA Controller — hash-routed, server-scored trivia client. */
(function () {
  'use strict';

  const Icons = window.OutlierIcons;
  const API = window.OutlierAPI;

  const HERO_SAMPLES = [
    {
      answer: 'France',
      score: 15,
      tier: 'common',
      tierLabel: 'Common',
      popularity: '78.4% of players name this',
      note: 'Obvious answers are valid, but earn few points.',
    },
    {
      answer: 'Croatia',
      score: 58,
      tier: 'uncommon',
      tierLabel: 'Uncommon',
      popularity: '14.8% of players name this',
      note: 'Looking past the biggest nations boosts your score.',
    },
    {
      answer: 'Liechtenstein',
      score: 96,
      tier: 'outlier',
      tierLabel: 'Outlier',
      popularity: '0.6% of players name this',
      note: 'Rare valid answers earn top points on the rarity scale.',
    },
  ];

  const TIER_LABELS = {
    common: 'Common',
    uncommon: 'Uncommon',
    rare: 'Rare',
    outlier: 'Outlier',
  };

  const state = {
    player: null,
    modes: [],
    difficulties: [],
    questionsPerRound: 5,
    selectedModeSlug: 'geography',
    selectedDifficulty: 'medium',
    heroSampleIdx: 2,
    activeGame: null,
    authTab: 'login',
    leaderboardMode: 'all',
    timer: {
      rafId: null,
      deadlineMs: 0,
      durationMs: 0,
      expired: false,
      lastShownSec: null,
    },
    submitting: false,
    lastResultToken: null,
  };

  const els = {
    brandMark: document.getElementById('brand-mark'),
    headerAuth: document.getElementById('header-auth'),
    viewRoot: document.getElementById('view-root'),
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

  function escapeHtml(value) {
    return String(value ?? '')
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
    }, 30);
  }

  function showToast(message) {
    const toast = document.createElement('div');
    toast.className = 'toast';
    toast.textContent = message;
    els.toastRoot.appendChild(toast);
    setTimeout(() => {
      toast.remove();
    }, 3400);
  }

  function renderRarityMeter(score, tier, options = {}) {
    const filled = Math.max(0, Math.min(10, Math.round((Number(score) || 0) / 10)));
    const safeTier = ['common', 'uncommon', 'rare', 'outlier'].includes(tier) ? tier : 'common';
    const classes = ['rarity-meter'];
    if (options.dark) classes.push('rarity-meter--dark');
    if (options.compact) classes.push('rarity-meter--compact');

    let ticks = '';
    for (let i = 1; i <= 10; i++) {
      ticks += `<span class="rarity-tick ${i <= filled ? `is-filled tier-${safeTier}` : ''}"></span>`;
    }
    return `<span class="${classes.join(' ')}" role="img" aria-label="Rarity ${score} out of 100">${ticks}</span>`;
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
      const readoutEl = document.getElementById('timer-readout');
      const fillEl = document.getElementById('timer-fill');
      const shownSec = Math.ceil(remainingMs / 1000);

      if (readoutEl && state.timer.lastShownSec !== shownSec) {
        readoutEl.textContent = `${shownSec}s`;
        readoutEl.classList.toggle('is-urgent', remainingMs <= 5000);
        state.timer.lastShownSec = shownSec;
      }

      if (fillEl) {
        const ratio = Math.max(0, Math.min(1, remainingMs / state.timer.durationMs));
        fillEl.style.transform = `scaleX(${ratio})`;
        fillEl.classList.toggle('is-urgent', remainingMs <= 5000);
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
      const remainingMs = state.timer.deadlineMs - Date.now();
      if (remainingMs <= 0 && !state.timer.expired) {
        state.timer.expired = true;
        handleSubmitAnswer(true);
      }
    }
  });

  function updateHeaderNav(activeRoute) {
    document.querySelectorAll('.nav-link').forEach((link) => {
      const key = link.getAttribute('data-nav');
      const isMatch = key === activeRoute || (activeRoute === 'game' && key === 'play') || (activeRoute === 'results' && key === 'play');
      link.classList.toggle('is-active', isMatch);
    });
  }

  function renderHeaderAuth() {
    if (state.player) {
      const initial = escapeHtml((state.player.display_name || state.player.username || 'P').charAt(0).toUpperCase());
      const name = escapeHtml(state.player.display_name || state.player.username);
      els.headerAuth.innerHTML = `
        <a href="#profile" class="user-pill" aria-label="View profile for ${name}">
          <span class="user-pill-dot" aria-hidden="true">${initial}</span>
          <span class="user-pill-name">${name}</span>
        </a>
        <button type="button" class="btn btn-sm btn-ghost-dark" id="btn-logout">Sign out</button>
      `;
      document.getElementById('btn-logout').addEventListener('click', handleLogout);
    } else {
      els.headerAuth.innerHTML = `
        <button type="button" class="btn btn-sm btn-ghost-dark" id="btn-open-auth">Sign in</button>
      `;
      document.getElementById('btn-open-auth').addEventListener('click', () => openAuthModal('login'));
    }
  }

  function openAuthModal(tab = 'login') {
    state.authTab = tab;
    syncAuthModalTab();
    els.authError.hidden = true;
    els.authForm.reset();
    els.authModal.hidden = false;
    setTimeout(() => els.authUsername.focus(), 20);
  }

  function closeAuthModal() {
    els.authModal.hidden = true;
    els.authError.hidden = true;
  }

  function syncAuthModalTab() {
    const isRegister = state.authTab === 'register';
    els.tabLogin.classList.toggle('is-active', !isRegister);
    els.tabRegister.classList.toggle('is-active', isRegister);
    els.tabLogin.setAttribute('aria-selected', String(!isRegister));
    els.tabRegister.setAttribute('aria-selected', String(isRegister));
    els.authTitle.textContent = isRegister ? 'Create your account' : 'Sign in to Outlier';
    els.authDisplayGroup.hidden = !isRegister;
    els.authSubmitBtn.textContent = isRegister ? 'Create account' : 'Sign in';
    els.authPassword.setAttribute('autocomplete', isRegister ? 'new-password' : 'current-password');
  }

  async function handleAuthSubmit(event) {
    event.preventDefault();
    const username = els.authUsername.value.trim();
    const displayName = els.authDisplayName.value.trim();
    const password = els.authPassword.value;

    els.authError.hidden = true;
    els.authSubmitBtn.disabled = true;

    try {
      const data = state.authTab === 'register'
        ? await API.register(username, displayName, password)
        : await API.login(username, password);

      state.player = data.player;
      renderHeaderAuth();
      closeAuthModal();
      showToast(state.authTab === 'register' ? 'Account created and signed in.' : `Signed in as ${data.player.display_name}.`);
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
      if (location.hash === '#profile') {
        renderProfileView();
      } else {
        handleRoute();
      }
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

  function formatDate(mysqlDate) {
    if (!mysqlDate) return '';
    const d = new Date(mysqlDate.replace(' ', 'T'));
    if (Number.isNaN(d.getTime())) return mysqlDate;
    return d.toLocaleDateString(undefined, { month: 'short', day: 'numeric', year: 'numeric' });
  }

  function formatSeconds(ms) {
    const sec = Math.max(0, Number(ms) || 0) / 1000;
    return `${sec.toFixed(1)}s`;
  }

  /* ---------------- View: Lobby / Play ---------------- */
  function renderLobbyView() {
    stopTimer();
    updateHeaderNav('play');

    const sample = HERO_SAMPLES[state.heroSampleIdx];
    const selectedMode = state.modes.find((m) => m.slug === state.selectedModeSlug) || state.modes[0];
    const selectedDiff = state.difficulties.find((d) => d.key === state.selectedDifficulty) || state.difficulties[1];

    const modeCardsHtml = state.modes.map((mode) => {
      const selected = mode.slug === state.selectedModeSlug;
      const metaText = mode.best_score !== null
        ? `Best ${mode.best_score}`
        : `${mode.question_count} prompts`;
      return `
        <button type="button" class="mode-card ${selected ? 'is-selected' : ''}" data-mode-slug="${escapeHtml(mode.slug)}" aria-pressed="${selected}">
          <span class="mode-icon-wrap">${Icons.get(mode.icon_key, 20)}</span>
          <span class="mode-card-title">${escapeHtml(mode.name)}</span>
          <span class="mode-card-desc">${escapeHtml(mode.description)}</span>
          <span class="mode-card-meta">
            <span>${escapeHtml(metaText)}</span>
            ${selected ? Icons.get('check', 15) : ''}
          </span>
        </button>
      `;
    }).join('');

    const diffButtonsHtml = state.difficulties.map((diff) => {
      const selected = diff.key === state.selectedDifficulty;
      return `
        <button type="button" class="diff-btn ${selected ? 'is-selected' : ''}" data-diff-key="${escapeHtml(diff.key)}" aria-pressed="${selected}">
          <span class="diff-btn-top">
            <span class="diff-name">${escapeHtml(diff.label)}</span>
            <span class="diff-mult">${escapeHtml(diff.multiplier)}x</span>
          </span>
          <span class="diff-meta">${escapeHtml(diff.time_limit_sec)}s per question${diff.show_hint ? ' · hints' : ''}${!diff.typo_tolerance ? ' · exact' : ''}</span>
        </button>
      `;
    }).join('');

    const sampleButtonsHtml = HERO_SAMPLES.map((item, idx) => `
      <button type="button" class="demo-option ${idx === state.heroSampleIdx ? 'is-selected' : ''}" data-hero-idx="${idx}" aria-pressed="${idx === state.heroSampleIdx}">
        ${escapeHtml(item.answer)}
      </button>
    `).join('');

    els.viewRoot.innerHTML = `
      <section class="hero-section">
        <div class="container hero-grid">
          <div>
            <h1 class="hero-title">Obvious gets you by. Rare wins the round.</h1>
            <p class="hero-lead">Type open-ended answers before the clock runs out. Every answer is checked and scored in PHP against MySQL by how rarely players pick it.</p>
            <div class="hero-actions">
              <button type="button" class="btn btn-primary btn-lg" id="hero-start-btn">
                Start round
                ${Icons.get('arrowRight', 18)}
              </button>
              <a href="#setup-section" class="btn btn-secondary-dark btn-lg">Pick a mode</a>
            </div>
            <dl class="hero-facts">
              <div>
                <dt>Modes</dt>
                <dd>${state.modes.length || 5}</dd>
              </div>
              <div>
                <dt>Questions</dt>
                <dd>${state.modes.reduce((sum, m) => sum + (m.question_count || 0), 0) || 40}</dd>
              </div>
              <div>
                <dt>Per round</dt>
                <dd>${state.questionsPerRound}</dd>
              </div>
            </dl>
          </div>

          <aside class="demo-card" aria-label="Interactive rarity scoring example">
            <div class="demo-card-top">
              <span class="demo-prompt">Name a country in Europe</span>
              <span class="demo-tag">Sample score</span>
            </div>
            <div class="demo-options" role="group" aria-label="Compare sample answers">
              ${sampleButtonsHtml}
            </div>
            <div class="demo-readout" id="hero-demo-readout">
              <div class="demo-readout-row">
                <span class="demo-answer-name">${escapeHtml(sample.answer)}</span>
                <span class="demo-points">${sample.score}<span class="demo-points-unit">pts</span></span>
              </div>
              <div class="demo-meter-row">
                ${renderRarityMeter(sample.score, sample.tier, { dark: true })}
                <span class="tier-badge tier-${sample.tier}">${escapeHtml(sample.tierLabel)}</span>
              </div>
              <p class="demo-meta">${escapeHtml(sample.popularity)} — ${escapeHtml(sample.note)}</p>
            </div>
          </aside>
        </div>
      </section>

      <section class="paper-section" id="setup-section">
        <div class="container">
          <div class="section-header">
            <div>
              <h2 class="section-title">Choose a mode</h2>
              <p class="section-sub">Each mode pulls five random open-ended prompts from its own MySQL question bank.</p>
            </div>
          </div>

          <div class="mode-grid" role="group" aria-label="Game modes">
            ${modeCardsHtml}
          </div>

          <div class="launch-panel">
            <div class="difficulty-group">
              <span class="difficulty-label">Difficulty level</span>
              <div class="difficulty-options" role="group" aria-label="Difficulty">
                ${diffButtonsHtml}
              </div>
            </div>

            <div class="launch-cta-wrap">
              <button type="button" class="btn btn-primary btn-lg" id="setup-start-btn">
                Play ${selectedMode ? escapeHtml(selectedMode.name) : 'round'}
                ${Icons.get('arrowRight', 18)}
              </button>
              <span class="launch-summary">
                ${selectedDiff ? escapeHtml(`${selectedDiff.label} · ${selectedDiff.time_limit_sec}s timer · ${selectedDiff.multiplier}x points`) : '5 timed questions'}
              </span>
            </div>
          </div>

          <div class="rules-strip">
            <div>
              <h3 class="rule-item-title">Rarer answers score higher</h3>
              <p class="rule-item-copy">Common answers stay valid on Easy and Medium, while rare and outlier answers score up to 99 base points before multipliers.</p>
            </div>
            <div>
              <h3 class="rule-item-title">Server-verified timing</h3>
              <p class="rule-item-copy">Accepted answers stay in MySQL and are never sent to the browser before submission. PHP tracks elapsed time and computes points.</p>
            </div>
            <div>
              <h3 class="rule-item-title">Play now or track progress</h3>
              <p class="rule-item-copy">Guests can play complete rounds immediately. Signed-in accounts save round breakdowns, personal bests, and leaderboard rankings.</p>
            </div>
          </div>
        </div>
      </section>
    `;

    els.viewRoot.querySelectorAll('[data-hero-idx]').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.heroSampleIdx = Number(btn.getAttribute('data-hero-idx'));
        renderLobbyHeroSample();
      });
    });

    els.viewRoot.querySelectorAll('[data-mode-slug]').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.selectedModeSlug = btn.getAttribute('data-mode-slug');
        renderLobbyView();
      });
    });

    els.viewRoot.querySelectorAll('[data-diff-key]').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.selectedDifficulty = btn.getAttribute('data-diff-key');
        renderLobbyView();
      });
    });

    document.getElementById('hero-start-btn').addEventListener('click', startSelectedRound);
    document.getElementById('setup-start-btn').addEventListener('click', startSelectedRound);
  }

  function renderLobbyHeroSample() {
    const sample = HERO_SAMPLES[state.heroSampleIdx];
    const readout = document.getElementById('hero-demo-readout');
    if (!readout) return;

    els.viewRoot.querySelectorAll('[data-hero-idx]').forEach((btn) => {
      const active = Number(btn.getAttribute('data-hero-idx')) === state.heroSampleIdx;
      btn.classList.toggle('is-selected', active);
      btn.setAttribute('aria-pressed', String(active));
    });

    readout.innerHTML = `
      <div class="demo-readout-row">
        <span class="demo-answer-name">${escapeHtml(sample.answer)}</span>
        <span class="demo-points">${sample.score}<span class="demo-points-unit">pts</span></span>
      </div>
      <div class="demo-meter-row">
        ${renderRarityMeter(sample.score, sample.tier, { dark: true })}
        <span class="tier-badge tier-${sample.tier}">${escapeHtml(sample.tierLabel)}</span>
      </div>
      <p class="demo-meta">${escapeHtml(sample.popularity)} — ${escapeHtml(sample.note)}</p>
    `;
  }

  async function startSelectedRound() {
    const startBtns = [
      document.getElementById('hero-start-btn'),
      document.getElementById('setup-start-btn'),
    ].filter(Boolean);
    startBtns.forEach((b) => (b.disabled = true));

    try {
      const data = await API.startGame(state.selectedModeSlug, state.selectedDifficulty);
      state.activeGame = {
        sessionToken: data.session_token,
        mode: data.mode,
        difficulty: data.difficulty,
        rules: data.rules,
        totalQuestions: data.total_questions,
        totalScore: data.total_score || 0,
        question: data.question,
        verdict: null,
      };
      location.hash = '#game';
      renderGameView();
    } catch (err) {
      showToast(err.message || 'Could not start round.');
      startBtns.forEach((b) => (b.disabled = false));
    }
  }

  /* ---------------- View: Active Game ---------------- */
  function renderGameView() {
    updateHeaderNav('play');

    if (!state.activeGame) {
      location.hash = '#play';
      return;
    }

    const g = state.activeGame;
    const q = g.question;
    const v = g.verdict;

    let verdictHtml = '';
    if (v) {
      const isOutlier = v.status === 'valid' && v.rarity_tier === 'outlier';
      const panelClass = isOutlier ? 'is-outlier' : `is-${v.status}`;
      const iconName = v.status === 'valid' ? (isOutlier ? 'star' : 'check') : 'x';

      let heading = 'Not accepted';
      let detail = `“${escapeHtml(v.submitted_text || '')}” was not on the accepted list for this prompt.`;
      if (v.status === 'valid') {
        heading = v.rarity_tier ? `${TIER_LABELS[v.rarity_tier] || 'Valid'} answer` : 'Valid answer';
        const parts = [`Matched ${escapeHtml(v.matched_answer)}.`];
        if (v.typo_corrected) parts.push('Spell-checked on this difficulty.');
        if (v.common_halved) parts.push('Common answer halved on Hard mode.');
        parts.push(`Answered in ${formatSeconds(v.time_taken_ms)}.`);
        detail = parts.join(' ');
      } else if (v.status === 'duplicate') {
        heading = 'Duplicate answer';
        detail = `You already used ${escapeHtml(v.matched_answer)} earlier in this round. Zero points awarded.`;
      } else if (v.status === 'timeout') {
        heading = 'Time ran out';
        detail = v.server_timed_out
          ? 'The server clock expired before your answer arrived. Zero points awarded.'
          : 'No answer submitted before the countdown ended. Zero points awarded.';
      }

      const meterHtml = v.status === 'valid'
        ? `
          <div class="verdict-meter-row">
            ${renderRarityMeter(v.base_rarity_score, v.rarity_tier)}
            <div class="verdict-meter-stats">
              <span>Rarity ${v.base_rarity_score}/100</span>
              ${v.popularity_pct !== null ? `<span>${Number(v.popularity_pct).toFixed(1)}% pick rate</span>` : ''}
            </div>
          </div>
        `
        : '';

      const rareHtml = (v.rare_examples && v.rare_examples.length > 0)
        ? `
          <div class="rare-examples">
            <div class="rare-examples-label">High-scoring rare answers for this prompt</div>
            <div class="rare-chip-row">
              ${v.rare_examples.map((ex) => `
                <span class="rare-chip">
                  <span>${escapeHtml(ex.answer)}</span>
                  <span class="rare-chip-score">${ex.rarity_score}</span>
                </span>
              `).join('')}
            </div>
          </div>
        `
        : '';

      verdictHtml = `
        <div class="verdict-panel ${panelClass}" role="status">
          <div class="verdict-top">
            <div class="verdict-heading-wrap">
              <span class="verdict-icon">${Icons.get(iconName, 16)}</span>
              <span class="verdict-title">${heading}</span>
            </div>
            <span class="verdict-points">+${v.points_awarded} pts</span>
          </div>
          <p class="verdict-detail">${detail}</p>
          ${meterHtml}
          ${rareHtml}
          <div class="verdict-actions">
            <button type="button" class="btn btn-dark" id="btn-next-question">
              ${v.is_complete ? 'View round results' : 'Next question'}
              ${Icons.get('arrowRight', 16)}
            </button>
          </div>
        </div>
      `;
    }

    els.viewRoot.innerHTML = `
      <section class="game-section">
        <div class="container">
          <div class="game-shell">
            <div class="game-hud">
              <div class="game-hud-left">
                <span class="hud-pill">${Icons.get(g.mode.icon_key, 15)} ${escapeHtml(g.mode.name)}</span>
                <span class="hud-pill">${escapeHtml(g.rules.label)} · ${escapeHtml(g.rules.multiplier)}x</span>
              </div>
              <div class="hud-score">
                <span class="hud-score-label">Score</span>
                <span id="hud-score-val">${g.totalScore}</span>
              </div>
            </div>

            <div class="timer-card">
              <div class="timer-row">
                <span class="question-progress tabular">Question ${q.number} of ${g.totalQuestions}</span>
                <span class="timer-readout" id="timer-readout">${v ? 'Paused' : `${q.time_limit_sec}s`}</span>
              </div>
              <div class="timer-track">
                <div class="timer-fill" id="timer-fill" style="transform: scaleX(${v ? 0 : 1});"></div>
              </div>
            </div>

            <div class="question-card">
              <h1 class="question-prompt">${escapeHtml(q.prompt)}</h1>
              ${q.hint ? `<p class="question-hint">Hint: ${escapeHtml(q.hint)}</p>` : ''}

              ${!v ? `
                <form class="answer-form" id="answer-form" autocomplete="off">
                  <label for="answer-input" class="sr-only">Your answer</label>
                  <input
                    id="answer-input"
                    class="answer-input"
                    type="text"
                    maxlength="120"
                    placeholder="Type one answer and press Enter"
                    enterkeyhint="send"
                    autocomplete="off"
                    autocorrect="off"
                    spellcheck="false"
                  >
                  <button type="submit" class="btn btn-primary btn-lg" id="btn-submit-answer">Submit</button>
                </form>
                <div class="game-help-line">
                  <span>${g.rules.typo_tolerance ? 'Minor typos are accepted on this difficulty.' : 'Hard mode requires exact or alias spelling.'}</span>
                  <button type="button" class="btn-link-subtle" id="btn-quit-round">Leave round</button>
                </div>
              ` : verdictHtml}
            </div>
          </div>
        </div>
      </section>
    `;

    if (!v) {
      const form = document.getElementById('answer-form');
      const input = document.getElementById('answer-input');
      form.addEventListener('submit', (e) => {
        e.preventDefault();
        handleSubmitAnswer(false);
      });
      document.getElementById('btn-quit-round').addEventListener('click', () => {
        stopTimer();
        state.activeGame = null;
        location.hash = '#play';
      });
      setTimeout(() => input.focus(), 20);
      startWallClockTimer(q.time_limit_sec);
    } else {
      const nextBtn = document.getElementById('btn-next-question');
      nextBtn.addEventListener('click', handleAdvanceQuestion);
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
      showToast('Type an answer before submitting.');
      return;
    }

    state.submitting = true;
    stopTimer();

    if (input) input.disabled = true;
    if (submitBtn) submitBtn.disabled = true;

    try {
      const result = await API.submitAnswer(state.activeGame.sessionToken, answerText, timedOut);
      state.activeGame.totalScore = result.total_score;
      state.activeGame.verdict = result;
      announce(
        result.status === 'valid'
          ? `${result.rarity_tier} answer. Plus ${result.points_awarded} points.`
          : `Zero points. ${result.status}.`
      );
      renderGameView();
    } catch (err) {
      showToast(err.message || 'Could not submit answer.');
      if (input) input.disabled = false;
      if (submitBtn) submitBtn.disabled = false;
    } finally {
      state.submitting = false;
    }
  }

  async function handleAdvanceQuestion() {
    if (!state.activeGame || !state.activeGame.verdict) return;
    const token = state.activeGame.sessionToken;
    const isComplete = state.activeGame.verdict.is_complete;

    if (isComplete) {
      state.activeGame = null;
      state.lastResultToken = token;
      location.hash = `#results/${token}`;
      return;
    }

    const nextBtn = document.getElementById('btn-next-question');
    if (nextBtn) nextBtn.disabled = true;

    try {
      const data = await API.nextQuestion(token);
      state.activeGame.question = data.question;
      state.activeGame.totalScore = data.total_score;
      state.activeGame.verdict = null;
      renderGameView();
    } catch (err) {
      showToast(err.message || 'Could not load next question.');
      if (nextBtn) nextBtn.disabled = false;
    }
  }

  /* ---------------- View: Results ---------------- */
  async function renderResultsView(token) {
    stopTimer();
    updateHeaderNav('results');
    els.viewRoot.innerHTML = `<div class="container loading-box">Loading round results...</div>`;

    try {
      const data = await API.getSummary(token);
      const guestBanner = data.is_guest && !state.player
        ? `
          <div class="guest-callout">
            <p><strong>Played as guest.</strong> Create an account or sign in to save future rounds and appear on the leaderboard.</p>
            <button type="button" class="btn btn-dark btn-sm" id="results-signin-btn">Sign in</button>
          </div>
        `
        : '';

      const rowsHtml = data.breakdown.map((row) => {
        const isValid = row.status === 'valid';
        const badgeClass = isValid ? `tier-${row.rarity_tier || 'common'}` : `tier-${row.status}`;
        const badgeLabel = isValid
          ? (TIER_LABELS[row.rarity_tier] || 'Valid')
          : (row.status === 'duplicate' ? 'Duplicate' : row.status === 'timeout' ? 'Timeout' : 'Invalid');

        const answerDisplay = isValid
          ? escapeHtml(row.matched_answer)
          : escapeHtml(row.submitted_text || 'No answer');

        const rarestText = (row.rarest_examples && row.rarest_examples.length > 0)
          ? `Rarest options: ${row.rarest_examples.map((ex) => `${escapeHtml(ex.answer)} (${ex.rarity_score})`).join(', ')}`
          : '';

        return `
          <article class="breakdown-row">
            <div class="breakdown-num">${String(row.question_number).padStart(2, '0')}</div>
            <div>
              <p class="breakdown-prompt">${escapeHtml(row.prompt)}</p>
              ${rarestText ? `<p class="breakdown-rarest">${rarestText}</p>` : ''}
            </div>
            <div>
              <div class="breakdown-answer-val">
                <span>${answerDisplay}</span>
                <span class="tier-badge ${badgeClass}">${badgeLabel}</span>
              </div>
              ${isValid
                ? renderRarityMeter(row.base_rarity_score, row.rarity_tier, { compact: true })
                : `<span class="meta-subtle">${formatSeconds(row.time_taken_ms)}</span>`}
            </div>
            <div class="breakdown-points">+${row.points_awarded}</div>
          </article>
        `;
      }).join('');

      els.viewRoot.innerHTML = `
        <section class="results-hero">
          <div class="container results-hero-grid">
            <div>
              ${data.is_personal_best ? `<span class="pb-pill">${Icons.get('star', 14)} New personal best</span>` : ''}
              <p class="results-kicker">${escapeHtml(data.mode.name)} · ${escapeHtml(data.difficulty_label)} (${escapeHtml(data.multiplier)}x) · ${escapeHtml(data.player_name)}</p>
              <div class="results-score-big">${data.total_score}<span class="results-score-label">points</span></div>
            </div>
            <dl class="results-stats">
              <div>
                <dt>Valid</dt>
                <dd>${data.valid_count}/${data.total_questions}</dd>
              </div>
              <div>
                <dt>Outliers</dt>
                <dd>${data.outlier_count}</dd>
              </div>
            </dl>
          </div>
        </section>

        <section class="paper-section">
          <div class="container">
            ${guestBanner}
            <div class="section-header">
              <div>
                <h2 class="section-title">Round breakdown</h2>
                <p class="section-sub">Points were computed on the server from each answer’s rarity score and difficulty multiplier.</p>
              </div>
            </div>

            <div class="breakdown-list">${rowsHtml}</div>

            <div class="results-actions">
              <button type="button" class="btn btn-primary btn-lg" id="btn-play-again">
                ${Icons.get('refresh', 17)}
                Play again
              </button>
              <a href="#play" class="btn btn-secondary-light btn-lg">Change mode</a>
              <a href="#leaderboard" class="btn btn-secondary-light btn-lg">Leaderboard</a>
            </div>
          </div>
        </section>
      `;

      const signInBtn = document.getElementById('results-signin-btn');
      if (signInBtn) {
        signInBtn.addEventListener('click', () => openAuthModal('register'));
      }

      document.getElementById('btn-play-again').addEventListener('click', () => {
        state.selectedModeSlug = data.mode.slug;
        state.selectedDifficulty = data.difficulty;
        startSelectedRound();
      });
    } catch (err) {
      els.viewRoot.innerHTML = `
        <section class="paper-section">
          <div class="container">
            <div class="empty-card">
              <h3>Could not load round summary</h3>
              <p>${escapeHtml(err.message || 'The round may have expired or belongs to another session.')}</p>
              <a href="#play" class="btn btn-primary">Back to play</a>
            </div>
          </div>
        </section>
      `;
    }
  }

  /* ---------------- View: Profile ---------------- */
  async function renderProfileView() {
    stopTimer();
    updateHeaderNav('profile');

    if (!state.player) {
      els.viewRoot.innerHTML = `
        <section class="page-hero">
          <div class="container">
            <h1 class="page-title">Player profile</h1>
            <p class="page-lead">Save your best scores, track outlier finds across all five modes, and revisit completed rounds.</p>
          </div>
        </section>
        <section class="paper-section">
          <div class="container">
            <div class="empty-card">
              <h3>Sign in to save statistics</h3>
              <p>You can still play every mode as a guest. Create an account when you want your scores saved to MySQL and ranked on the leaderboard.</p>
              <button type="button" class="btn btn-primary" id="profile-open-auth">Sign in or create account</button>
            </div>
          </div>
        </section>
      `;
      document.getElementById('profile-open-auth').addEventListener('click', () => openAuthModal('login'));
      return;
    }

    els.viewRoot.innerHTML = `<div class="container loading-box">Loading player profile...</div>`;

    try {
      const data = await API.getProfile();
      const s = data.stats;

      const modeRows = data.by_mode.map((m) => `
        <tr>
          <td><strong>${escapeHtml(m.name)}</strong></td>
          <td class="tabular">${m.rounds_played}</td>
          <td class="score-cell">${m.best_score}</td>
          <td class="tabular">${m.avg_score}</td>
          <td class="tabular">${m.outliers_found}</td>
        </tr>
      `).join('');

      const historyRows = data.recent_rounds.length > 0
        ? data.recent_rounds.map((r) => `
            <tr class="is-clickable" data-round-token="${escapeHtml(r.session_token)}">
              <td><strong>${escapeHtml(r.mode_name)}</strong></td>
              <td>${escapeHtml(r.difficulty.charAt(0).toUpperCase() + r.difficulty.slice(1))}</td>
              <td class="score-cell">${r.total_score}</td>
              <td class="tabular">${r.valid_count}/${r.total_questions}</td>
              <td class="tabular">${r.outlier_count}</td>
              <td>${escapeHtml(formatDate(r.completed_at))}</td>
            </tr>
          `).join('')
        : `<tr><td colspan="6">No completed rounds yet. Play your first round to populate history.</td></tr>`;

      els.viewRoot.innerHTML = `
        <section class="page-hero">
          <div class="container">
            <h1 class="page-title">${escapeHtml(data.player.display_name)}</h1>
            <p class="page-lead">@${escapeHtml(data.player.username)} · Member since ${escapeHtml(formatDate(data.player.created_at))}</p>
            <div class="profile-header-actions">
              <a href="#play" class="btn btn-primary btn-sm">Start a round</a>
              <a href="#leaderboard" class="btn btn-secondary-dark btn-sm">View leaderboard</a>
            </div>
          </div>
        </section>

        <section class="paper-section">
          <div class="container">
            <dl class="stats-grid">
              <div class="stat-card">
                <dt>Rounds played</dt>
                <dd>${s.games_played}</dd>
              </div>
              <div class="stat-card is-accent">
                <dt>Best round</dt>
                <dd>${s.best_score}</dd>
              </div>
              <div class="stat-card">
                <dt>Accuracy</dt>
                <dd>${s.accuracy_pct}%</dd>
              </div>
              <div class="stat-card">
                <dt>Outliers found</dt>
                <dd>${s.outliers_found}</dd>
              </div>
            </dl>

            <div class="section-header">
              <div>
                <h2 class="section-title">Performance by mode</h2>
                <p class="section-sub">Lifetime totals across all five themed question banks.</p>
              </div>
            </div>
            <div class="table-wrap">
              <table class="data-table">
                <thead>
                  <tr>
                    <th>Mode</th>
                    <th>Rounds</th>
                    <th>Best score</th>
                    <th>Average</th>
                    <th>Outliers</th>
                  </tr>
                </thead>
                <tbody>${modeRows}</tbody>
              </table>
            </div>

            <div class="section-header section-spacer">
              <div>
                <h2 class="section-title">Recent rounds</h2>
                <p class="section-sub">Select any row to inspect the full answer breakdown.</p>
              </div>
            </div>
            <div class="table-wrap">
              <table class="data-table">
                <thead>
                  <tr>
                    <th>Mode</th>
                    <th>Difficulty</th>
                    <th>Score</th>
                    <th>Valid</th>
                    <th>Outliers</th>
                    <th>Date</th>
                  </tr>
                </thead>
                <tbody>${historyRows}</tbody>
              </table>
            </div>
          </div>
        </section>
      `;

      els.viewRoot.querySelectorAll('[data-round-token]').forEach((row) => {
        row.addEventListener('click', () => {
          location.hash = `#results/${row.getAttribute('data-round-token')}`;
        });
      });
    } catch (err) {
      els.viewRoot.innerHTML = `
        <section class="paper-section">
          <div class="container">
            <div class="error-banner">${escapeHtml(err.message || 'Could not load profile.')}</div>
          </div>
        </section>
      `;
    }
  }

  /* ---------------- View: Leaderboard ---------------- */
  async function renderLeaderboardView() {
    stopTimer();
    updateHeaderNav('leaderboard');

    const tabsHtml = [
      { slug: 'all', name: 'All modes' },
      ...state.modes.map((m) => ({ slug: m.slug, name: m.name })),
    ].map((tab) => {
      const active = tab.slug === state.leaderboardMode;
      return `<button type="button" role="tab" aria-selected="${active}" class="filter-tab ${active ? 'is-active' : ''}" data-lb-mode="${escapeHtml(tab.slug)}">${escapeHtml(tab.name)}</button>`;
    }).join('');

    els.viewRoot.innerHTML = `
      <section class="page-hero">
        <div class="container">
          <h1 class="page-title">Leaderboard</h1>
          <p class="page-lead">Top completed rounds by registered players, ranked by total score, outliers found, and elapsed time.</p>
        </div>
      </section>

      <section class="paper-section">
        <div class="container">
          <div class="filter-tabs" role="tablist" aria-label="Filter leaderboard by mode">
            ${tabsHtml}
          </div>
          <div id="leaderboard-table-slot">
            <div class="loading-box">Loading rankings...</div>
          </div>
        </div>
      </section>
    `;

    els.viewRoot.querySelectorAll('[data-lb-mode]').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.leaderboardMode = btn.getAttribute('data-lb-mode');
        renderLeaderboardView();
      });
    });

    try {
      const data = await API.getLeaderboard(state.leaderboardMode);
      const slot = document.getElementById('leaderboard-table-slot');
      if (!slot) return;

      if (!data.entries || data.entries.length === 0) {
        slot.innerHTML = `
          <div class="empty-card">
            <h3>No ranked rounds yet</h3>
            <p>Sign in and complete a round in this mode to claim the top spot on the board.</p>
            <a href="#play" class="btn btn-primary">Play a round</a>
          </div>
        `;
        return;
      }

      const rows = data.entries.map((e) => `
        <tr class="is-clickable" data-round-token="${escapeHtml(e.session_token)}">
          <td><span class="rank-num ${e.rank <= 3 ? 'is-top' : ''}">#${e.rank}</span></td>
          <td><strong>${escapeHtml(e.display_name)}</strong></td>
          <td>${escapeHtml(e.mode_name)}</td>
          <td>${escapeHtml(e.difficulty.charAt(0).toUpperCase() + e.difficulty.slice(1))}</td>
          <td class="score-cell">${e.total_score}</td>
          <td class="tabular">${e.valid_count}/${e.total_questions}</td>
          <td class="tabular">${e.outlier_count}</td>
          <td class="tabular">${formatSeconds(e.total_time_ms)}</td>
        </tr>
      `).join('');

      slot.innerHTML = `
        <div class="table-wrap">
          <table class="data-table">
            <thead>
              <tr>
                <th>Rank</th>
                <th>Player</th>
                <th>Mode</th>
                <th>Difficulty</th>
                <th>Score</th>
                <th>Valid</th>
                <th>Outliers</th>
                <th>Time</th>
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
      const slot = document.getElementById('leaderboard-table-slot');
      if (slot) {
        slot.innerHTML = `<div class="error-banner">${escapeHtml(err.message || 'Could not load leaderboard.')}</div>`;
      }
    }
  }

  /* ---------------- Router & Boot ---------------- */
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
      if (state.activeGame) {
        renderGameView();
      } else {
        location.hash = '#play';
      }
      window.scrollTo(0, 0);
      return;
    }

    if (raw === 'profile') {
      renderProfileView();
      window.scrollTo(0, 0);
      return;
    }

    if (raw === 'leaderboard') {
      renderLeaderboardView();
      window.scrollTo(0, 0);
      return;
    }

    renderLobbyView();
  }

  async function init() {
    els.brandMark.innerHTML = Icons.get('brand', 18);
    els.btnCloseAuth.innerHTML = Icons.get('x', 18);

    els.btnCloseAuth.addEventListener('click', closeAuthModal);
    els.authModal.addEventListener('click', (e) => {
      if (e.target === els.authModal) closeAuthModal();
    });
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && !els.authModal.hidden) {
        closeAuthModal();
      }
    });

    els.tabLogin.addEventListener('click', () => {
      state.authTab = 'login';
      syncAuthModalTab();
    });
    els.tabRegister.addEventListener('click', () => {
      state.authTab = 'register';
      syncAuthModalTab();
    });
    els.authForm.addEventListener('submit', handleAuthSubmit);

    document.getElementById('btn-open-auth').addEventListener('click', () => openAuthModal('login'));

    try {
      const [authRes] = await Promise.all([API.getSession(), loadModes()]);
      state.player = authRes.player || null;
      renderHeaderAuth();
    } catch (err) {
      els.viewRoot.innerHTML = `
        <section class="paper-section">
          <div class="container">
            <div class="error-banner">
              Could not reach the PHP/MySQL backend: ${escapeHtml(err.message)}. Start MySQL and run <code>database/setup.php</code>.
            </div>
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
