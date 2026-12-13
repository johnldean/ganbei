#!/bin/sh
# Build a standalone browser snippet for the upstream release without transfer.js.
set -eu
cd "$(dirname "$0")/.."
cat <<'JS'
(async () => {
  if (location.origin !== 'https://ganbei.davy.computer' || !window.Ganbei)
    throw Error('Open Ganbei on Davy’s site first.');
  if (document.getElementById('importPrefs')) return;
  const G = window.Ganbei;
  const state = await G.load();
  if (!state.profile || !document.getElementById('onboard').hidden)
    throw Error('Finish setup or open a night first.');
JS
cat transfer.js
cat <<'JS'
  const row = document.createElement('div');
  row.className = 'row';
  row.innerHTML = '<button id="exportPrefs">Export settings</button><button id="importPrefs">Import settings</button>';
  document.getElementById('drawer').prepend(row);
  window.wireTransfer({
    getState: () => state,
    async persist() {
      const current = await G.load();
      const { theme, lastType, meal, vibe, zone } = state.prefs;
      Object.assign(current.prefs, { theme, lastType, meal, vibe, zone });
      current.profile = state.profile;
      await G.save(current);
    },
    setTheme() {}, fillDrawer() {}, refresh() { location.reload(); },
  });
  if (document.getElementById('drawer').hidden) document.getElementById('logoBtn').click();
})();
JS
