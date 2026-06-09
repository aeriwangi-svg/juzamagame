// Shared UI primitives — buttons, pills, progress, confetti, headers, bottom nav.
// Exports: ChunkyBtn, IconBtn, Pill, ProgressBar, XPBar, Confetti, BottomNav,
//          Header, Stars, FloatBg, Sparkle

function ChunkyBtn({ children, onClick, color = 'orange', deep, fullWidth, disabled, size = 'md', icon, style = {} }) {
  const fill = T.c[color] || color;
  const shadow = deep || T.c[color + 'Deep'] || '#000';
  const pad = size === 'lg' ? '18px 28px' : size === 'sm' ? '10px 16px' : '14px 22px';
  const fs = size === 'lg' ? 20 : size === 'sm' ? 14 : 17;
  return (
    <button onClick={disabled ? null : onClick}
      style={{
        background: fill, color: '#fff',
        fontFamily: T.font.display, fontWeight: 700, fontSize: fs,
        padding: pad, border: 'none',
        borderRadius: T.r.pill,
        boxShadow: disabled ? 'none' : `0 6px 0 ${shadow}`,
        cursor: disabled ? 'not-allowed' : 'pointer',
        opacity: disabled ? 0.5 : 1,
        width: fullWidth ? '100%' : 'auto',
        letterSpacing: 0.3,
        transition: 'transform 80ms ease, box-shadow 80ms ease',
        display: 'inline-flex', alignItems: 'center', justifyContent: 'center', gap: 8,
        textTransform: 'uppercase',
        ...style,
      }}
      onPointerDown={e => { if (disabled) return; e.currentTarget.style.transform = 'translateY(4px)'; e.currentTarget.style.boxShadow = `0 2px 0 ${shadow}`; }}
      onPointerUp={e => { if (disabled) return; e.currentTarget.style.transform = ''; e.currentTarget.style.boxShadow = `0 6px 0 ${shadow}`; }}
      onPointerLeave={e => { if (disabled) return; e.currentTarget.style.transform = ''; e.currentTarget.style.boxShadow = `0 6px 0 ${shadow}`; }}
    >
      {icon && <span style={{ fontSize: fs + 2 }}>{icon}</span>}
      {children}
    </button>
  );
}

function IconBtn({ children, onClick, bg = '#fff', size = 44, color = T.c.ink }) {
  return (
    <button onClick={onClick} style={{
      width: size, height: size, borderRadius: '50%', border: 'none',
      background: bg, color, cursor: 'pointer',
      display: 'inline-flex', alignItems: 'center', justifyContent: 'center',
      boxShadow: '0 4px 0 rgba(61,44,30,0.12)', fontSize: size * 0.45,
      flexShrink: 0,
    }}>{children}</button>
  );
}

function Pill({ children, bg = T.c.surface, color = T.c.ink, icon, style = {} }) {
  return (
    <span style={{
      display: 'inline-flex', alignItems: 'center', gap: 6,
      padding: '6px 12px', borderRadius: T.r.pill,
      background: bg, color, fontFamily: T.font.body, fontWeight: 700, fontSize: 13,
      boxShadow: T.shadow.chip, ...style,
    }}>{icon && <span>{icon}</span>}{children}</span>
  );
}

function ProgressBar({ value = 0, color = T.c.orange, height = 14, bg = '#F2DBB6', glow }) {
  const v = Math.max(0, Math.min(100, value));
  return (
    <div style={{
      height, background: bg, borderRadius: 999, overflow: 'hidden',
      boxShadow: 'inset 0 2px 4px rgba(61,44,30,0.10)', position: 'relative',
    }}>
      <div style={{
        height: '100%', width: `${v}%`, borderRadius: 999,
        background: `linear-gradient(180deg, ${color} 0%, ${color} 55%, rgba(255,255,255,0.4) 55%, ${color} 56%)`,
        transition: 'width 600ms cubic-bezier(.4,1.6,.6,1)',
        boxShadow: glow ? `0 0 12px ${color}80` : 'none',
        position: 'relative',
      }}>
        {v > 8 && (
          <div style={{
            position: 'absolute', left: 6, top: 3, height: 4, width: 'calc(100% - 16px)',
            borderRadius: 4, background: 'rgba(255,255,255,0.55)',
          }} />
        )}
      </div>
    </div>
  );
}

function XPBar({ level = 4, xp = 320, xpNext = 500 }) {
  const pct = (xp / xpNext) * 100;
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
      <div style={{
        width: 36, height: 36, borderRadius: '50%',
        background: 'linear-gradient(180deg, #FFC93C, #E8A916)',
        display: 'flex', alignItems: 'center', justifyContent: 'center',
        color: '#fff', fontFamily: T.font.display, fontWeight: 800, fontSize: 16,
        boxShadow: '0 3px 0 #B07B00, inset 0 2px 0 rgba(255,255,255,0.5)',
        flexShrink: 0,
      }}>{level}</div>
      <div style={{ flex: 1 }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 11, fontFamily: T.font.body, color: T.c.inkSoft, fontWeight: 700, marginBottom: 4 }}>
          <span>LEVEL {level}</span><span>{xp}/{xpNext} XP</span>
        </div>
        <ProgressBar value={pct} color={T.c.yellow} height={10} bg="#FFE9A8" glow />
      </div>
    </div>
  );
}

// Confetti — bursts at top of stack when active=true
function Confetti({ active, pieces = 80 }) {
  const items = React.useMemo(() => {
    return Array.from({ length: pieces }).map((_, i) => {
      const colors = [T.c.orange, T.c.pink, T.c.purple, T.c.mint, T.c.yellow, T.c.sky, T.c.green];
      return {
        c: colors[i % colors.length],
        x: Math.random() * 100,
        d: 1.6 + Math.random() * 1.6,
        delay: Math.random() * 0.4,
        rot: Math.random() * 360,
        size: 8 + Math.random() * 8,
        sway: 20 + Math.random() * 40,
        shape: Math.random() < 0.5 ? 'rect' : 'circle',
      };
    });
  }, [active, pieces]);
  if (!active) return null;
  return (
    <div style={{ position: 'absolute', inset: 0, pointerEvents: 'none', overflow: 'hidden', zIndex: 30 }}>
      {items.map((p, i) => (
        <div key={i} style={{
          position: 'absolute', top: -20, left: `${p.x}%`,
          width: p.size, height: p.size,
          background: p.c, borderRadius: p.shape === 'circle' ? '50%' : 3,
          animation: `confettiFall ${p.d}s ${p.delay}s cubic-bezier(.45,0,.55,1) forwards`,
          '--sway': `${p.sway}px`, '--rot': `${p.rot}deg`,
          transform: `rotate(${p.rot}deg)`,
        }} />
      ))}
    </div>
  );
}

// Bottom nav
function BottomNav({ active, onChange }) {
  const items = [
    { id: 'home',    label: 'Beranda',  icon: 'home' },
    { id: 'surah',   label: 'Surat',    icon: 'book' },
    { id: 'games',   label: 'Bermain',  icon: 'game' },
    { id: 'profile', label: 'Profil',   icon: 'star' },
    { id: 'parent',  label: 'Ortu',     icon: 'shield' },
  ];
  return (
    <div style={{
      background: '#fff', padding: '10px 8px 8px',
      borderTop: `1px solid ${T.c.line}`,
      boxShadow: '0 -2px 12px rgba(61,44,30,0.05)',
      display: 'flex', justifyContent: 'space-around', alignItems: 'stretch',
      position: 'relative', zIndex: 5,
    }}>
      {items.map(it => {
        const a = active === it.id;
        return (
          <button key={it.id} onClick={() => onChange(it.id)} style={{
            background: 'none', border: 'none', padding: '6px 4px', cursor: 'pointer',
            display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 2,
            color: a ? T.c.orangeDeep : T.c.inkMuted, flex: 1,
            position: 'relative',
          }}>
            <div style={{
              width: 44, height: 32, borderRadius: 16,
              background: a ? '#FFE3CC' : 'transparent',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              transition: 'all 200ms',
              transform: a ? 'scale(1.05)' : 'scale(1)',
            }}>
              <NavIcon kind={it.icon} active={a} />
            </div>
            <span style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: a ? 800 : 600 }}>{it.label}</span>
          </button>
        );
      })}
    </div>
  );
}

function NavIcon({ kind, active }) {
  const c = active ? T.c.orangeDeep : T.c.inkMuted;
  const sw = 2.2;
  switch (kind) {
    case 'home': return (
      <svg width="22" height="22" viewBox="0 0 24 24" fill="none">
        <path d="M3 11 L12 3 L21 11 V20 a1 1 0 0 1 -1 1 h-5 v-6 h-4 v6 H4 a1 1 0 0 1 -1 -1 Z" stroke={c} strokeWidth={sw} strokeLinejoin="round" fill={active ? '#FFB87A' : 'none'} />
      </svg>);
    case 'book': return (
      <svg width="22" height="22" viewBox="0 0 24 24" fill="none">
        <path d="M4 5 a2 2 0 0 1 2-2 h12 a2 2 0 0 1 2 2 v14 a2 2 0 0 1 -2 2 H6 a2 2 0 0 1 -2 -2 Z" stroke={c} strokeWidth={sw} fill={active ? '#FFB87A' : 'none'} strokeLinejoin="round" />
        <path d="M8 7 h8 M8 11 h8 M8 15 h5" stroke={c} strokeWidth={sw} strokeLinecap="round" />
      </svg>);
    case 'game': return (
      <svg width="22" height="22" viewBox="0 0 24 24" fill="none">
        <rect x="3" y="7" width="18" height="11" rx="3" stroke={c} strokeWidth={sw} fill={active ? '#FFB87A' : 'none'} />
        <path d="M8 12 h-2 M7 11 v2 M16 12 h2 M14 12 h.01" stroke={c} strokeWidth={sw} strokeLinecap="round" />
      </svg>);
    case 'star': return (
      <svg width="22" height="22" viewBox="0 0 24 24" fill="none">
        <path d="M12 3 l2.6 5.6 6 .7 -4.5 4.1 1.3 6 -5.4 -3.1 -5.4 3.1 1.3 -6 -4.5 -4.1 6 -.7 Z" stroke={c} strokeWidth={sw} strokeLinejoin="round" fill={active ? '#FFB87A' : 'none'} />
      </svg>);
    case 'shield': return (
      <svg width="22" height="22" viewBox="0 0 24 24" fill="none">
        <path d="M12 3 l8 3 v6 c0 4.5 -3.5 8 -8 9 -4.5 -1 -8 -4.5 -8 -9 V6 Z" stroke={c} strokeWidth={sw} strokeLinejoin="round" fill={active ? '#FFB87A' : 'none'} />
        <path d="M9 12 l2 2 4 -4" stroke={c} strokeWidth={sw} strokeLinecap="round" strokeLinejoin="round" />
      </svg>);
  }
}

function Header({ left, title, right, transparent }) {
  return (
    <div style={{
      padding: '14px 16px', display: 'flex', alignItems: 'center', gap: 12,
      background: transparent ? 'transparent' : T.c.bgSoft,
    }}>
      {left}
      <div style={{ flex: 1, fontFamily: T.font.display, fontSize: 19, fontWeight: 800, color: T.c.ink, textAlign: 'center' }}>{title}</div>
      {right || <div style={{ width: 44 }} />}
    </div>
  );
}

// Decorative floating shapes background
function FloatBg({ children, palette = ['#FFB347', '#FF6F91', '#7B5EA7', '#4ECDC4'] }) {
  return (
    <div style={{ position: 'absolute', inset: 0, overflow: 'hidden', pointerEvents: 'none' }}>
      <Sparkle x="8%"  y="6%"   size={22} c={palette[0]} delay={0} />
      <Sparkle x="86%" y="10%"  size={14} c={palette[1]} delay={0.5} />
      <Sparkle x="12%" y="32%"  size={18} c={palette[2]} delay={1.1} />
      <Sparkle x="78%" y="38%"  size={22} c={palette[3]} delay={0.3} />
      <Sparkle x="22%" y="78%"  size={14} c={palette[1]} delay={1.6} />
      <Sparkle x="82%" y="86%"  size={20} c={palette[0]} delay={0.9} />
      <div style={{ position: 'absolute', left: '-10%', top: '12%', width: 160, height: 90, background: '#fff', opacity: 0.5, borderRadius: 80, animation: 'cloudDrift 24s linear infinite' }} />
      <div style={{ position: 'absolute', right: '-12%', top: '46%', width: 130, height: 70, background: '#fff', opacity: 0.4, borderRadius: 80, animation: 'cloudDrift 28s 6s linear infinite' }} />
      {children}
    </div>
  );
}

function Sparkle({ x, y, size = 18, c = '#FFC93C', delay = 0 }) {
  return (
    <svg style={{ position: 'absolute', left: x, top: y, animation: `sparkleTwinkle 2.4s ${delay}s ease-in-out infinite` }}
         width={size} height={size} viewBox="0 0 24 24">
      <path d="M12 2 L13.5 9.5 L21 11 L13.5 12.5 L12 21 L10.5 12.5 L3 11 L10.5 9.5 Z" fill={c} />
    </svg>
  );
}

function Stars({ count = 3, filled = 0, size = 24, gap = 4 }) {
  return (
    <div style={{ display: 'inline-flex', gap }}>
      {Array.from({ length: count }).map((_, i) => (
        <svg key={i} width={size} height={size} viewBox="0 0 24 24">
          <path d="M12 2 l2.6 6 6.4 .6 -4.8 4.4 1.4 6.4 -5.6 -3.4 -5.6 3.4 1.4 -6.4 -4.8 -4.4 6.4 -.6 Z"
                fill={i < filled ? T.c.yellow : '#F2DBB6'}
                stroke={i < filled ? T.c.yellowDeep : '#D6BB94'} strokeWidth="1.5" strokeLinejoin="round" />
        </svg>
      ))}
    </div>
  );
}

// Map tajwid letter → color
function tajColor(t) {
  if (!t) return null;
  return ({ g: T.c.tajGhunnah, m: T.c.tajMadd, q: T.c.tajQalqalah, i: T.c.tajIdgham, k: T.c.tajIkhfa }[t]) || null;
}

Object.assign(window, {
  ChunkyBtn, IconBtn, Pill, ProgressBar, XPBar, Confetti, BottomNav,
  Header, FloatBg, Sparkle, Stars, NavIcon, tajColor,
});
