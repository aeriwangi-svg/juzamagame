// Root app — navigation state machine + screen routing + Tweaks panel.

const TWEAK_DEFAULTS = /*EDITMODE-BEGIN*/{
  "mascot": "yusuf",
  "homeLayout": "a",
  "showBottomNav": true
}/*EDITMODE-END*/;

function App() {
  const [route, setRoute] = React.useState({ name: 'splash', params: {} });
  const [history, setHistory] = React.useState([]);
  const [tweaks, setTweak] = useTweaks(TWEAK_DEFAULTS);
  const mascot = tweaks.mascot;
  const setMascot = (k) => setTweak('mascot', k);

  const kid = { name: 'Hafidz', age: 6, streak: 4, coins: 124, xp: 320, xpNext: 500, level: 4 };

  const go = (name, params = {}) => {
    setHistory(h => [...h, route]);
    setRoute({ name, params });
  };

  // Bottom nav active maps a route to a nav id
  const navId = ({
    home: 'home', surah: 'surah', games: 'games', profile: 'profile', parent: 'parent',
    reader: 'surah', hafalan: 'surah', reward: 'surah', streak: 'home',
  })[route.name] || 'home';

  const showNav = ['home','surah','games','profile','parent','streak'].includes(route.name) && tweaks.showBottomNav;

  let body;
  switch (route.name) {
    case 'splash':   body = <ScreenSplash go={go} mascot={mascot} />; break;
    case 'onboard':  body = <ScreenOnboard go={go} mascot={mascot} setMascot={setMascot} />; break;
    case 'home':     body = <ScreenHome go={go} mascot={mascot} kid={kid} layout={tweaks.homeLayout} />; break;
    case 'profile':  body = <ScreenProfile go={go} mascot={mascot} setMascot={setMascot} kid={kid} />; break;
    case 'streak':   body = <ScreenStreak go={go} kid={kid} />; break;
    case 'surah':    body = <ScreenSurahList go={go} />; break;
    case 'reader':   body = <ScreenReader go={go} surahNo={route.params.surahNo} mascot={mascot} />; break;
    case 'hafalan':  body = <ScreenHafalan go={go} surahNo={route.params.surahNo} ayatIdx={route.params.ayatIdx} mascot={mascot} />; break;
    case 'reward':   body = <ScreenReward go={go} mascot={mascot} />; break;
    case 'games':    body = <ScreenGames go={go} mascot={mascot} />; break;
    case 'parent':   body = <ScreenParent go={go} kid={kid} />; break;
    default:         body = <ScreenHome go={go} mascot={mascot} kid={kid} layout={tweaks.homeLayout} />;
  }

  return (
    <div style={{ width: '100%', height: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center', position: 'relative' }}>
      <DeviceShell>
        <div data-screen-label={`Screen — ${route.name}`} style={{ flex: 1, display: 'flex', flexDirection: 'column', overflow: 'hidden', position: 'relative' }}>
          {body}
        </div>
        {showNav && <BottomNav active={navId} onChange={(id) => go(id)} />}
      </DeviceShell>

      <TweaksPanel title="Tweaks">
        <TweakSection label="Karakter">
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: 8 }}>
            {MASCOT_KINDS.map(k => {
              const sel = k === mascot;
              return (
                <button key={k} onClick={() => setMascot(k)} style={{
                  background: sel ? '#FFE3CC' : '#F7F2EA',
                  border: sel ? `3px solid #FF8B3D` : '3px solid transparent',
                  borderRadius: 14, padding: 4, cursor: 'pointer',
                  transition: 'all 160ms',
                }}>
                  <Mascot kind={k} size={42} float={false} />
                  <div style={{ fontSize: 10, fontFamily: '"Nunito", sans-serif', fontWeight: 800, color: '#3D2C1E', textTransform: 'capitalize' }}>{k}</div>
                </button>
              );
            })}
          </div>
        </TweakSection>

        <TweakRadio label="Layout Beranda" value={tweaks.homeLayout} onChange={v => setTweak('homeLayout', v)}
          options={[{value:'a', label:'Card'}, {value:'b', label:'Path'}]} />

        <TweakToggle label="Tampilkan Bottom Nav" value={tweaks.showBottomNav} onChange={v => setTweak('showBottomNav', v)} />

        <TweakSection label="Navigasi Cepat">
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2,1fr)', gap: 6 }}>
            {[
              ['splash', 'Splash'], ['onboard', 'Onboarding'],
              ['home', 'Beranda'], ['surah', 'Daftar Surat'],
              ['reader', 'Reader'], ['hafalan', 'Mode Hafal'],
              ['reward', 'Reward 🎉'], ['games', 'Mini Games'],
              ['profile', 'Profil'], ['streak', 'Streak'],
              ['parent', 'Parent'],
            ].map(([n, label]) => (
              <button key={n} onClick={() => go(n)} style={{
                background: route.name === n ? '#FF8B3D' : '#fff',
                color: route.name === n ? '#fff' : '#3D2C1E',
                border: '1px solid #E8D7BC', borderRadius: 10,
                padding: '6px 8px', cursor: 'pointer',
                fontFamily: '"Nunito", sans-serif', fontWeight: 700, fontSize: 11,
              }}>{label}</button>
            ))}
          </div>
        </TweakSection>
      </TweaksPanel>
    </div>
  );
}

// Device shell — Android frame styled, with status bar but no Material top bar.
function DeviceShell({ children }) {
  const ref = React.useRef(null);
  const [scale, setScale] = React.useState(1);
  const W = 412, H = 892;

  React.useEffect(() => {
    const fit = () => {
      const pad = 24;
      const s = Math.min(
        (window.innerWidth - pad*2) / W,
        (window.innerHeight - pad*2) / H,
        1.05
      );
      setScale(s);
    };
    fit();
    window.addEventListener('resize', fit);
    return () => window.removeEventListener('resize', fit);
  }, []);

  return (
    <div style={{ transform: `scale(${scale})`, transformOrigin: 'center center' }}>
      <div ref={ref} style={{
        width: W, height: H, borderRadius: 44, overflow: 'hidden',
        background: '#FFF4E6', border: '10px solid #1a1a1a',
        boxShadow: '0 30px 80px rgba(0,0,0,0.35), inset 0 0 0 2px #333',
        display: 'flex', flexDirection: 'column', boxSizing: 'border-box',
        position: 'relative',
      }}>
        <DeviceStatusBar />
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', overflow: 'hidden', position: 'relative' }}>
          {children}
        </div>
        <DeviceGestureBar />
      </div>
    </div>
  );
}

function DeviceStatusBar() {
  return (
    <div style={{
      height: 36, background: 'transparent', display: 'flex', alignItems: 'center',
      justifyContent: 'space-between', padding: '0 22px', position: 'relative', zIndex: 50,
      color: '#3D2C1E', fontFamily: '"Nunito", sans-serif', fontWeight: 800, fontSize: 14, flexShrink: 0,
    }}>
      <span>9:41</span>
      <div style={{
        position: 'absolute', left: '50%', top: 8, transform: 'translateX(-50%)',
        width: 18, height: 18, borderRadius: '50%', background: '#1a1a1a',
      }} />
      <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
        <svg width="14" height="14" viewBox="0 0 16 16"><path d="M8 13.3L.67 5.97a10.37 10.37 0 0114.66 0L8 13.3z" fill="currentColor"/></svg>
        <svg width="14" height="14" viewBox="0 0 16 16"><path d="M14.67 14.67V1.33L1.33 14.67h13.34z" fill="currentColor"/></svg>
        <svg width="20" height="14" viewBox="0 0 20 14">
          <rect x="1" y="2" width="16" height="10" rx="2.5" fill="none" stroke="currentColor" strokeWidth="1.5"/>
          <rect x="3" y="4" width="11" height="6" rx="1" fill="currentColor"/>
          <rect x="18" y="5" width="1.5" height="4" rx="0.7" fill="currentColor"/>
        </svg>
      </div>
    </div>
  );
}

function DeviceGestureBar() {
  return (
    <div style={{ height: 22, display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'transparent', flexShrink: 0, zIndex: 50, position: 'relative' }}>
      <div style={{ width: 120, height: 4, borderRadius: 2, background: '#1a1a1a', opacity: 0.35 }} />
    </div>
  );
}

ReactDOM.createRoot(document.getElementById('root')).render(<App />);
