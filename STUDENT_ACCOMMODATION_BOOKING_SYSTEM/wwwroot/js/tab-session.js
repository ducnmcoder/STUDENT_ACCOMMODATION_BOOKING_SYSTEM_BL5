(() => {
    'use strict';
    const script = document.currentScript;
    if (!script) return;

    const { tabSession, appBase = '', tabPath = '/', tabEntry } = script.dataset;
    const storageKey = `SABS.TabSession:${appBase}`;
    const validId = value => /^[a-f0-9]{32}$/i.test(value || '');
    const newId = () => crypto.randomUUID().replaceAll('-', '');
    let sessionId;
    try {
        const saved = sessionStorage.getItem(storageKey);
        sessionId = validId(saved) ? saved : tabEntry === 'true' ? tabSession : newId();
        sessionStorage.setItem(storageKey, sessionId);
    } catch {
        // Cookie paths still isolate separately opened localhost URLs if storage is disabled.
        sessionId = tabSession;
    }

    const goToSession = id => {
        try { sessionStorage.setItem(storageKey, id); } catch { /* Storage may be disabled. */ }
        window.location.replace(`${appBase}/tabs/${id}${tabPath}${window.location.hash}`);
    };

    if (tabEntry === 'true' || sessionId !== tabSession) {
        document.documentElement.inert = true;
        goToSession(sessionId);
        return;
    }

    // Duplicating a tab may copy sessionStorage. Only one live document owns an ID.
    // Release on navigation, and reacquire when restoring a page from the back/forward cache.
    if (!navigator.locks) return;
    let release;
    let leaving = false;
    const claimSession = () => {
        document.documentElement.inert = true;
        navigator.locks.request(`SABS.TabOwner:${appBase}:${sessionId}`, { ifAvailable: true }, lock => {
            if (leaving) return;
            if (!lock) {
                goToSession(newId());
                return;
            }
            document.documentElement.inert = false;
            return new Promise(resolve => { release = resolve; });
        }).catch(() => { document.documentElement.inert = false; });
    };
    window.addEventListener('pagehide', () => {
        leaving = true;
        release?.();
        release = undefined;
    });
    window.addEventListener('pageshow', event => {
        if (!event.persisted) return;
        leaving = false;
        claimSession();
    });
    claimSession();
})();
