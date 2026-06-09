// MiniGames hub + 2 playable games + Parent Dashboard

// ─────────────────────────────────────────────────────────────
// MINI GAMES HUB
// ─────────────────────────────────────────────────────────────
function ScreenGames({ go, mascot }) {
  const [active, setActive] = React.useState(null); // 'susun' | 'tebak' | 'memory'
  const games = [
    { id: 'susun',  title: 'Susun Ayat',     sub: 'Urutkan kata yang acak',     icon: '🧩', bg: '#FF8B3D', deep: '#C8470B', play: true },
    { id: 'tebak',  title: 'Tebak Surat',    sub: 'Tebak dari ayat pertama',    icon: '🔍', bg: '#7B5EA7', deep: '#5A3F86', play: true },
    { id: 'memory', title: 'Memory Hijaiyah',sub: 'Cocokkan huruf hijaiyah',    icon: '🎴', bg: '#FF6F91', deep: '#C8456A', play: true },
    { id: 'puzzle', title: 'Puzzle Masjid',  sub: 'Susun gambar masjid',        icon: '🕌', bg: '#4ECDC4', deep: '#2BAFA5', play: false },
    { id: 'sambung',title: 'Sambung Ayat',   sub: 'Lengkapi potongan ayat',     icon: '🔗', bg: '#FFC93C', deep: '#E8A916', play: false },
  ];

  if (active === 'susun') return <GameSusunAyat onBack={() => setActive(null)} mascot={mascot} />;
  if (active === 'tebak') return <GameTebakSurat onBack={() => setActive(null)} mascot={mascot} />;
  if (active === 'memory') return <GameMemoryHijaiyah onBack={() => setActive(null)} mascot={mascot} />;

  return (
    <div style={{ flex: 1, background: T.c.bg, overflow: 'auto' }}>
      <div style={{ background: 'linear-gradient(180deg, #FFE3B8, transparent)', padding: '14px 18px 0' }}>
        <Header title="Bermain & Belajar" left={<IconBtn onClick={() => go('home')}>←</IconBtn>} transparent />
        <div style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '8px 0 16px' }}>
          <Mascot kind={mascot} size={80} />
          <div style={{
            background: '#fff', borderRadius: 18, padding: '10px 14px', flex: 1,
            boxShadow: T.shadow.soft,
          }}>
            <div style={{ fontFamily: T.font.display, fontSize: 14, fontWeight: 800, color: T.c.ink, lineHeight: 1.3 }}>
              Yuk main! Setiap menang dapat ⭐ bintang!
            </div>
          </div>
        </div>
      </div>

      <div style={{ padding: '0 18px 24px', display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
        {games.map(g => (
          <button key={g.id} onClick={() => g.play && setActive(g.id)} disabled={!g.play} style={{
            background: g.bg, border: 'none', borderRadius: 22, padding: 16,
            color: '#fff', textAlign: 'left', cursor: g.play ? 'pointer' : 'not-allowed',
            boxShadow: `0 6px 0 ${g.deep}`, opacity: g.play ? 1 : 0.6,
            position: 'relative', overflow: 'hidden',
            display: 'flex', flexDirection: 'column', gap: 4, minHeight: 130,
          }}>
            <div style={{ fontSize: 38, lineHeight: 1 }}>{g.icon}</div>
            <div style={{ fontFamily: T.font.display, fontSize: 16, fontWeight: 800, marginTop: 4 }}>{g.title}</div>
            <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, opacity: 0.9 }}>{g.sub}</div>
            {!g.play && (
              <div style={{ position:'absolute', top:8, right:8, background:'rgba(0,0,0,0.25)', color:'#fff',
                padding:'3px 8px', borderRadius:999, fontSize:10, fontWeight:800, fontFamily:T.font.body }}>SEGERA</div>
            )}
            {g.play && (
              <div style={{ position:'absolute', top:8, right:8, background:'rgba(255,255,255,0.25)',
                color:'#fff', padding:'3px 8px', borderRadius:999, fontSize:10, fontWeight:800, fontFamily:T.font.body }}>MAIN ▸</div>
            )}
          </button>
        ))}
      </div>

      <div style={{ padding: '0 18px 24px' }}>
        <SectionHead title="Skor Tertinggi" sub="minggu ini" />
        <div style={{ background: '#fff', borderRadius: 22, padding: 14, boxShadow: T.shadow.soft, display: 'flex', flexDirection: 'column', gap: 10 }}>
          <ScoreRow rank={1} name="Aisyah" score={1240} color="#FFC93C" />
          <ScoreRow rank={2} name="Yusuf" score={980} color="#C0C0C0" />
          <ScoreRow rank={3} name="Zaid" score={760} color="#CD7F32" />
        </div>
      </div>
    </div>
  );
}

function ScoreRow({ rank, name, score, color }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
      <div style={{
        width: 32, height: 32, borderRadius: '50%', background: color,
        display: 'flex', alignItems: 'center', justifyContent: 'center',
        fontFamily: T.font.display, fontWeight: 800, color: '#fff', fontSize: 14,
        boxShadow: 'inset 0 2px 0 rgba(255,255,255,0.4)',
      }}>{rank}</div>
      <div style={{ flex: 1, fontFamily: T.font.display, fontWeight: 800, fontSize: 14, color: T.c.ink }}>{name}</div>
      <div style={{ fontFamily: T.font.display, fontWeight: 800, color: T.c.orangeDeep }}>{score} ⭐</div>
    </div>
  );
}

// ─────────────────────────────────────────────────────────────
// GAME 1: Susun Ayat — drag-free reorder (tap to place)
// ─────────────────────────────────────────────────────────────
function GameSusunAyat({ onBack, mascot }) {
  // Use a short ayat: An-Nas 1 / Al-Falaq 2
  const target = ['مِن', 'شَرِّ', 'مَا', 'خَلَقَ']; // "Min syarri ma khalaq"
  const meaning = '"Dari kejahatan apa yang Dia ciptakan"';
  const [pool, setPool] = React.useState(() => shuffle([...target, ...['وَ', 'إِذَا']]));
  const [chosen, setChosen] = React.useState([]);
  const [state, setState] = React.useState('play'); // play | win | lose

  function shuffle(a) { return a.map(v => [Math.random(), v]).sort((x,y)=>x[0]-y[0]).map(v=>v[1]); }

  const pick = (w, i) => {
    if (state !== 'play') return;
    setChosen([...chosen, w]);
    setPool(pool.filter((_, j) => j !== i));
  };
  const unpick = (i) => {
    if (state !== 'play') return;
    const w = chosen[i];
    setChosen(chosen.filter((_, j) => j !== i));
    setPool([...pool, w]);
  };

  const check = () => {
    if (chosen.length !== target.length) return;
    const ok = chosen.every((w, i) => w === target[i]);
    setState(ok ? 'win' : 'lose');
  };

  const reset = () => {
    setPool(shuffle([...target, 'وَ', 'إِذَا']));
    setChosen([]);
    setState('play');
  };

  return (
    <div style={{ flex: 1, background: 'linear-gradient(180deg, #FFD89A, #FF8B3D)', overflow: 'hidden', position: 'relative', display: 'flex', flexDirection: 'column' }}>
      <Confetti active={state === 'win'} pieces={60} />
      <FloatBg palette={['#fff','#FFE099','#FFC993','#FF6F91']} />
      <div style={{ position: 'relative', padding: '14px 16px', display: 'flex', alignItems: 'center', gap: 10, color: '#fff' }}>
        <IconBtn onClick={onBack} bg="rgba(255,255,255,0.3)" color="#fff">←</IconBtn>
        <div style={{ flex: 1 }}>
          <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, opacity: 0.85, letterSpacing: 1 }}>MINI GAME</div>
          <div style={{ fontFamily: T.font.display, fontSize: 18, fontWeight: 800 }}>🧩 Susun Ayat</div>
        </div>
        <Pill bg="rgba(255,255,255,0.3)" color="#fff" icon="⏱">0:42</Pill>
      </div>

      <div style={{ position: 'relative', textAlign: 'center', padding: '4px 18px', color: '#fff' }}>
        <div style={{ fontFamily: T.font.body, fontSize: 13, fontWeight: 700, opacity: 0.95, lineHeight: 1.4 }}>Urutkan kata-kata berikut menjadi:</div>
        <div style={{ fontFamily: T.font.display, fontSize: 15, fontWeight: 800, marginTop: 2 }}>{meaning}</div>
      </div>

      {/* Answer slots */}
      <div style={{ position: 'relative', margin: '14px 16px', background: 'rgba(255,255,255,0.95)',
                    borderRadius: 22, padding: 18, minHeight: 100,
                    boxShadow: T.shadow.softLg, display: 'flex', justifyContent: 'flex-end',
                    direction: 'rtl', gap: 8, flexWrap: 'wrap', alignItems: 'center' }}>
        {chosen.length === 0 && (
          <div style={{ direction: 'ltr', fontFamily: T.font.body, fontSize: 13, color: T.c.inkMuted, fontWeight: 700 }}>Ketuk kata di bawah untuk menyusun</div>
        )}
        {chosen.map((w, i) => (
          <button key={i} onClick={() => unpick(i)} style={{
            background: state === 'win' ? T.c.green : state === 'lose' && w !== target[i] ? T.c.coral : T.c.orange,
            color: '#fff', border: 'none', padding: '10px 14px', borderRadius: 14,
            fontFamily: T.font.arabic, fontSize: 26, cursor: state === 'play' ? 'pointer' : 'default',
            boxShadow: `0 3px 0 ${T.c.orangeDeep}`,
          }}>{w}</button>
        ))}
      </div>

      {/* Pool */}
      <div style={{ position: 'relative', flex: 1, padding: '0 16px', display: 'flex', flexDirection: 'column', justifyContent: 'flex-end' }}>
        <div style={{ direction: 'rtl', display: 'flex', flexWrap: 'wrap', gap: 8, justifyContent: 'center', padding: '0 0 16px' }}>
          {pool.map((w, i) => (
            <button key={`${w}-${i}`} onClick={() => pick(w, i)} style={{
              background: '#fff', color: T.c.ink, border: 'none', padding: '10px 14px', borderRadius: 14,
              fontFamily: T.font.arabic, fontSize: 26, cursor: 'pointer',
              boxShadow: '0 4px 0 rgba(61,44,30,0.18)',
            }}>{w}</button>
          ))}
        </div>
      </div>

      {/* Result + actions */}
      <div style={{ position: 'relative', padding: '12px 18px 18px', background: 'rgba(255,255,255,0.18)', backdropFilter: 'blur(8px)' }}>
        {state === 'win' && (
          <div style={{ textAlign: 'center', color: '#fff', marginBottom: 12 }}>
            <div style={{ fontFamily: T.font.display, fontSize: 22, fontWeight: 800, textShadow: '0 2px 0 rgba(0,0,0,0.2)' }}>Benar! 🌟</div>
            <div style={{ fontFamily: T.font.body, fontSize: 12, fontWeight: 700, opacity: 0.95 }}>+30 XP · +10 koin</div>
          </div>
        )}
        {state === 'lose' && (
          <div style={{ textAlign: 'center', color: '#fff', marginBottom: 12 }}>
            <div style={{ fontFamily: T.font.display, fontSize: 18, fontWeight: 800 }}>Hampir! Coba lagi ya 💪</div>
          </div>
        )}
        <div style={{ display: 'flex', gap: 10 }}>
          {state === 'play'
            ? <ChunkyBtn fullWidth size="lg" color="green" deep={T.c.greenDeep} onClick={check} disabled={chosen.length !== target.length}>Periksa</ChunkyBtn>
            : <>
                <ChunkyBtn fullWidth color="purple" deep={T.c.purpleDeep} onClick={reset}>🔁 Coba Lagi</ChunkyBtn>
                <ChunkyBtn fullWidth color="orange" onClick={onBack}>Selesai</ChunkyBtn>
              </>
          }
        </div>
      </div>
    </div>
  );
}

// ─────────────────────────────────────────────────────────────
// GAME 2: Tebak Surat — multiple choice
// ─────────────────────────────────────────────────────────────
function GameTebakSurat({ onBack, mascot }) {
  const qs = [
    { hint: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ', a: 'Al-Ikhlas', choices: ['Al-Ikhlas', 'Al-Kausar', 'Al-Falaq', 'Al-Fatihah'] },
    { hint: 'قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ', a: 'Al-Falaq', choices: ['An-Nas', 'Al-Falaq', 'Al-Kafirun', 'Al-Masad'] },
    { hint: 'إِنَّآ أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ', a: 'Al-Kausar', choices: ['Al-Kausar', 'Al-Maun', 'An-Nasr', 'Quraisy'] },
  ];
  const [qi, setQi] = React.useState(0);
  const [pick, setPick] = React.useState(null);
  const [score, setScore] = React.useState(0);
  const q = qs[qi];
  const done = qi >= qs.length;

  const onPick = (c) => {
    if (pick) return;
    setPick(c);
    if (c === q.a) setScore(s => s + 1);
    setTimeout(() => {
      setPick(null);
      setQi(i => i + 1);
    }, 1100);
  };

  if (done) {
    return (
      <div style={{ flex: 1, background: 'linear-gradient(180deg, #D9C9FF, #7B5EA7)', position: 'relative', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: 24, color: '#fff', textAlign: 'center' }}>
        <Confetti active={score >= 2} pieces={60} />
        <div style={{ marginBottom: 16 }}><Mascot kind={mascot} size={140} mood="cheer" /></div>
        <div style={{ fontFamily: T.font.display, fontSize: 32, fontWeight: 800, textShadow: '0 3px 0 rgba(0,0,0,0.2)' }}>Skor: {score}/{qs.length}</div>
        <div style={{ fontFamily: T.font.body, fontSize: 14, fontWeight: 700, opacity: 0.95, marginTop: 6 }}>{score === qs.length ? 'Sempurna! MasyaAllah 🌟' : score >= 2 ? 'Hebat! Lanjutkan!' : 'Belajar lagi ya 💪'}</div>
        <div style={{ marginTop: 20 }}><Stars count={3} filled={score} size={40} gap={8} /></div>
        <div style={{ display: 'flex', gap: 10, marginTop: 26 }}>
          <ChunkyBtn color="yellow" deep="#B07B00" onClick={() => { setQi(0); setScore(0); }}>🔁 Main Lagi</ChunkyBtn>
          <ChunkyBtn color="orange" onClick={onBack}>Selesai</ChunkyBtn>
        </div>
      </div>
    );
  }

  return (
    <div style={{ flex: 1, background: 'linear-gradient(180deg, #D9C9FF, #7B5EA7)', overflow: 'auto', position: 'relative' }}>
      <FloatBg palette={['#fff','#E0CCFF','#A88DD9','#FFC993']} />
      <div style={{ position: 'relative', padding: '14px 16px', display: 'flex', alignItems: 'center', gap: 10, color: '#fff' }}>
        <IconBtn onClick={onBack} bg="rgba(255,255,255,0.3)" color="#fff">←</IconBtn>
        <div style={{ flex: 1 }}>
          <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, opacity: 0.85, letterSpacing: 1 }}>MINI GAME</div>
          <div style={{ fontFamily: T.font.display, fontSize: 18, fontWeight: 800 }}>🔍 Tebak Surat</div>
        </div>
        <Pill bg="rgba(255,255,255,0.3)" color="#fff">{qi + 1}/{qs.length}</Pill>
      </div>

      <div style={{ position: 'relative', padding: '0 18px', display: 'flex', justifyContent: 'center', gap: 4, marginBottom: 16 }}>
        {qs.map((_, i) => (
          <div key={i} style={{ flex: 1, height: 8, borderRadius: 999, background: i < qi ? '#FFC93C' : i === qi ? '#fff' : 'rgba(255,255,255,0.3)' }} />
        ))}
      </div>

      <div style={{ position: 'relative', textAlign: 'center', padding: '8px 24px', color: '#fff' }}>
        <div style={{ fontFamily: T.font.body, fontSize: 13, fontWeight: 700, opacity: 0.9 }}>Ini ayat pertama dari surat apa?</div>
      </div>

      <div style={{ position: 'relative', margin: '14px 18px', background: '#fff', borderRadius: 26, padding: '28px 18px', textAlign: 'center', boxShadow: T.shadow.softLg }}>
        <div style={{ fontFamily: T.font.arabic, fontSize: 40, color: T.c.ink, lineHeight: 1.8, direction: 'rtl' }}>{q.hint}</div>
      </div>

      <div style={{ position: 'relative', padding: '0 18px 18px', display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
        {q.choices.map(c => {
          const correct = pick && c === q.a;
          const wrong = pick === c && c !== q.a;
          const bg = correct ? T.c.green : wrong ? T.c.coral : '#fff';
          const color = correct || wrong ? '#fff' : T.c.ink;
          const deep = correct ? T.c.greenDeep : wrong ? '#C8456A' : '#D6BB94';
          return (
            <button key={c} onClick={() => onPick(c)} style={{
              background: bg, color, border: 'none', padding: '16px 12px', borderRadius: 18,
              fontFamily: T.font.display, fontWeight: 800, fontSize: 15, cursor: pick ? 'default' : 'pointer',
              boxShadow: `0 5px 0 ${deep}`, transition: 'all 200ms',
            }}>{c}</button>
          );
        })}
      </div>

      <div style={{ position: 'relative', display: 'flex', alignItems: 'flex-end', gap: 6, padding: '0 18px 24px' }}>
        <Mascot kind={mascot} size={70} />
        <div style={{ background: '#fff', padding: '8px 14px', borderRadius: 16, fontFamily: T.font.display, fontWeight: 800, fontSize: 13, color: T.c.ink, boxShadow: T.shadow.soft, marginBottom: 8 }}>
          {pick === q.a ? 'Hebat! 🌟' : pick ? 'Hampir!' : 'Pilih dengan teliti ya...'}
        </div>
      </div>
    </div>
  );
}

// ─────────────────────────────────────────────────────────────
// GAME 3: Memory Hijaiyah (matching pairs)
// ─────────────────────────────────────────────────────────────
function GameMemoryHijaiyah({ onBack, mascot }) {
  const letters = ['ا','ب','ت','ث','ج','ح'];
  const [cards, setCards] = React.useState(() => buildCards(letters));
  const [flipped, setFlipped] = React.useState([]); // indexes currently shown
  const [matched, setMatched] = React.useState([]);
  const [moves, setMoves] = React.useState(0);

  function buildCards(ls) {
    const pairs = [...ls, ...ls].map((c, i) => ({ id: i, letter: c }));
    return pairs.sort(() => Math.random() - 0.5);
  }

  const click = (i) => {
    if (flipped.includes(i) || matched.includes(i)) return;
    if (flipped.length === 2) return;
    const nf = [...flipped, i];
    setFlipped(nf);
    if (nf.length === 2) {
      setMoves(m => m + 1);
      if (cards[nf[0]].letter === cards[nf[1]].letter) {
        setTimeout(() => { setMatched(m => [...m, ...nf]); setFlipped([]); }, 500);
      } else {
        setTimeout(() => setFlipped([]), 900);
      }
    }
  };

  const won = matched.length === cards.length;
  const reset = () => { setCards(buildCards(letters)); setFlipped([]); setMatched([]); setMoves(0); };

  return (
    <div style={{ flex: 1, background: 'linear-gradient(180deg, #FFD3DD, #FF6F91)', overflow: 'auto', position: 'relative' }}>
      <Confetti active={won} pieces={70} />
      <FloatBg palette={['#fff','#FFE3CC','#FFC93C','#FF8B3D']} />

      <div style={{ position: 'relative', padding: '14px 16px', display: 'flex', alignItems: 'center', gap: 10, color: '#fff' }}>
        <IconBtn onClick={onBack} bg="rgba(255,255,255,0.3)" color="#fff">←</IconBtn>
        <div style={{ flex: 1 }}>
          <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, opacity: 0.85, letterSpacing: 1 }}>MINI GAME</div>
          <div style={{ fontFamily: T.font.display, fontSize: 18, fontWeight: 800 }}>🎴 Memory Hijaiyah</div>
        </div>
        <Pill bg="rgba(255,255,255,0.3)" color="#fff">{moves} gerakan</Pill>
      </div>

      <div style={{ position: 'relative', textAlign: 'center', padding: '4px 18px 14px', color: '#fff' }}>
        <div style={{ fontFamily: T.font.body, fontSize: 13, fontWeight: 700, opacity: 0.95 }}>Cocokkan pasangan huruf yang sama!</div>
      </div>

      <div style={{ position: 'relative', padding: '0 18px', display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 10 }}>
        {cards.map((c, i) => {
          const open = flipped.includes(i) || matched.includes(i);
          const isMatched = matched.includes(i);
          return (
            <button key={c.id} onClick={() => click(i)} style={{
              aspectRatio: '1', borderRadius: 18, border: 'none', cursor: 'pointer',
              background: open ? (isMatched ? T.c.green : '#fff') : 'linear-gradient(135deg, #7B5EA7 0%, #5A3F86 100%)',
              color: open ? (isMatched ? '#fff' : T.c.ink) : '#fff',
              fontFamily: T.font.arabic, fontSize: 38,
              boxShadow: open ? '0 5px 0 rgba(0,0,0,0.15)' : '0 5px 0 #432A6A',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              transition: 'all 200ms',
              transform: open ? 'rotateY(0deg)' : 'rotateY(0deg) scale(1)',
            }}>
              {open ? c.letter : <span style={{ fontFamily: T.font.display, fontSize: 28, opacity: 0.5 }}>★</span>}
            </button>
          );
        })}
      </div>

      <div style={{ position: 'relative', padding: '18px 18px 24px', display: 'flex', alignItems: 'flex-end', gap: 8 }}>
        <Mascot kind={mascot} size={70} />
        <div style={{ background: '#fff', padding: '8px 14px', borderRadius: 16, fontFamily: T.font.display, fontWeight: 800, fontSize: 13, color: T.c.ink, boxShadow: T.shadow.soft, marginBottom: 8, flex: 1 }}>
          {won ? 'MasyaAllah! Hebat! 🌟' : matched.length > 0 ? `Bagus! ${matched.length/2} pasangan!` : 'Ingat-ingat letaknya ya!'}
        </div>
      </div>

      {won && (
        <div style={{ position: 'relative', padding: '0 18px 24px' }}>
          <ChunkyBtn fullWidth size="lg" color="yellow" deep="#B07B00" onClick={reset}>🔁 Main Lagi</ChunkyBtn>
        </div>
      )}
    </div>
  );
}

// ─────────────────────────────────────────────────────────────
// PARENT DASHBOARD
// ─────────────────────────────────────────────────────────────
function ScreenParent({ go, kid }) {
  const week = [
    { d: 'Sen', m: 18 }, { d: 'Sel', m: 24 }, { d: 'Rab', m: 12 }, { d: 'Kam', m: 28 },
    { d: 'Jum', m: 32 }, { d: 'Sab', m: 20 }, { d: 'Min', m: 8 },
  ];
  const max = Math.max(...week.map(x => x.m));

  return (
    <div style={{ flex: 1, background: T.c.bg, overflow: 'auto' }}>
      {/* Hero */}
      <div style={{
        background: 'linear-gradient(135deg, #2B7CD9 0%, #5A3F86 100%)',
        padding: '14px 18px 28px', color: '#fff', position: 'relative', overflow: 'hidden',
      }}>
        <FloatBg palette={['rgba(255,255,255,0.4)','rgba(255,255,255,0.2)','#5BC8F7','#FFC93C']} />
        <Header transparent
          left={<IconBtn onClick={() => go('home')} bg="rgba(255,255,255,0.2)" color="#fff">←</IconBtn>}
          title=""
          right={<IconBtn bg="rgba(255,255,255,0.2)" color="#fff">⚙</IconBtn>}
        />
        <div style={{ display: 'flex', alignItems: 'center', gap: 10, padding: '4px 0', position: 'relative' }}>
          <div style={{ width: 44, height: 44, borderRadius: 14, background: 'rgba(255,255,255,0.18)', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 22 }}>🛡️</div>
          <div style={{ flex: 1 }}>
            <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, opacity: 0.8, letterSpacing: 1 }}>MODE ORANG TUA</div>
            <div style={{ fontFamily: T.font.display, fontSize: 20, fontWeight: 800 }}>Progress {kid.name}</div>
          </div>
        </div>
      </div>

      {/* Stats row */}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10, padding: 18, marginTop: -16, position: 'relative' }}>
        <ParentStat icon="📖" label="Surat selesai" value="4 / 37" color={T.c.purple} />
        <ParentStat icon="⏱" label="Belajar hari ini" value="28 mnt" color={T.c.orange} />
        <ParentStat icon="🔥" label="Streak" value={`${kid.streak} hari`} color={T.c.coral} />
        <ParentStat icon="🎯" label="Akurasi tajwid" value="92%" color={T.c.green} />
      </div>

      {/* Weekly bar chart */}
      <div style={{ padding: '0 18px' }}>
        <SectionHead title="Aktivitas Minggu Ini" sub="menit/hari" />
        <div style={{ background: '#fff', borderRadius: 22, padding: 18, boxShadow: T.shadow.soft }}>
          <div style={{ display: 'flex', alignItems: 'flex-end', justifyContent: 'space-between', gap: 8, height: 130 }}>
            {week.map((d, i) => (
              <div key={d.d} style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 6 }}>
                <div style={{
                  width: '100%', height: `${(d.m/max)*100}%`,
                  background: i === 3 ? 'linear-gradient(180deg, #FF8B3D, #E96A12)' : 'linear-gradient(180deg, #FFD89A, #FFC07A)',
                  borderRadius: '10px 10px 4px 4px',
                  position: 'relative', minHeight: 8,
                }}>
                  <div style={{ position: 'absolute', top: -18, left: '50%', transform: 'translateX(-50%)',
                                fontFamily: T.font.display, fontSize: 10, fontWeight: 800, color: T.c.inkSoft }}>{d.m}</div>
                </div>
                <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, color: i === 3 ? T.c.orangeDeep : T.c.inkSoft }}>{d.d}</div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Goal & screen time */}
      <div style={{ padding: '18px 18px 0' }}>
        <SectionHead title="Target Harian" />
        <div style={{ background: '#fff', borderRadius: 22, padding: 16, boxShadow: T.shadow.soft }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
            <div style={{ flex: 1 }}>
              <div style={{ fontFamily: T.font.display, fontWeight: 800, fontSize: 14, color: T.c.ink }}>Belajar 30 menit / hari</div>
              <div style={{ fontFamily: T.font.body, fontSize: 12, color: T.c.inkSoft, fontWeight: 600, marginTop: 2 }}>28 / 30 menit hari ini</div>
            </div>
            <div style={{ fontFamily: T.font.display, fontWeight: 800, fontSize: 22, color: T.c.green }}>93%</div>
          </div>
          <div style={{ marginTop: 10 }}><ProgressBar value={93} color={T.c.green} /></div>
        </div>
      </div>

      {/* Settings */}
      <div style={{ padding: '18px 18px 24px' }}>
        <SectionHead title="Pengaturan" />
        <div style={{ background: '#fff', borderRadius: 22, padding: 6, boxShadow: T.shadow.soft }}>
          <SettingRow icon="🔔" title="Pengingat belajar" sub="Setiap 16:00" onRight />
          <SettingRow icon="⏰" title="Batas screen time" sub="45 menit/hari" />
          <SettingRow icon="📵" title="Mode tidak ganggu" sub="20:00 - 06:00" onRight />
          <SettingRow icon="🎁" title="Hadiah dunia nyata" sub="Atur poin → hadiah" />
        </div>
      </div>
    </div>
  );
}

function ParentStat({ icon, label, value, color }) {
  return (
    <div style={{ background: '#fff', borderRadius: 18, padding: 14, boxShadow: T.shadow.soft, display: 'flex', alignItems: 'center', gap: 10 }}>
      <div style={{ width: 38, height: 38, borderRadius: 12, background: color + '20', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 18, flexShrink: 0 }}>{icon}</div>
      <div style={{ minWidth: 0 }}>
        <div style={{ fontFamily: T.font.display, fontWeight: 800, fontSize: 15, color: T.c.ink }}>{value}</div>
        <div style={{ fontFamily: T.font.body, fontSize: 10, color: T.c.inkSoft, fontWeight: 700 }}>{label}</div>
      </div>
    </div>
  );
}

function SettingRow({ icon, title, sub, onRight }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '10px 12px', borderBottom: `1px solid ${T.c.line}` }}>
      <div style={{ width: 36, height: 36, borderRadius: 10, background: T.c.bgDeep, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 18 }}>{icon}</div>
      <div style={{ flex: 1 }}>
        <div style={{ fontFamily: T.font.body, fontWeight: 800, fontSize: 13, color: T.c.ink }}>{title}</div>
        <div style={{ fontFamily: T.font.body, fontSize: 11, color: T.c.inkSoft, fontWeight: 600 }}>{sub}</div>
      </div>
      <div style={{
        width: 40, height: 22, borderRadius: 999,
        background: onRight ? T.c.green : T.c.inkMuted, position: 'relative',
      }}>
        <div style={{
          width: 18, height: 18, borderRadius: '50%', background: '#fff',
          position: 'absolute', top: 2, left: onRight ? 20 : 2, transition: 'all 180ms',
          boxShadow: '0 2px 4px rgba(0,0,0,0.2)',
        }} />
      </div>
    </div>
  );
}

Object.assign(window, { ScreenGames, ScreenParent });
