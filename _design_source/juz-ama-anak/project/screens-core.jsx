// Splash, Onboarding, Home (2 variations), Profile, Streak
// All screens are React components that take navigation + state via props.

// ─────────────────────────────────────────────────────────────
// SPLASH
// ─────────────────────────────────────────────────────────────
function ScreenSplash({ go, mascot }) {
  React.useEffect(() => {
    const t = setTimeout(() => go('onboard'), 2400);
    return () => clearTimeout(t);
  }, []);
  return (
    <div style={{
      flex: 1, position: 'relative', overflow: 'hidden',
      background: 'linear-gradient(180deg, #FFD89A 0%, #FFB07A 50%, #FF8B6A 100%)',
      display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 18,
    }}>
      <FloatBg palette={['#FFEE99', '#FFFFFF', '#FFD89A', '#FFC07A']} />
      {/* sun rays */}
      <svg style={{ position: 'absolute', top: '8%', right: '-20%', animation: 'spinSlow 60s linear infinite' }} width="280" height="280" viewBox="0 0 100 100">
        <g stroke="#FFE099" strokeWidth="2" opacity="0.6">
          {Array.from({length:12}).map((_,i) => {
            const a = (i*30) * Math.PI/180;
            return <line key={i} x1="50" y1="50" x2={50+45*Math.cos(a)} y2={50+45*Math.sin(a)} />;
          })}
        </g>
      </svg>

      <div style={{ animation: 'mascotBounce 1.6s ease-in-out infinite', position: 'relative' }}>
        <Mascot kind={mascot} size={170} mood="cheer" float={false} />
      </div>

      <div style={{ textAlign: 'center', position: 'relative' }}>
        <div style={{
          fontFamily: T.font.display, fontSize: 38, fontWeight: 800,
          color: '#fff', letterSpacing: 1,
          textShadow: '0 4px 0 #C8470B, 0 6px 18px rgba(0,0,0,0.15)',
        }}>HAFALAN</div>
        <div style={{
          fontFamily: T.font.display, fontSize: 52, fontWeight: 800,
          color: '#FFC93C', letterSpacing: 1, marginTop: -8,
          textShadow: '0 4px 0 #C8470B, 0 6px 18px rgba(0,0,0,0.2)',
        }}>JUZ AMMA</div>
        <div style={{
          fontFamily: T.font.body, fontSize: 14, color: '#fff', opacity: 0.95,
          marginTop: 4, fontWeight: 700, letterSpacing: 0.5,
        }}>untuk anak sholeh & sholehah</div>
      </div>

      <div style={{
        position: 'absolute', bottom: 36, left: 0, right: 0,
        display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 10,
      }}>
        <div style={{
          width: 32, height: 32, border: '4px solid rgba(255,255,255,0.4)',
          borderTopColor: '#fff', borderRadius: '50%',
          animation: 'spinSlow 1s linear infinite',
        }} />
        <div style={{ color: '#fff', fontFamily: T.font.body, fontSize: 12, fontWeight: 700, opacity: 0.85 }}>
          Menyiapkan keajaiban...
        </div>
      </div>
    </div>
  );
}

// ─────────────────────────────────────────────────────────────
// ONBOARDING — 3 slides
// ─────────────────────────────────────────────────────────────
function ScreenOnboard({ go, mascot, setMascot }) {
  const [step, setStep] = React.useState(0);
  const slides = [
    {
      title: 'Belajar jadi seru!',
      sub: 'Hafal Juz Amma sambil bermain bersama teman barumu.',
      bg: 'linear-gradient(180deg, #FFE3B8 0%, #FFB87A 100%)',
      art: <div style={{ animation: 'mascotBounce 1.8s ease-in-out infinite' }}>
        <Mascot kind={mascot} size={200} mood="cheer" float={false} />
      </div>,
    },
    {
      title: 'Pilih temanmu',
      sub: 'Mascot ini akan menemanimu menghafal setiap hari.',
      bg: 'linear-gradient(180deg, #FFD3DD 0%, #FF6F91 100%)',
      art: <MascotPicker selected={mascot} onPick={setMascot} />,
    },
    {
      title: 'Dapatkan hadiah',
      sub: 'Selesaikan misi harian, kumpulkan bintang & koin, naik level!',
      bg: 'linear-gradient(180deg, #D9C9FF 0%, #7B5EA7 100%)',
      art: <RewardPreview />,
    },
  ];
  const s = slides[step];
  return (
    <div style={{ flex: 1, position: 'relative', overflow: 'hidden', background: s.bg, display: 'flex', flexDirection: 'column' }}>
      <FloatBg palette={['#FFE099', '#FFFFFF', '#FFC93C', '#FF8B3D']} />
      {/* skip */}
      <div style={{ display: 'flex', justifyContent: 'flex-end', padding: '16px 18px' }}>
        <button onClick={() => go('home')} style={{
          background: 'rgba(255,255,255,0.5)', border: 'none', color: '#fff',
          padding: '8px 14px', borderRadius: 999,
          fontFamily: T.font.body, fontSize: 13, fontWeight: 800, cursor: 'pointer',
          backdropFilter: 'blur(6px)',
        }}>Lewati</button>
      </div>

      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '0 24px', textAlign: 'center', position: 'relative' }}>
        <div style={{ marginBottom: 24 }}>{s.art}</div>
        <h1 style={{
          fontFamily: T.font.display, fontSize: 30, fontWeight: 800,
          color: '#fff', margin: 0, marginBottom: 10,
          textShadow: '0 3px 0 rgba(0,0,0,0.15)',
        }}>{s.title}</h1>
        <p style={{
          fontFamily: T.font.body, fontSize: 15, lineHeight: 1.45,
          color: 'rgba(255,255,255,0.95)', margin: 0, fontWeight: 600, maxWidth: 280,
        }}>{s.sub}</p>
      </div>

      <div style={{ padding: '0 24px 28px' }}>
        <div style={{ display: 'flex', justifyContent: 'center', gap: 8, marginBottom: 18 }}>
          {slides.map((_, i) => (
            <div key={i} style={{
              width: i === step ? 28 : 10, height: 10, borderRadius: 999,
              background: i === step ? '#fff' : 'rgba(255,255,255,0.5)',
              transition: 'all 240ms',
            }} />
          ))}
        </div>
        <ChunkyBtn fullWidth size="lg" color="yellow" deep="#B07B00"
          onClick={() => step < slides.length - 1 ? setStep(step + 1) : go('home')}>
          {step < slides.length - 1 ? 'Lanjut' : 'Mulai Belajar'}
        </ChunkyBtn>
      </div>
    </div>
  );
}

function MascotPicker({ selected, onPick }) {
  return (
    <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12, padding: 10 }}>
      {MASCOT_KINDS.map(k => {
        const sel = k === selected;
        return (
          <button key={k} onClick={() => onPick(k)} style={{
            background: sel ? '#fff' : 'rgba(255,255,255,0.45)',
            border: 'none', borderRadius: 22, padding: 8,
            cursor: 'pointer', boxShadow: sel ? '0 6px 0 rgba(0,0,0,0.15)' : 'none',
            transform: sel ? 'translateY(-2px)' : 'none',
            transition: 'all 180ms',
          }}>
            <Mascot kind={k} size={88} float={false} />
            <div style={{
              fontFamily: T.font.display, fontWeight: 800, fontSize: 13,
              color: sel ? T.c.purpleDeep : '#fff', marginTop: 2,
              textTransform: 'capitalize',
            }}>{k}</div>
          </button>
        );
      })}
    </div>
  );
}

function RewardPreview() {
  return (
    <div style={{ position: 'relative', width: 220, height: 200 }}>
      <Sparkle x="0%"  y="10%" size={20} c="#FFD54F" delay={0}/>
      <Sparkle x="80%" y="0%"  size={16} c="#fff"    delay={0.5}/>
      <Sparkle x="86%" y="62%" size={24} c="#FFD54F" delay={1}/>
      <Sparkle x="-4%" y="68%" size={18} c="#fff"    delay={0.3}/>
      {/* trophy */}
      <svg viewBox="0 0 200 200" width="220" height="200" style={{ animation: 'mascotBounce 2s ease-in-out infinite' }}>
        <ellipse cx="100" cy="180" rx="50" ry="6" fill="rgba(0,0,0,0.2)" />
        {/* base */}
        <rect x="62" y="156" width="76" height="14" rx="4" fill="#5A3F86" />
        <rect x="78" y="140" width="44" height="20" rx="3" fill="#5A3F86" />
        {/* cup */}
        <path d="M 50 60 Q 50 130 100 138 Q 150 130 150 60 Z" fill="#FFC93C" stroke="#B07B00" strokeWidth="4" />
        <ellipse cx="100" cy="60" rx="50" ry="10" fill="#FFE39A" stroke="#B07B00" strokeWidth="4" />
        <path d="M 50 70 Q 30 75 30 90 Q 30 110 60 110" fill="none" stroke="#FFC93C" strokeWidth="10" />
        <path d="M 30 90 Q 30 110 60 110" fill="none" stroke="#B07B00" strokeWidth="4" />
        <path d="M 150 70 Q 170 75 170 90 Q 170 110 140 110" fill="none" stroke="#FFC93C" strokeWidth="10" />
        <path d="M 170 90 Q 170 110 140 110" fill="none" stroke="#B07B00" strokeWidth="4" />
        {/* star face */}
        <path d="M 100 78 l 4 9 10 1 -7 6 2 10 -9 -5 -9 5 2 -10 -7 -6 10 -1 z" fill="#fff" />
      </svg>
    </div>
  );
}

// ─────────────────────────────────────────────────────────────
// HOME — 2 layouts, switchable via tweak `homeLayout` (a|b)
// ─────────────────────────────────────────────────────────────
function ScreenHome({ go, mascot, kid, layout = 'a' }) {
  return layout === 'b'
    ? <HomeLayoutB go={go} mascot={mascot} kid={kid} />
    : <HomeLayoutA go={go} mascot={mascot} kid={kid} />;
}

function HomeLayoutA({ go, mascot, kid }) {
  return (
    <div style={{ flex: 1, background: T.c.bg, position: 'relative', overflow: 'hidden' }}>
      <FloatBg palette={['#FFD89A','#FFE5BA','#FFC993','#FFB07A']} />

      {/* Top bar */}
      <div style={{ position: 'relative', padding: '14px 18px 0', display: 'flex', alignItems: 'center', gap: 12 }}>
        <button onClick={() => go('profile')} style={{
          background: '#fff', border: 'none', padding: 2, borderRadius: 999, cursor: 'pointer',
          boxShadow: '0 3px 0 rgba(61,44,30,0.1)', display: 'flex', alignItems: 'center',
        }}>
          <MascotAvatar kind={mascot} size={42} />
        </button>
        <div style={{ flex: 1 }}>
          <div style={{ fontFamily: T.font.body, fontSize: 12, color: T.c.inkSoft, fontWeight: 700 }}>Assalamu'alaikum 👋</div>
          <div style={{ fontFamily: T.font.display, fontSize: 18, fontWeight: 800, color: T.c.ink }}>{kid.name}</div>
        </div>
        <Pill bg="#FFE3CC" color={T.c.orangeDeep} icon={<span style={{fontSize:14}}>🔥</span>}>{kid.streak} hari</Pill>
        <Pill bg="#FFF6D0" color={T.c.yellowDeep} icon={<span style={{fontSize:14}}>⭐</span>}>{kid.coins}</Pill>
      </div>

      {/* XP card */}
      <div style={{ position: 'relative', margin: '14px 18px 0', background: '#fff', borderRadius: 22, padding: 14, boxShadow: T.shadow.soft }}>
        <XPBar level={kid.level} xp={kid.xp} xpNext={kid.xpNext} />
      </div>

      {/* Mascot greeter */}
      <div style={{ position: 'relative', display: 'flex', alignItems: 'flex-end', padding: '12px 18px 0', gap: 10 }}>
        <div style={{ flexShrink: 0 }}>
          <Mascot kind={mascot} size={110} mood="cheer" />
        </div>
        <div style={{
          background: '#fff', borderRadius: 18, padding: '12px 14px', position: 'relative',
          boxShadow: T.shadow.soft, flex: 1, marginBottom: 6,
        }}>
          <div style={{ fontFamily: T.font.display, fontSize: 15, fontWeight: 800, color: T.c.ink, lineHeight: 1.25 }}>
            Yuk lanjutkan Al-Falaq! Tinggal 3 ayat lagi 🌟
          </div>
          <div style={{
            position: 'absolute', left: -10, bottom: 18, width: 18, height: 18,
            background: '#fff', transform: 'rotate(45deg)',
            borderRadius: 3,
          }} />
        </div>
      </div>

      {/* Continue card */}
      <div style={{ position: 'relative', margin: '14px 18px 0' }}>
        <button onClick={() => go('reader', { surahNo: 113 })} style={{
          width: '100%', background: 'linear-gradient(135deg, #FF8B3D 0%, #FF6B1A 100%)',
          border: 'none', borderRadius: 22, padding: 16, cursor: 'pointer',
          boxShadow: '0 8px 0 #C8470B', textAlign: 'left',
          display: 'flex', alignItems: 'center', gap: 14, color: '#fff', position: 'relative', overflow: 'hidden',
        }}>
          <div style={{ position:'absolute', right:-8, top:-8, opacity:0.25, fontSize:90 }}>📖</div>
          <div style={{
            width: 56, height: 56, borderRadius: 16, background: 'rgba(255,255,255,0.22)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            fontFamily: T.font.arabic, fontSize: 28, color: '#fff', flexShrink: 0,
          }}>113</div>
          <div style={{ flex: 1 }}>
            <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, opacity: 0.85, letterSpacing: 1 }}>LANJUTKAN</div>
            <div style={{ fontFamily: T.font.display, fontSize: 22, fontWeight: 800 }}>Al-Falaq</div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 6, marginTop: 6 }}>
              <div style={{ flex: 1, height: 8, background: 'rgba(255,255,255,0.3)', borderRadius: 999, overflow: 'hidden' }}>
                <div style={{ height: '100%', width: '40%', background: '#FFC93C', borderRadius: 999 }} />
              </div>
              <span style={{ fontFamily: T.font.body, fontSize: 12, fontWeight: 800 }}>40%</span>
            </div>
          </div>
        </button>
      </div>

      {/* Action tiles */}
      <div style={{ position: 'relative', display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12, padding: '14px 18px 0' }}>
        <HomeTile bg="#7B5EA7" deep="#5A3F86" icon="📚" title="Daftar Surat" sub="37 surat" onClick={() => go('surah')} />
        <HomeTile bg="#FF6F91" deep="#C8456A" icon="🎯" title="Mode Hafalan" sub="fokus 1 ayat" onClick={() => go('hafalan', { surahNo: 113, ayatIdx: 0 })} />
        <HomeTile bg="#4ECDC4" deep="#2BAFA5" icon="🎮" title="Mini Games" sub="5 game seru" onClick={() => go('games')} />
        <HomeTile bg="#FFC93C" deep="#E8A916" icon="🏆" title="Hadiah" sub="3 misi hari ini" onClick={() => go('streak')} />
      </div>

      {/* Section title */}
      <div style={{ position: 'relative', padding: '20px 18px 8px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <div style={{ fontFamily: T.font.display, fontSize: 18, fontWeight: 800, color: T.c.ink }}>Misi Hari Ini</div>
        <button onClick={() => go('streak')} style={{ background: 'none', border: 'none', color: T.c.orangeDeep, fontFamily: T.font.body, fontWeight: 800, fontSize: 13, cursor: 'pointer' }}>Lihat →</button>
      </div>
      <div style={{ position: 'relative', padding: '0 18px 24px', display: 'flex', flexDirection: 'column', gap: 10 }}>
        {D.missions.slice(0, 3).map(m => <MissionRow key={m.id} m={m} />)}
      </div>
    </div>
  );
}

function HomeLayoutB({ go, mascot, kid }) {
  // Path-style layout: stacked surah lessons like Duolingo path
  const path = [
    { no: 114, name: 'An-Nas',  st: 3, locked: false },
    { no: 113, name: 'Al-Falaq', st: 2, locked: false, current: true },
    { no: 112, name: 'Al-Ikhlas',st: 3, locked: false },
    { no: 111, name: 'Al-Masad', st: 2, locked: false },
    { no: 110, name: 'An-Nasr',  st: 3, locked: false },
    { no: 109, name: 'Al-Kafirun',st: 3, locked: false },
    { no: 108, name: 'Al-Kausar',st: 3, locked: false },
    { no: 107, name: 'Al-Maun', st: 1, locked: false },
    { no: 106, name: 'Quraisy', st: 0, locked: true },
  ];
  return (
    <div style={{ flex: 1, background: T.c.bg, position: 'relative', overflow: 'hidden' }}>
      <FloatBg palette={['#FFD89A','#FFE5BA','#FFC993','#FFB07A']} />

      {/* Compact header */}
      <div style={{ position: 'relative', padding: '14px 18px', display: 'flex', alignItems: 'center', gap: 10,
        background: 'linear-gradient(180deg, #FFE3B8 0%, transparent 100%)' }}>
        <MascotAvatar kind={mascot} size={40} />
        <div style={{ flex: 1, fontFamily: T.font.display, fontWeight: 800, fontSize: 16, color: T.c.ink }}>Halo, {kid.name}!</div>
        <Pill bg="#FFE3CC" color={T.c.orangeDeep} icon="🔥">{kid.streak}</Pill>
        <Pill bg="#FFF6D0" color={T.c.yellowDeep} icon="⭐">{kid.coins}</Pill>
      </div>

      {/* Section banner */}
      <div style={{ position: 'relative', margin: '0 18px 6px', background: 'linear-gradient(135deg, #7B5EA7, #5A3F86)', borderRadius: 18,
                    padding: '14px 16px', color: '#fff', display: 'flex', alignItems: 'center', gap: 12, boxShadow: '0 6px 0 #432A6A' }}>
        <div style={{ flex: 1 }}>
          <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, opacity: 0.85, letterSpacing: 1 }}>BAGIAN 1 · UNIT 3</div>
          <div style={{ fontFamily: T.font.display, fontSize: 18, fontWeight: 800 }}>Surat Pendek Pilihan</div>
        </div>
        <button onClick={() => go('reader', { surahNo: 113 })} style={{
          background: 'rgba(255,255,255,0.2)', border: '2px solid rgba(255,255,255,0.6)',
          color: '#fff', borderRadius: 999, padding: '8px 12px', fontFamily: T.font.body, fontSize: 12, fontWeight: 800, cursor: 'pointer',
        }}>Panduan</button>
      </div>

      {/* Path */}
      <div style={{ position: 'relative', padding: '8px 0 16px' }}>
        {path.map((p, i) => {
          const offset = [80, 130, 170, 180, 150, 100, 60, 60, 100][i] || 100;
          return <PathNode key={p.no} node={p} offset={offset} mascot={mascot} onClick={() => !p.locked && go('reader', { surahNo: p.no })} />;
        })}
      </div>
    </div>
  );
}

function PathNode({ node, offset, mascot, onClick }) {
  const colors = node.locked
    ? { bg: '#E8D7BC', deep: '#C5A87A', text: '#A88663' }
    : node.current
      ? { bg: '#FF8B3D', deep: '#C8470B', text: '#fff' }
      : node.st === 3
        ? { bg: '#FFC93C', deep: '#B07B00', text: '#fff' }
        : { bg: '#fff', deep: '#D6BB94', text: T.c.ink };
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'flex-start', paddingLeft: offset, marginBottom: 6, position: 'relative' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
        <button onClick={onClick} disabled={node.locked} style={{
          width: 76, height: 76, borderRadius: '50%',
          background: colors.bg, color: colors.text,
          border: 'none', cursor: node.locked ? 'not-allowed' : 'pointer',
          boxShadow: `0 6px 0 ${colors.deep}`,
          display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
          fontFamily: T.font.arabic, fontSize: 26, fontWeight: 700,
          position: 'relative', flexShrink: 0,
        }}>
          {node.locked
            ? <span style={{ fontSize: 30 }}>🔒</span>
            : <>
                <div style={{ fontFamily: T.font.display, fontSize: 12, opacity: 0.85, marginTop: -4 }}>{node.no}</div>
                <div style={{ fontFamily: T.font.display, fontWeight: 800, fontSize: 14 }}>{node.name}</div>
              </>
          }
          {node.current && (
            <div style={{
              position: 'absolute', top: -38, left: '50%', transform: 'translateX(-50%)',
              background: '#fff', color: T.c.orangeDeep, padding: '4px 10px', borderRadius: 999,
              fontFamily: T.font.display, fontSize: 11, fontWeight: 800,
              boxShadow: '0 3px 0 rgba(0,0,0,0.1)', whiteSpace: 'nowrap',
            }}>MULAI ▾</div>
          )}
        </button>
        {!node.locked && !node.current && (
          <div style={{ display: 'flex', gap: 2 }}>
            <Stars count={3} filled={node.st} size={16} gap={1} />
          </div>
        )}
        {node.current && (
          <div style={{ marginLeft: -10, transform: 'translateY(-8px)' }}>
            <Mascot kind={mascot} size={70} float />
          </div>
        )}
      </div>
    </div>
  );
}

function HomeTile({ bg, deep, icon, title, sub, onClick }) {
  return (
    <button onClick={onClick} style={{
      background: bg, border: 'none', borderRadius: 20, padding: '14px 14px 16px',
      cursor: 'pointer', boxShadow: `0 6px 0 ${deep}`, textAlign: 'left',
      color: '#fff', position: 'relative', overflow: 'hidden',
      display: 'flex', flexDirection: 'column', gap: 4, minHeight: 96,
    }}>
      <div style={{ fontSize: 32, lineHeight: 1 }}>{icon}</div>
      <div style={{ fontFamily: T.font.display, fontSize: 17, fontWeight: 800, marginTop: 4 }}>{title}</div>
      <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, opacity: 0.85 }}>{sub}</div>
    </button>
  );
}

function MissionRow({ m }) {
  return (
    <div style={{
      background: '#fff', borderRadius: 18, padding: '12px 14px',
      display: 'flex', alignItems: 'center', gap: 12,
      boxShadow: T.shadow.soft,
      opacity: m.done ? 0.7 : 1,
    }}>
      <div style={{
        width: 44, height: 44, borderRadius: 14,
        background: m.done ? T.c.green : T.c.bgDeep,
        display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 22, color: '#fff',
      }}>{m.done ? '✓' : m.icon}</div>
      <div style={{ flex: 1 }}>
        <div style={{ fontFamily: T.font.body, fontWeight: 800, fontSize: 14, color: T.c.ink, textDecoration: m.done ? 'line-through' : 'none' }}>{m.title}</div>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginTop: 4 }}>
          <div style={{ flex: 1 }}><ProgressBar value={(m.progress/m.target)*100} color={m.done ? T.c.green : T.c.orange} height={8} /></div>
          <span style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, color: T.c.inkSoft }}>{m.progress}/{m.target}</span>
        </div>
      </div>
      <Pill bg="#FFF6D0" color={T.c.yellowDeep} icon="⭐">{m.xp}</Pill>
    </div>
  );
}

// ─────────────────────────────────────────────────────────────
// PROFILE — mascot collection + badges
// ─────────────────────────────────────────────────────────────
function ScreenProfile({ go, mascot, setMascot, kid }) {
  return (
    <div style={{ flex: 1, background: T.c.bg, position: 'relative', overflow: 'auto' }}>
      {/* Hero */}
      <div style={{
        background: 'linear-gradient(180deg, #FFB87A 0%, #FF8B3D 100%)',
        padding: '20px 18px 32px', position: 'relative', overflow: 'hidden',
      }}>
        <FloatBg palette={['#FFE099', '#FFFFFF', '#FFD89A', '#FFC07A']} />
        <div style={{ position: 'relative', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
          <div style={{
            background: '#fff', borderRadius: '50%', padding: 8,
            boxShadow: '0 8px 0 rgba(200,71,11,0.4)',
          }}>
            <Mascot kind={mascot} size={120} />
          </div>
          <div style={{ fontFamily: T.font.display, fontSize: 24, fontWeight: 800, color: '#fff', textShadow: '0 2px 0 rgba(0,0,0,0.15)' }}>{kid.name}</div>
          <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', justifyContent: 'center' }}>
            <Pill bg="rgba(255,255,255,0.25)" color="#fff" icon="🎂" style={{ backdropFilter: 'blur(4px)' }}>{kid.age} tahun</Pill>
            <Pill bg="rgba(255,255,255,0.25)" color="#fff" icon="🔥" style={{ backdropFilter: 'blur(4px)' }}>{kid.streak} hari</Pill>
            <Pill bg="rgba(255,255,255,0.25)" color="#fff" icon="⭐" style={{ backdropFilter: 'blur(4px)' }}>Level {kid.level}</Pill>
          </div>
        </div>
      </div>

      {/* Stats row */}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: 10, padding: 18, marginTop: -16, position: 'relative' }}>
        <StatCard icon="📖" value="4" label="Surat hafal" color={T.c.purple} />
        <StatCard icon="🌟" value={kid.coins} label="Bintang" color={T.c.yellow} />
        <StatCard icon="🏅" value={D.badges.filter(b=>b.earned).length} label="Lencana" color={T.c.pink} />
      </div>

      {/* Mascot collection */}
      <div style={{ padding: '4px 18px 0' }}>
        <SectionHead title="Koleksi Teman" sub="Pilih untuk menemanimu" />
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 10 }}>
          {MASCOT_KINDS.map(k => {
            const sel = k === mascot;
            return (
              <button key={k} onClick={() => setMascot(k)} style={{
                background: sel ? T.c.surface : '#FFEAC8',
                border: sel ? `3px solid ${T.c.orange}` : '3px solid transparent',
                borderRadius: 18, padding: 6, cursor: 'pointer',
                boxShadow: sel ? `0 4px 0 ${T.c.orangeDeep}` : '0 3px 0 rgba(61,44,30,0.08)',
                position: 'relative',
              }}>
                <Mascot kind={k} size={62} float={false} />
                <div style={{ fontFamily: T.font.body, fontWeight: 800, fontSize: 11, color: T.c.ink, textTransform: 'capitalize' }}>{k}</div>
                {sel && <div style={{ position:'absolute', top:-6, right:-6, background:T.c.green, color:'#fff', width:22, height:22, borderRadius:'50%', display:'flex', alignItems:'center', justifyContent:'center', fontSize:13, fontWeight:800, boxShadow:`0 2px 0 ${T.c.greenDeep}` }}>✓</div>}
              </button>
            );
          })}
        </div>
      </div>

      {/* Badges */}
      <div style={{ padding: '18px 18px 24px' }}>
        <SectionHead title="Lencana" sub={`${D.badges.filter(b=>b.earned).length} dari ${D.badges.length}`} />
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 10 }}>
          {D.badges.map(b => (
            <div key={b.id} style={{
              background: b.earned ? '#fff' : '#F2DBB6',
              borderRadius: 16, padding: 10, textAlign: 'center',
              opacity: b.earned ? 1 : 0.55,
              boxShadow: b.earned ? T.shadow.soft : 'none',
            }}>
              <div style={{
                width: 46, height: 46, margin: '0 auto', borderRadius: '50%',
                background: b.earned ? b.color : '#D6BB94',
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                fontSize: 24, color: '#fff', filter: b.earned ? 'none' : 'grayscale(0.6)',
                boxShadow: b.earned ? `0 3px 0 ${b.color}99` : 'none',
              }}>{b.icon}</div>
              <div style={{ fontFamily: T.font.body, fontWeight: 800, fontSize: 11, color: T.c.ink, marginTop: 6, lineHeight: 1.2 }}>{b.name}</div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

function StatCard({ icon, value, label, color }) {
  return (
    <div style={{
      background: '#fff', borderRadius: 18, padding: '12px 8px', textAlign: 'center',
      boxShadow: T.shadow.soft, border: `3px solid ${color}30`,
    }}>
      <div style={{ fontSize: 24 }}>{icon}</div>
      <div style={{ fontFamily: T.font.display, fontWeight: 800, fontSize: 20, color }}>{value}</div>
      <div style={{ fontFamily: T.font.body, fontSize: 10, color: T.c.inkSoft, fontWeight: 700 }}>{label}</div>
    </div>
  );
}

function SectionHead({ title, sub }) {
  return (
    <div style={{ display: 'flex', alignItems: 'baseline', justifyContent: 'space-between', marginBottom: 12 }}>
      <div style={{ fontFamily: T.font.display, fontSize: 17, fontWeight: 800, color: T.c.ink }}>{title}</div>
      <div style={{ fontFamily: T.font.body, fontSize: 12, color: T.c.inkSoft, fontWeight: 700 }}>{sub}</div>
    </div>
  );
}

// ─────────────────────────────────────────────────────────────
// STREAK & misi harian
// ─────────────────────────────────────────────────────────────
function ScreenStreak({ go, kid }) {
  const days = ['Sen','Sel','Rab','Kam','Jum','Sab','Min'];
  const todayIdx = 3;
  return (
    <div style={{ flex: 1, background: T.c.bg, overflow: 'auto' }}>
      <div style={{
        background: 'linear-gradient(180deg, #FF8B3D 0%, #E96A12 100%)',
        padding: '18px 18px 30px', color: '#fff', position: 'relative', overflow: 'hidden',
      }}>
        <Header transparent title="🔥 Streak" left={
          <IconBtn onClick={() => go('home')} bg="rgba(255,255,255,0.25)" color="#fff">←</IconBtn>
        } />
        <div style={{ textAlign: 'center', position: 'relative', padding: '8px 0 4px' }}>
          <div style={{ fontFamily: T.font.display, fontSize: 64, fontWeight: 800, textShadow: '0 4px 0 rgba(0,0,0,0.15)', lineHeight: 1 }}>{kid.streak}</div>
          <div style={{ fontFamily: T.font.body, fontSize: 14, fontWeight: 700, opacity: 0.95 }}>hari berturut-turut!</div>
        </div>
        <div style={{ display: 'flex', justifyContent: 'space-between', padding: '18px 4px 0' }}>
          {days.map((d, i) => {
            const past = i < todayIdx;
            const today = i === todayIdx;
            return (
              <div key={d} style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 6 }}>
                <div style={{
                  width: 36, height: 36, borderRadius: '50%',
                  background: today ? '#FFC93C' : past ? '#fff' : 'rgba(255,255,255,0.25)',
                  border: today ? '3px solid #fff' : 'none',
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  fontSize: 18, color: past ? T.c.orangeDeep : '#fff', fontWeight: 800,
                  fontFamily: T.font.display,
                  boxShadow: today ? '0 0 0 4px rgba(255,255,255,0.3)' : 'none',
                }}>{past ? '🔥' : today ? '⭐' : '·'}</div>
                <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, opacity: today ? 1 : 0.8 }}>{d}</div>
              </div>
            );
          })}
        </div>
      </div>

      <div style={{ padding: '18px 18px 24px' }}>
        <SectionHead title="Misi Hari Ini" sub={`${D.missions.filter(m=>m.done).length}/${D.missions.length} selesai`} />
        <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
          {D.missions.map(m => <MissionRow key={m.id} m={m} />)}
        </div>

        <div style={{ marginTop: 24 }}>
          <SectionHead title="Hadiah Streak" sub="Mingguan" />
          <div style={{ background: '#fff', borderRadius: 22, padding: 16, boxShadow: T.shadow.soft, display: 'flex', alignItems: 'center', gap: 14 }}>
            <div style={{ fontSize: 50 }}>🎁</div>
            <div style={{ flex: 1 }}>
              <div style={{ fontFamily: T.font.display, fontWeight: 800, fontSize: 15, color: T.c.ink }}>Hadiah 7 Hari</div>
              <div style={{ fontFamily: T.font.body, fontSize: 12, color: T.c.inkSoft, fontWeight: 600 }}>Tema Ramadhan + 100 ⭐</div>
              <div style={{ marginTop: 8 }}><ProgressBar value={(kid.streak/7)*100} color={T.c.orange} /></div>
            </div>
            <div style={{ fontFamily: T.font.display, fontWeight: 800, color: T.c.orangeDeep, fontSize: 18 }}>{kid.streak}/7</div>
          </div>
        </div>
      </div>
    </div>
  );
}

Object.assign(window, { ScreenSplash, ScreenOnboard, ScreenHome, ScreenProfile, ScreenStreak });
