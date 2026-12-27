/* Thin fetch wrapper for the Outlier PHP JSON API. */
window.OutlierAPI = (function () {
  async function request(url, options = {}) {
    const config = {
      credentials: 'same-origin',
      headers: {
        Accept: 'application/json',
        ...(options.body ? { 'Content-Type': 'application/json' } : {}),
        ...(options.headers || {}),
      },
      ...options,
    };

    const res = await fetch(url, config);
    let data = {};
    try {
      data = await res.json();
    } catch {
      data = {};
    }

    if (!res.ok) {
      const err = new Error(data.error || `Request failed (${res.status}).`);
      err.status = res.status;
      err.payload = data;
      throw err;
    }

    return data;
  }

  return {
    getSession() {
      return request('api/auth.php');
    },
    register(username, displayName, password) {
      return request('api/auth.php', {
        method: 'POST',
        body: JSON.stringify({
          action: 'register',
          username,
          display_name: displayName,
          password,
        }),
      });
    },
    login(username, password) {
      return request('api/auth.php', {
        method: 'POST',
        body: JSON.stringify({ action: 'login', username, password }),
      });
    },
    logout() {
      return request('api/auth.php', {
        method: 'POST',
        body: JSON.stringify({ action: 'logout' }),
      });
    },
    getModes() {
      return request('api/modes.php');
    },
    startGame(modeSlug, difficulty) {
      return request('api/game.php', {
        method: 'POST',
        body: JSON.stringify({
          action: 'start',
          mode_slug: modeSlug,
          difficulty,
        }),
      });
    },
    submitAnswer(sessionToken, answer, timedOut = false, checkAutocorrect = false) {
      return request('api/game.php', {
        method: 'POST',
        body: JSON.stringify({
          action: 'answer',
          session_token: sessionToken,
          answer,
          timed_out: timedOut,
          check_autocorrect: checkAutocorrect,
        }),
      });
    },
    suggestAnswers(sessionToken, query) {
      return request('api/game.php', {
        method: 'POST',
        body: JSON.stringify({
          action: 'suggest',
          session_token: sessionToken,
          query,
        }),
      });
    },
    nextQuestion(sessionToken) {
      return request('api/game.php', {
        method: 'POST',
        body: JSON.stringify({
          action: 'next',
          session_token: sessionToken,
        }),
      });
    },
    getSummary(token) {
      return request(`api/game.php?action=summary&token=${encodeURIComponent(token)}`);
    },
    getProfile() {
      return request('api/profile.php?view=profile');
    },
    getLeaderboard(modeSlug = 'all') {
      return request(`api/profile.php?view=leaderboard&mode=${encodeURIComponent(modeSlug)}`);
    },
  };
})();
