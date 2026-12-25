/* Browser shell: detect updates without interrupting a running campaign. */
(() => {
  'use strict';
  const build = document.currentScript.dataset.build;
  if (!/^[0-9a-f]{40}$/.test(build) || !('serviceWorker' in navigator)) return;
  const sw = navigator.serviceWorker;
  const box = document.getElementById('sd-update');
  const notice = document.getElementById('sd-update-text');
  const button = document.getElementById('sd-update-apply');
  const dismiss = document.getElementById('sd-update-dismiss');
  const origin = new URL('./', location.href);
  let registration, remote = '', lastCheck = 0, checking = false;
  let dismissed = '', pending = false;
  const seen = new WeakSet();
  const workerBuild = new WeakMap();
  const changed = () => Boolean(remote && remote !== build);
  const ready = () => registration && registration.waiting &&
    changed() && workerBuild.get(registration.waiting) === remote;
  function show(message, canApply = true) {
    notice.textContent = message;
    button.disabled = !canApply;
    box.hidden = false;
  }
  function signal() {
    if (pending) return;
    if (!changed() || dismissed === remote) {
      box.hidden = true;
      return;
    }
    show(ready() ? '새 버전 준비 완료 · 게임을 저장한 후 적용하세요.' :
      '새 버전이 있습니다 · 다운로드 확인 후 적용할 수 있습니다.');
  }
  // A waiting worker alone may be this very build on first installation.
  // Verify its own build stamp against the independently fetched marker.
  function identify(worker) {
    if (!worker || workerBuild.has(worker)) return Promise.resolve();
    return new Promise(resolve => {
      const channel = new MessageChannel();
      const done = () => { clearTimeout(timer); channel.port1.close(); resolve(); };
      const timer = setTimeout(done, 2000);
      channel.port1.onmessage = event => {
        const value = event.data && event.data.build;
        if (/^[0-9a-f]{40}$/.test(value)) workerBuild.set(worker, value);
        done();
      };
      try { worker.postMessage('sd-build-id', [channel.port2]); }
      catch (_) { done(); }
    });
  }
  function watch(worker) {
    if (!worker || seen.has(worker)) return;
    seen.add(worker);
    worker.addEventListener('statechange', signal);
  }
  function watchRegistration(reg) {
    if (!reg) return;
    if (registration !== reg) {
      registration = reg;
      reg.addEventListener('updatefound', () => watch(reg.installing));
    }
    watch(reg.installing);
    watch(reg.waiting);
    signal();
  }
  async function check(force = false) {
    if (checking || (!force && Date.now() - lastCheck < 120000)) return;
    checking = true;
    lastCheck = Date.now();
    try {
      // A normal browser update check; a network failure never reloads the game.
      const reg = await sw.getRegistration(origin.href);
      watchRegistration(reg);
      if (reg) await reg.update().catch(() => {});
      const response = await fetch(new URL('build-commit.txt', origin), {cache:'no-store'});
      const value = response.ok ? (await response.text()).trim() : '';
      remote = /^[0-9a-f]{40}$/.test(value) ? value : '';
      if (changed()) await identify(registration && registration.waiting);
    } catch (_) {
      // Offline play stays untouched; an unverifiable marker is not an update.
      remote = '';
    } finally { checking = false; signal(); }
  }
  async function apply() {
    if (pending || checking || !changed()) return;
    dismissed = '';
    await check(true);
    if (!changed()) return;
    if (!ready()) {
      show('새 버전 다운로드를 아직 확인하지 못했습니다. 게임을 저장한 후 다시 시도하거나 모든 게임 창을 닫고 다시 여세요.');
      return;
    }
    const target = registration.waiting;
    if (!window.confirm('게임을 저장하셨나요? 확인하면 이 화면만 새 버전으로 다시 열립니다. 다른 게임 창은 먼저 닫아주세요.')) return;
    if (!ready() || target !== registration.waiting) return;
    pending = true;
    show('새 버전을 적용하는 중…', false);
    const channel = new MessageChannel();
    let accepted = false, stopped = false;
    function stop(message) {
      if (stopped) return;
      stopped = true;
      pending = false;
      clearTimeout(timer);
      channel.port1.close();
      target.removeEventListener('statechange', activated);
      if (message) show(message);
    }
    function activated() {
      if (accepted && target.state === 'activated' && !stopped) {
        stop('');
        location.reload(); // only after explicit confirmation, only this client
      }
    }
    const timer = setTimeout(() => stop('갱신을 확인하지 못했습니다. 게임을 닫았다가 다시 열거나 다시 시도하세요.'), 15000);
    target.addEventListener('statechange', activated);
    channel.port1.onmessage = event => {
      if (event.data && event.data.status === 'approved') {
        accepted = true;
        activated();
      } else stop('다른 게임 창을 먼저 닫고 저장한 후 다시 시도하세요.');
    };
    try { target.postMessage('sd-safe-update', [channel.port2]); }
    catch (_) { stop('갱신을 요청하지 못했습니다. 잠시 후 다시 시도하세요.'); }
  }
  button.addEventListener('click', apply);
  dismiss.addEventListener('click', () => {
    dismissed = remote;
    box.hidden = true;
  });
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'visible') check();
  });
  window.addEventListener('online', () => check(true));
  // No forced reload or claim when a worker changes during normal gameplay.
  sw.addEventListener('controllerchange', signal);
  // Keep registration in the same Godot scope; no storage or cache deletion.
  sw.register(new URL('index.service.worker.js', origin), {scope:origin.href, updateViaCache:'none'})
    .then(watchRegistration).catch(() => {});
  check(true);
  setInterval(() => {
    if (document.visibilityState === 'visible') check();
  }, 300000);
})();
