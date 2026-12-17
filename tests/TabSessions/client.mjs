import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { randomUUID } from 'node:crypto';
import vm from 'node:vm';

const source = readFileSync(new URL('../../STUDENT_ACCOMMODATION_BOOKING_SYSTEM/wwwroot/js/tab-session.js', import.meta.url), 'utf8');
const owners = new Map();
const storageKey = 'SABS.TabSession:';
const settle = () => new Promise(resolve => setImmediate(resolve));
const storage = values => ({
    values: new Map(values),
    getItem(key) { return this.values.get(key) ?? null; },
    setItem(key, value) { this.values.set(key, value); }
});

function page({ sessionStorage = storage(), id = 'a'.repeat(32), entry = false, path = '/', hash = '', appBase = '' } = {}) {
    const redirects = [];
    const handlers = new Map();
    const document = {
        currentScript: { dataset: { tabSession: id, tabEntry: String(entry), tabPath: path, appBase } },
        documentElement: { inert: false }
    };
    const window = {
        location: { hash, replace: url => redirects.push(url) },
        addEventListener(name, callback) { handlers.set(name, callback); }
    };
    const navigator = { locks: {
        request(name, options, callback) {
            assert.equal(options.ifAvailable, true);
            if (owners.has(name)) return Promise.resolve(callback(null));
            const owner = {};
            owners.set(name, owner);
            return Promise.resolve(callback({ name })).finally(() => {
                if (owners.get(name) === owner) owners.delete(name);
            });
        }
    } };
    vm.runInNewContext(source, { document, window, navigator, sessionStorage, crypto: { randomUUID } });
    return { sessionStorage, redirects, document, event: (name, detail = {}) => handlers.get(name)?.(detail) };
}

const firstStorage = storage();
const secondStorage = storage();
const firstEntry = page({ entry: true, sessionStorage: firstStorage, id: '1'.repeat(32) });
const secondEntry = page({ entry: true, sessionStorage: secondStorage, id: '2'.repeat(32) });
assert.equal(firstEntry.redirects[0], '/tabs/' + '1'.repeat(32) + '/');
assert.equal(secondEntry.redirects[0], '/tabs/' + '2'.repeat(32) + '/');
assert.notEqual(firstStorage.getItem(storageKey), secondStorage.getItem(storageKey));
console.log('PASS opening the same localhost in fresh tabs selects independent sessions');

const first = page({ sessionStorage: firstStorage, id: '1'.repeat(32), path: '/admin' });
await settle();
assert.equal(first.redirects.length, 0);
assert.equal(first.document.documentElement.inert, false);
const pasted = page({ id: '1'.repeat(32), path: '/admin?filter=all', hash: '#details' });
assert.notEqual(pasted.sessionStorage.getItem(storageKey), firstStorage.getItem(storageKey));
assert.equal(pasted.redirects[0], `/tabs/${pasted.sessionStorage.getItem(storageKey)}/admin?filter=all#details`);
console.log('PASS pasting an existing tab URL into a fresh tab starts its own session');

const duplicate = page({ sessionStorage: storage(firstStorage.values), id: '1'.repeat(32), path: '/admin' });
await settle();
assert.notEqual(duplicate.sessionStorage.getItem(storageKey), firstStorage.getItem(storageKey));
assert.equal(duplicate.redirects[0], `/tabs/${duplicate.sessionStorage.getItem(storageKey)}/admin`);
assert.equal(duplicate.document.documentElement.inert, true);
assert.equal(first.redirects.length, 0);
console.log('PASS duplicated tab storage is separated without changing the original tab');

first.event('pagehide');
await settle();
const reloaded = page({ sessionStorage: firstStorage, id: '1'.repeat(32), path: '/admin' });
await settle();
assert.equal(reloaded.redirects.length, 0);
assert.equal(reloaded.document.documentElement.inert, false);
console.log('PASS reloading keeps the account session and permits interaction');

reloaded.event('pagehide');
await settle();
const reopenedRoot = page({ entry: true, sessionStorage: firstStorage, id: '3'.repeat(32), path: '/login' });
assert.equal(reopenedRoot.redirects[0], '/tabs/' + '1'.repeat(32) + '/login');
console.log('PASS reopening localhost in the same tab keeps its existing session');

const nextPage = page({ sessionStorage: firstStorage, id: '1'.repeat(32), path: '/admin/rooms' });
await settle();
nextPage.event('pagehide');
await settle();
reloaded.event('pageshow', { persisted: true });
await settle();
assert.equal(reloaded.redirects.length, 0);
assert.equal(reloaded.document.documentElement.inert, false);
console.log('PASS restoring a page using Back/Forward reacquires its own session');
reloaded.event('pagehide');
await settle();

const invalid = page({ entry: true, sessionStorage: storage([[storageKey, '../not-an-id']]), id: '4'.repeat(32) });
assert.equal(invalid.redirects[0], '/tabs/' + '4'.repeat(32) + '/');
const subApp = page({ entry: true, appBase: '/booking', id: '5'.repeat(32), path: '/login?returnUrl=%2Fstudent' });
assert.equal(subApp.redirects[0], '/booking/tabs/' + '5'.repeat(32) + '/login?returnUrl=%2Fstudent');
console.log('PASS invalid stored IDs and application base paths are handled');

const blockedStorage = { getItem() { throw new Error('blocked'); }, setItem() { throw new Error('blocked'); } };
const fallback = page({ sessionStorage: blockedStorage, id: '6'.repeat(32), entry: true });
assert.equal(fallback.redirects[0], '/tabs/' + '6'.repeat(32) + '/');
console.log('PASS disabled sessionStorage does not cause a redirect loop');
assert.equal(owners.size, 0);
console.log('All client tab-session checks passed.');
