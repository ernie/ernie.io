(() => {
  const root = document.documentElement;
  const stage = document.querySelector('.stage');
  const orb = document.querySelector('.orb');
  const system = matchMedia('(prefers-color-scheme: dark)');
  const still = matchMedia('(prefers-reduced-motion: reduce)');
  const skies = [...document.querySelectorAll('meta[name="theme-color"]')];
  const colors = { light: '#d3e9ec', dark: '#081a2b' };
  const bands = ['--sky-high', '--sky-mid', '--sky-low'];
  const passing = {
    dark: [
      [0.22, '#9db4cf', '#f6b295', '#ff9161'],
      [0.52, '#3a4475', '#9c5c88', '#ee8068'],
      [0.78, '#152649', '#3d3c6b', '#8a5677'],
    ],
    light: [
      [0.28, '#1b3358', '#50638f', '#c99a9f'],
      [0.68, '#86c5e4', '#b9e0ee', '#e2f3f1'],
      [0.84, '#a9d6e8', '#dcecea', '#fbe6c6'],
    ],
  };
  const setting = 1000;
  const arriving = 1800;
  let turning = false;

  const current = () => root.dataset.theme || (system.matches ? 'dark' : 'light');

  const tint = () => {
    if (root.dataset.theme) skies.forEach((sky) => { sky.content = colors[root.dataset.theme]; });
  };

  const change = (theme) => {
    root.dataset.theme = theme;
    tint();
    try { localStorage.setItem('theme', theme); } catch (e) {}
  };

  const slant = Math.tan(26.14 * Math.PI / 180);
  const along = (drop) => `translate(${Math.round(drop * slant)}px, ${Math.round(drop)}px)`;
  const west = () => along(stage.getBoundingClientRect().bottom - orb.getBoundingClientRect().top);
  const overhead = () => along(stage.getBoundingClientRect().top - orb.getBoundingClientRect().bottom);

  const fade = (theme) => {
    const now = getComputedStyle(stage);
    const sky = (offset, colors) => ({ offset, ...Object.fromEntries(bands.map((band, i) => [band, colors[i]])) });
    const start = sky(0, bands.map((band) => now.getPropertyValue(band)));
    stage.animate([start, ...passing[theme].map(([offset, ...colors]) => sky(offset, colors))], { duration: setting + arriving, easing: 'cubic-bezier(0.25, 0.1, 0.75, 0.9)' });
  };

  const turn = async () => {
    if (turning) return;
    const theme = current() === 'dark' ? 'light' : 'dark';
    if (still.matches) return change(theme);

    turning = true;
    fade(theme);
    const set = orb.animate({ transform: ['none', west()] }, { duration: setting, easing: 'ease-in', fill: 'forwards' });
    await set.finished;
    root.classList.add('turning');
    change(theme);
    set.cancel();
    await orb.animate({ transform: [overhead(), 'none'] }, { duration: arriving, easing: 'cubic-bezier(0.2, 0.7, 0.2, 1)' }).finished;
    root.classList.remove('turning');
    turning = false;
  };

  tint();
  orb.addEventListener('click', turn);
})();
