// The minimap moves and changes size with the screen: ZexM gives its four edges (in hundredths of the height).
addEventListener('message', ({ data }) => { if (data?.action === 'carte') for (const k of ['g', 'd', 'b', 'h', 'pousse']) if (k in data) document.documentElement.style.setProperty('--' + k, data[k] + 'vh'); });
const MICRO = { near: '<svg viewBox="5.500 2 13 20"><path d="M12 2a3.600 3.600 0 0 0-3.600 3.600v5.800a3.600 3.600 0 0 0 7.200 0V5.600A3.600 3.600 0 0 0 12 2ZM5.500 10.500v1a6.500 6.500 0 0 0 5.400 6.400V22h2.200v-4.100a6.500 6.500 0 0 0 5.400-6.400v-1h-2v1a4.500 4.500 0 0 1-9 0v-1Z"/></svg>',
  radio: '<svg viewBox="5.500 2 13 20"><path fill-rule="evenodd" d="M8 2h2v5h6a2 2 0 0 1 2 2v11a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2ZM8.500 9.500v3.500h7V9.500Z"/></svg>',
  phone: '<svg viewBox="5.500 2 13 20"><path fill-rule="evenodd" d="M8.200 2h7.600A2.200 2.200 0 0 1 18 4.200v15.600a2.200 2.200 0 0 1-2.200 2.200H8.200A2.200 2.200 0 0 1 6 19.800V4.200A2.200 2.200 0 0 1 8.200 2ZM8.300 5v12h7.400V5Z"/></svg>' };
// The voice is the same everywhere, with or without the HUD: { range: 0 to 3, talking, icon }.
function voix(e, v) {
  const icon = MICRO[v?.icon] ? v.icon : 'near'; if (e.dataset.icon !== icon) { e.dataset.icon = icon; e.innerHTML = MICRO[icon] + '<i></i><i></i><i></i>'; }
  e.classList.toggle('talking', !!v?.talking); e.classList.toggle('cut', v?.range === 0); e.querySelectorAll('i').forEach((b, n) => b.classList.toggle('on', n < (v?.range || 0)));
}
