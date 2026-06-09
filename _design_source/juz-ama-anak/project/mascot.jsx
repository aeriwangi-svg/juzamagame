// Mascot SVG components — friendly islamic kids with chunky Duolingo-vibe shapes.
// Exports on window: Mascot, MascotList
//   <Mascot kind="yusuf" size={140} mood="happy" />
//   kinds: yusuf (boy + peci), aisyah (girl + hijab), burpi (bird), mimi (cat)
//   moods: happy | cheer | think | sleep

const MASCOT_KINDS = ['yusuf', 'aisyah', 'burpi', 'mimi'];

function MascotYusuf({ size = 140, mood = 'happy', float = true }) {
  const id = React.useId();
  return (
    <svg width={size} height={size} viewBox="0 0 200 200" style={{ display: 'block', overflow: 'visible' }}>
      <defs>
        <radialGradient id={`shadow-${id}`} cx="0.5" cy="0.5" r="0.5">
          <stop offset="0%" stopColor="rgba(61,44,30,0.35)" />
          <stop offset="100%" stopColor="rgba(61,44,30,0)" />
        </radialGradient>
      </defs>
      <ellipse cx="100" cy="185" rx="50" ry="6" fill={`url(#shadow-${id})`} />
      <g style={{ transformOrigin: '100px 100px', animation: float ? `mascotFloat 3.6s ease-in-out infinite` : 'none' }}>
        {/* body — chunky purple thobe */}
        <path d="M 60 175 Q 60 130 100 130 Q 140 130 140 175 Z" fill="#7B5EA7" />
        <path d="M 60 175 Q 60 130 100 130 Q 140 130 140 175 Z" fill="none" stroke="#5A3F86" strokeWidth="4" />
        {/* arms */}
        <ellipse cx="58"  cy="155" rx="14" ry="18" fill="#7B5EA7" stroke="#5A3F86" strokeWidth="4" />
        <ellipse cx="142" cy="155" rx="14" ry="18" fill="#7B5EA7" stroke="#5A3F86" strokeWidth="4" />
        {/* head */}
        <circle cx="100" cy="92" r="44" fill="#FFD9B3" stroke="#C99372" strokeWidth="4" />
        {/* peci/kopiah */}
        <path d="M 60 70 Q 60 48 100 48 Q 140 48 140 70 L 140 76 L 60 76 Z" fill="#1B1840" />
        <path d="M 60 70 Q 60 48 100 48 Q 140 48 140 70 L 140 76 L 60 76 Z" fill="none" stroke="#0E0A2A" strokeWidth="4" />
        <rect x="58" y="74" width="84" height="6" rx="3" fill="#0E0A2A" />
        {/* star on peci */}
        <path d="M 100 56 l 3 6 6 1 -4.5 4 1 6 -5.5 -3 -5.5 3 1 -6 -4.5 -4 6 -1 z" fill="#FFC93C" />
        {/* cheeks */}
        <circle cx="72"  cy="106" r="7" fill="#FF8FA8" opacity="0.7" />
        <circle cx="128" cy="106" r="7" fill="#FF8FA8" opacity="0.7" />
        {/* eyes */}
        {mood === 'sleep' ? (
          <g stroke="#3D2C1E" strokeWidth="4" strokeLinecap="round" fill="none">
            <path d="M 78 98 q 6 -6 12 0" />
            <path d="M 110 98 q 6 -6 12 0" />
          </g>
        ) : (
          <g fill="#3D2C1E">
            <circle cx="84" cy="98" r="6" />
            <circle cx="116" cy="98" r="6" />
            <circle cx="86" cy="96" r="2" fill="#fff" />
            <circle cx="118" cy="96" r="2" fill="#fff" />
          </g>
        )}
        {/* mouth */}
        {mood === 'cheer'
          ? <path d="M 86 116 Q 100 132 114 116 L 110 116 Q 100 124 90 116 Z" fill="#E63946" stroke="#3D2C1E" strokeWidth="3" strokeLinejoin="round" />
          : <path d="M 88 116 Q 100 126 112 116" stroke="#3D2C1E" strokeWidth="4" fill="none" strokeLinecap="round" />
        }
      </g>
    </svg>
  );
}

function MascotAisyah({ size = 140, mood = 'happy', float = true }) {
  const id = React.useId();
  return (
    <svg width={size} height={size} viewBox="0 0 200 200" style={{ display: 'block', overflow: 'visible' }}>
      <defs>
        <radialGradient id={`shadow-${id}`} cx="0.5" cy="0.5" r="0.5">
          <stop offset="0%" stopColor="rgba(61,44,30,0.35)" />
          <stop offset="100%" stopColor="rgba(61,44,30,0)" />
        </radialGradient>
      </defs>
      <ellipse cx="100" cy="185" rx="50" ry="6" fill={`url(#shadow-${id})`} />
      <g style={{ transformOrigin: '100px 100px', animation: float ? `mascotFloat 3.6s ease-in-out infinite` : 'none' }}>
        {/* dress (gamis) */}
        <path d="M 56 180 Q 56 128 100 128 Q 144 128 144 180 Z" fill="#FF6F91" />
        <path d="M 56 180 Q 56 128 100 128 Q 144 128 144 180 Z" fill="none" stroke="#C8456A" strokeWidth="4" />
        {/* arms */}
        <ellipse cx="56"  cy="156" rx="14" ry="18" fill="#FF6F91" stroke="#C8456A" strokeWidth="4" />
        <ellipse cx="144" cy="156" rx="14" ry="18" fill="#FF6F91" stroke="#C8456A" strokeWidth="4" />
        {/* hijab back drape */}
        <path d="M 52 80 Q 52 38 100 38 Q 148 38 148 80 L 148 140 Q 130 132 100 132 Q 70 132 52 140 Z" fill="#FFB7C5" />
        <path d="M 52 80 Q 52 38 100 38 Q 148 38 148 80 L 148 140 Q 130 132 100 132 Q 70 132 52 140 Z" fill="none" stroke="#C8456A" strokeWidth="4" />
        {/* face */}
        <ellipse cx="100" cy="96" rx="36" ry="38" fill="#FFD9B3" stroke="#C99372" strokeWidth="4" />
        {/* hijab front */}
        <path d="M 64 78 Q 64 48 100 48 Q 136 48 136 78 Q 136 96 122 96 L 78 96 Q 64 96 64 78 Z" fill="#FFB7C5" />
        <path d="M 64 78 Q 64 48 100 48 Q 136 48 136 78 Q 136 96 122 96 L 78 96 Q 64 96 64 78 Z" fill="none" stroke="#C8456A" strokeWidth="4" />
        {/* little flower on hijab */}
        <g transform="translate(76 64)">
          <circle r="6" fill="#FFC93C" />
          <circle cx="-6" cy="0" r="4" fill="#FFC93C" />
          <circle cx="6" cy="0" r="4" fill="#FFC93C" />
          <circle cx="0" cy="-6" r="4" fill="#FFC93C" />
          <circle cx="0" cy="6" r="4" fill="#FFC93C" />
          <circle r="3" fill="#E96A12" />
        </g>
        {/* cheeks */}
        <circle cx="78"  cy="108" r="6" fill="#FF8FA8" opacity="0.7" />
        <circle cx="122" cy="108" r="6" fill="#FF8FA8" opacity="0.7" />
        {/* eyes */}
        {mood === 'sleep' ? (
          <g stroke="#3D2C1E" strokeWidth="4" strokeLinecap="round" fill="none">
            <path d="M 82 102 q 6 -6 12 0" />
            <path d="M 106 102 q 6 -6 12 0" />
          </g>
        ) : (
          <g fill="#3D2C1E">
            <circle cx="88" cy="102" r="5.5" />
            <circle cx="112" cy="102" r="5.5" />
            <circle cx="90" cy="100" r="1.8" fill="#fff" />
            <circle cx="114" cy="100" r="1.8" fill="#fff" />
            {/* lashes */}
            <path d="M 82 96 l 3 -3 M 117 96 l -3 -3 M 94 96 l -1 -3 M 105 96 l 1 -3" stroke="#3D2C1E" strokeWidth="2.5" fill="none" strokeLinecap="round" />
          </g>
        )}
        {/* mouth */}
        {mood === 'cheer'
          ? <path d="M 90 118 Q 100 132 110 118 L 107 118 Q 100 124 93 118 Z" fill="#E63946" stroke="#3D2C1E" strokeWidth="3" strokeLinejoin="round" />
          : <path d="M 92 118 Q 100 126 108 118" stroke="#3D2C1E" strokeWidth="4" fill="none" strokeLinecap="round" />
        }
      </g>
    </svg>
  );
}

function MascotBurpi({ size = 140, float = true }) {
  const id = React.useId();
  return (
    <svg width={size} height={size} viewBox="0 0 200 200" style={{ display: 'block', overflow: 'visible' }}>
      <defs>
        <radialGradient id={`shadow-${id}`} cx="0.5" cy="0.5" r="0.5">
          <stop offset="0%" stopColor="rgba(61,44,30,0.35)" />
          <stop offset="100%" stopColor="rgba(61,44,30,0)" />
        </radialGradient>
      </defs>
      <ellipse cx="100" cy="185" rx="46" ry="6" fill={`url(#shadow-${id})`} />
      <g style={{ transformOrigin: '100px 100px', animation: float ? `mascotFloat 3s ease-in-out infinite` : 'none' }}>
        {/* body */}
        <ellipse cx="100" cy="118" rx="58" ry="56" fill="#5BC8F7" stroke="#2A8FC4" strokeWidth="4" />
        {/* belly */}
        <ellipse cx="100" cy="130" rx="36" ry="30" fill="#E8F7FF" />
        {/* wings */}
        <ellipse cx="50"  cy="120" rx="14" ry="22" fill="#5BC8F7" stroke="#2A8FC4" strokeWidth="4" transform="rotate(-20 50 120)" />
        <ellipse cx="150" cy="120" rx="14" ry="22" fill="#5BC8F7" stroke="#2A8FC4" strokeWidth="4" transform="rotate(20 150 120)" />
        {/* turban (tiny) */}
        <path d="M 64 72 Q 64 50 100 50 Q 136 50 136 72 Q 130 80 100 80 Q 70 80 64 72 Z" fill="#FFFBEA" stroke="#E8A916" strokeWidth="4" />
        <rect x="62" y="70" width="76" height="10" rx="5" fill="#FFC93C" />
        {/* eyes */}
        <circle cx="84" cy="106" r="9" fill="#fff" stroke="#3D2C1E" strokeWidth="3" />
        <circle cx="116" cy="106" r="9" fill="#fff" stroke="#3D2C1E" strokeWidth="3" />
        <circle cx="86" cy="108" r="5" fill="#3D2C1E" />
        <circle cx="118" cy="108" r="5" fill="#3D2C1E" />
        <circle cx="87" cy="106" r="1.6" fill="#fff" />
        <circle cx="119" cy="106" r="1.6" fill="#fff" />
        {/* beak */}
        <path d="M 92 124 L 108 124 L 100 134 Z" fill="#FFC93C" stroke="#E8A916" strokeWidth="3" strokeLinejoin="round" />
        {/* cheeks */}
        <circle cx="74"  cy="124" r="6" fill="#FF8FA8" opacity="0.7" />
        <circle cx="126" cy="124" r="6" fill="#FF8FA8" opacity="0.7" />
        {/* feet */}
        <path d="M 88 172 l -6 8 M 88 172 l 0 8 M 88 172 l 6 8" stroke="#E8A916" strokeWidth="4" strokeLinecap="round" />
        <path d="M 112 172 l -6 8 M 112 172 l 0 8 M 112 172 l 6 8" stroke="#E8A916" strokeWidth="4" strokeLinecap="round" />
      </g>
    </svg>
  );
}

function MascotMimi({ size = 140, float = true }) {
  const id = React.useId();
  return (
    <svg width={size} height={size} viewBox="0 0 200 200" style={{ display: 'block', overflow: 'visible' }}>
      <defs>
        <radialGradient id={`shadow-${id}`} cx="0.5" cy="0.5" r="0.5">
          <stop offset="0%" stopColor="rgba(61,44,30,0.35)" />
          <stop offset="100%" stopColor="rgba(61,44,30,0)" />
        </radialGradient>
      </defs>
      <ellipse cx="100" cy="185" rx="46" ry="6" fill={`url(#shadow-${id})`} />
      <g style={{ transformOrigin: '100px 100px', animation: float ? `mascotFloat 3.4s ease-in-out infinite` : 'none' }}>
        {/* body */}
        <ellipse cx="100" cy="138" rx="50" ry="42" fill="#FFC993" stroke="#C58A4A" strokeWidth="4" />
        {/* head */}
        <circle cx="100" cy="90" r="46" fill="#FFC993" stroke="#C58A4A" strokeWidth="4" />
        {/* ears */}
        <path d="M 60 62 L 56 30 L 88 52 Z" fill="#FFC993" stroke="#C58A4A" strokeWidth="4" strokeLinejoin="round" />
        <path d="M 140 62 L 144 30 L 112 52 Z" fill="#FFC993" stroke="#C58A4A" strokeWidth="4" strokeLinejoin="round" />
        <path d="M 64 56 L 64 38 L 80 50 Z" fill="#FF8FA8" />
        <path d="M 136 56 L 136 38 L 120 50 Z" fill="#FF8FA8" />
        {/* stripes */}
        <path d="M 70 70 q 6 -6 12 0  M 60 86 q 8 -4 14 0  M 130 86 q -8 -4 -14 0  M 130 70 q -6 -6 -12 0" stroke="#C58A4A" strokeWidth="3" fill="none" strokeLinecap="round" />
        {/* eyes */}
        <ellipse cx="84"  cy="92" rx="6" ry="8" fill="#3D2C1E" />
        <ellipse cx="116" cy="92" rx="6" ry="8" fill="#3D2C1E" />
        <circle cx="85" cy="90" r="2" fill="#fff" />
        <circle cx="117" cy="90" r="2" fill="#fff" />
        {/* nose + mouth */}
        <path d="M 96 104 L 104 104 L 100 110 Z" fill="#FF8FA8" stroke="#3D2C1E" strokeWidth="2" />
        <path d="M 100 110 Q 100 116 92 118  M 100 110 Q 100 116 108 118" stroke="#3D2C1E" strokeWidth="3" fill="none" strokeLinecap="round" />
        {/* whiskers */}
        <path d="M 72 108 l -14 -2  M 72 112 l -14 2  M 128 108 l 14 -2  M 128 112 l 14 2"
              stroke="#3D2C1E" strokeWidth="2" strokeLinecap="round" />
        {/* tiny turban */}
        <path d="M 64 50 Q 64 26 100 26 Q 136 26 136 50 Q 130 56 100 56 Q 70 56 64 50 Z" fill="#7B5EA7" stroke="#5A3F86" strokeWidth="4" />
      </g>
    </svg>
  );
}

function Mascot({ kind = 'yusuf', size = 140, mood = 'happy', float = true }) {
  if (kind === 'aisyah') return <MascotAisyah size={size} mood={mood} float={float} />;
  if (kind === 'burpi') return <MascotBurpi size={size} float={float} />;
  if (kind === 'mimi') return <MascotMimi size={size} float={float} />;
  return <MascotYusuf size={size} mood={mood} float={float} />;
}

// Small avatar tile for mascot picker
function MascotAvatar({ kind, size = 56, bg = '#FFF4E6', ring }) {
  return (
    <div style={{
      width: size, height: size, borderRadius: '50%',
      background: bg, display: 'flex', alignItems: 'center', justifyContent: 'center',
      boxShadow: ring ? `0 0 0 4px ${ring}` : 'none',
      overflow: 'hidden', flexShrink: 0,
    }}>
      <div style={{ marginTop: 4 }}>
        <Mascot kind={kind} size={size - 6} float={false} />
      </div>
    </div>
  );
}

Object.assign(window, { Mascot, MascotAvatar, MASCOT_KINDS });
