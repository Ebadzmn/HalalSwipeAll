/* HalalSwipe Barakah Room: guest Wali join page.
 * Flow: invite link (?token=) -> email OTP -> meeting-scoped Wali token -> Agora group video.
 * No account is needed. The invite token is moved out of the URL right away.
 */
(function () {
  'use strict';

  var API = '/api/v1/roadmap/barakah-room';
  var SESSION_KEY = 'barakah_wali_session';
  var INVITE_KEY = 'barakah_wali_invite';

  var $ = function (id) { return document.getElementById(id); };
  var steps = ['step-request', 'step-verify', 'step-room', 'step-message'];

  var state = {
    inviteToken: null,
    session: null, // { waliAccessToken, meetingId, waliName }
    client: null,
    micTrack: null,
    camTrack: null,
    micOn: true,
    camOn: true,
    resendTimer: null,
  };

  function show(id) {
    steps.forEach(function (s) { $(s).hidden = s !== id; });
  }

  function showMessage(title, body, canRejoin) {
    $('msg-title').textContent = title;
    $('msg-body').textContent = body;
    $('btn-rejoin').hidden = !canRejoin;
    show('step-message');
  }

  function formatWhen(iso, durationMin) {
    if (!iso) return '';
    var d = new Date(iso);
    if (isNaN(d.getTime())) return '';
    var text = d.toLocaleString(undefined, {
      weekday: 'long', day: 'numeric', month: 'long', hour: 'numeric', minute: '2-digit',
    });
    return text + (durationMin ? ' · ' + durationMin + ' min' : '');
  }

  function api(path, opts) {
    opts = opts || {};
    var headers = { 'Content-Type': 'application/json' };
    if (opts.bearer) headers.Authorization = 'Bearer ' + opts.bearer;
    return fetch(API + path, {
      method: opts.method || 'GET',
      headers: headers,
      body: opts.body ? JSON.stringify(opts.body) : undefined,
      credentials: 'omit',
    }).then(function (res) {
      return res.json().catch(function () { return {}; }).then(function (json) {
        if (!res.ok || json.success === false) {
          var err = new Error(json.message || ('Request failed (' + res.status + ')'));
          err.status = res.status;
          throw err;
        }
        return json.data || json;
      });
    });
  }

  function saveSession(s) {
    state.session = s;
    try { sessionStorage.setItem(SESSION_KEY, JSON.stringify(s)); } catch (e) { /* private mode */ }
  }

  function loadSession() {
    try {
      var raw = sessionStorage.getItem(SESSION_KEY);
      return raw ? JSON.parse(raw) : null;
    } catch (e) { return null; }
  }

  function clearSession() {
    state.session = null;
    try { sessionStorage.removeItem(SESSION_KEY); } catch (e) { /* ignore */ }
  }

  // ---------- Step 1: request code ----------
  function requestCode() {
    $('btn-request').disabled = true;
    $('btn-resend').disabled = true;
    $('request-error').textContent = '';
    $('verify-error').textContent = '';

    return api('/wali/request-otp', { method: 'POST', body: { inviteToken: state.inviteToken } })
      .then(function (data) {
        $('masked-email').textContent = data.maskedEmail || 'your email';
        var when = formatWhen(data.scheduledAt, data.durationMin);
        if (when) { $('meeting-when').textContent = 'Meeting: ' + when; $('meeting-when').hidden = false; }
        show('step-verify');
        $('otp').focus();
        startResendCountdown(data.resendAfterSeconds || 60);
      })
      .catch(function (err) {
        // A code was sent very recently (e.g. page refresh): let them type it.
        if (/please wait/i.test(err.message)) {
          if (!$('masked-email').textContent) $('masked-email').textContent = 'your email';
          show('step-verify');
          $('verify-error').textContent = err.message;
          var m = err.message.match(/(\d+)/);
          startResendCountdown(m ? parseInt(m[1], 10) : 60);
          return;
        }
        handleFatal(err, 'request-error', 'btn-request');
      });
  }

  function startResendCountdown(seconds) {
    clearInterval(state.resendTimer);
    var left = seconds;
    var btn = $('btn-resend');
    btn.disabled = true;
    btn.textContent = 'Resend code in ' + left + 's';
    state.resendTimer = setInterval(function () {
      left -= 1;
      if (left <= 0) {
        clearInterval(state.resendTimer);
        btn.disabled = false;
        btn.textContent = 'Resend code';
      } else {
        btn.textContent = 'Resend code in ' + left + 's';
      }
    }, 1000);
  }

  function handleFatal(err, errorElId, btnId) {
    if (err.status === 401 || err.status === 403 || err.status === 404) {
      showMessage('This invitation cannot be used', err.message + ' Please ask the family member who invited you to send a new invitation.', false);
      return;
    }
    $(errorElId).textContent = err.message || 'Something went wrong. Please try again.';
    if (btnId) $(btnId).disabled = false;
  }

  // ---------- Step 2: verify ----------
  function verifyCode(ev) {
    ev.preventDefault();
    var otp = $('otp').value.replace(/\D/g, '');
    if (otp.length !== 6) {
      $('verify-error').textContent = 'Please enter the 6-digit code from your email.';
      return;
    }
    $('btn-verify').disabled = true;
    $('verify-error').textContent = '';

    api('/wali/verify-otp', { method: 'POST', body: { inviteToken: state.inviteToken, otp: otp } })
      .then(function (data) {
        saveSession({ waliAccessToken: data.waliAccessToken, meetingId: String(data.meetingId), waliName: data.waliName });
        try { sessionStorage.removeItem(INVITE_KEY); } catch (e) { /* ignore */ }
        return joinRoom(data);
      })
      .catch(function (err) {
        $('btn-verify').disabled = false;
        if (err.status === 401 && /invalid verification code/i.test(err.message)) {
          $('verify-error').textContent = 'That code is not correct. Please check and try again.';
          $('otp').select();
          return;
        }
        if (/too many|expired/i.test(err.message)) {
          $('verify-error').textContent = err.message;
          return;
        }
        handleFatal(err, 'verify-error', 'btn-verify');
      });
  }

  // ---------- Room ----------
  function fetchJoinData() {
    return api('/token/' + encodeURIComponent(state.session.meetingId), { bearer: state.session.waliAccessToken });
  }

  function ensureTile(uid, label) {
    var id = 'tile-' + uid;
    var el = $(id);
    if (!el) {
      el = document.createElement('div');
      el.className = 'tile';
      el.id = id;
      var tag = document.createElement('span');
      tag.className = 'tile-label';
      tag.textContent = label || 'Participant';
      el.appendChild(tag);
      $('grid').appendChild(el);
    }
    return el;
  }

  function removeTile(uid) {
    var el = $('tile-' + uid);
    if (el) el.remove();
  }

  function updateStatus() {
    if (!state.client) return;
    var others = state.client.remoteUsers.length;
    $('room-status').textContent = others === 0
      ? 'You are in the room. Waiting for the others to join…'
      : others + ' other ' + (others === 1 ? 'person' : 'people') + ' in the room';
  }

  function joinRoom(data) {
    if (typeof AgoraRTC === 'undefined') {
      showMessage('Video could not load', 'Please reload the page, or try a different browser (Chrome, Safari or Edge).', true);
      return Promise.resolve();
    }
    if (!data.appId) {
      showMessage('Video is not available', 'The video service is not configured. Please contact HalalSwipe support.', false);
      return Promise.resolve();
    }

    show('step-room');
    $('room-when').textContent = formatWhen(data.scheduledAt, data.durationMin);
    $('room-status').textContent = 'Connecting…';

    try { AgoraRTC.setLogLevel(3); } catch (e) { /* ignore */ }
    var client = AgoraRTC.createClient({ mode: 'rtc', codec: 'vp8' });
    state.client = client;

    client.on('user-published', function (user, mediaType) {
      client.subscribe(user, mediaType).then(function () {
        if (mediaType === 'video') {
          var tile = ensureTile(user.uid, 'Participant');
          tile.classList.remove('empty');
          user.videoTrack.play(tile);
        } else if (mediaType === 'audio') {
          ensureTile(user.uid, 'Participant');
          user.audioTrack.play();
        }
        updateStatus();
      }).catch(function () { /* ignore single-track failure */ });
    });

    client.on('user-joined', function (user) {
      var tile = ensureTile(user.uid, 'Participant');
      if (!user.hasVideo) tile.classList.add('empty');
      updateStatus();
    });

    client.on('user-unpublished', function (user, mediaType) {
      if (mediaType === 'video') {
        var tile = $('tile-' + user.uid);
        if (tile) tile.classList.add('empty');
      }
    });

    client.on('user-left', function (user) {
      removeTile(user.uid);
      updateStatus();
    });

    client.on('token-privilege-will-expire', function () {
      fetchJoinData()
        .then(function (fresh) { return client.renewToken(fresh.token); })
        .catch(function () { /* will surface on expiry */ });
    });

    client.on('token-privilege-did-expire', function () {
      leaveRoom(true, 'Your session ended', 'The meeting time is over or your access expired.');
    });

    return client.join(data.appId, data.channelName, data.token || null, null)
      .then(function () {
        return AgoraRTC.createMicrophoneAndCameraTracks()
          .catch(function () {
            // No camera / denied: try audio only, then view-only.
            return AgoraRTC.createMicrophoneAudioTrack()
              .then(function (mic) { return [mic, null]; })
              .catch(function () { return [null, null]; });
          });
      })
      .then(function (tracks) {
        state.micTrack = tracks[0];
        state.camTrack = tracks[1];
        var toPublish = tracks.filter(Boolean);
        if (state.camTrack) state.camTrack.play($('tile-local'));
        else $('tile-local').classList.add('empty');
        if (!state.micTrack) { $('btn-mic').disabled = true; }
        if (!state.camTrack) { $('btn-cam').disabled = true; }
        if (toPublish.length === 0) {
          $('room-status').textContent = 'Joined without camera or microphone (permission denied).';
          return;
        }
        return client.publish(toPublish);
      })
      .then(updateStatus)
      .catch(function (err) {
        leaveRoom(false);
        showMessage('Could not join the room', (err && err.message) || 'Please check your connection and try again.', true);
      });
  }

  function leaveRoom(showDone, title, body) {
    var client = state.client;
    state.client = null;
    [state.micTrack, state.camTrack].forEach(function (t) {
      if (t) { try { t.stop(); t.close(); } catch (e) { /* ignore */ } }
    });
    state.micTrack = null;
    state.camTrack = null;
    Array.prototype.slice.call(document.querySelectorAll('.tile:not(.local)')).forEach(function (n) { n.remove(); });
    $('tile-local').classList.remove('empty');
    $('tile-local').querySelectorAll('div, video').forEach(function (n) { n.remove(); });
    $('btn-mic').disabled = false; $('btn-cam').disabled = false;
    $('btn-mic').setAttribute('aria-pressed', 'false'); $('btn-cam').setAttribute('aria-pressed', 'false');
    state.micOn = true; state.camOn = true;
    var p = client ? client.leave().catch(function () {}) : Promise.resolve();
    if (showDone) {
      p.then(function () {
        showMessage(title || 'You left the room', body || 'JazakAllahu khayran for joining. You can rejoin while the meeting is still running.', true);
      });
    }
    return p;
  }

  function rejoin() {
    if (!state.session) {
      showMessage('Please open your invitation link again', 'For your security, rejoining needs the original email link.', false);
      return;
    }
    $('btn-rejoin').disabled = true;
    fetchJoinData()
      .then(function (data) { $('btn-rejoin').disabled = false; return joinRoom(data); })
      .catch(function (err) {
        $('btn-rejoin').disabled = false;
        if (err.status === 401) {
          clearSession();
          showMessage('Your access has expired', 'Please open the invitation link from your email again to get a new code.', false);
          return;
        }
        showMessage('Could not rejoin', err.message, err.status !== 403);
      });
  }

  // ---------- Wiring ----------
  $('btn-request').addEventListener('click', requestCode);
  $('btn-resend').addEventListener('click', requestCode);
  $('form-verify').addEventListener('submit', verifyCode);
  $('btn-rejoin').addEventListener('click', rejoin);
  $('btn-leave').addEventListener('click', function () { leaveRoom(true); });
  $('btn-mic').addEventListener('click', function () {
    if (!state.micTrack) return;
    state.micOn = !state.micOn;
    state.micTrack.setEnabled(state.micOn);
    this.setAttribute('aria-pressed', String(!state.micOn));
  });
  $('btn-cam').addEventListener('click', function () {
    if (!state.camTrack) return;
    state.camOn = !state.camOn;
    state.camTrack.setEnabled(state.camOn);
    this.setAttribute('aria-pressed', String(!state.camOn));
    $('tile-local').classList.toggle('empty', !state.camOn);
  });
  window.addEventListener('beforeunload', function () { if (state.client) state.client.leave(); });

  // ---------- Boot ----------
  (function boot() {
    var params = new URLSearchParams(window.location.search);
    var urlToken = params.get('token');
    if (urlToken) {
      try { sessionStorage.setItem(INVITE_KEY, urlToken); } catch (e) { /* ignore */ }
      // Keep the secret out of history, screenshots and shared URLs.
      history.replaceState(null, '', window.location.pathname);
    }
    var stored = null;
    try { stored = sessionStorage.getItem(INVITE_KEY); } catch (e) { /* ignore */ }
    state.inviteToken = urlToken || stored;
    state.session = loadSession();

    if (state.session && !urlToken) {
      showMessage('Welcome back', 'You are verified for this meeting. Tap below to enter the room.', true);
      return;
    }
    if (!state.inviteToken) {
      showMessage('Invitation link needed', 'Please open the "Join Barakah Room" link from your invitation email.', false);
      return;
    }
    show('step-request');
  })();
})();
