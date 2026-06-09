// Surah list, Reader, Hafalan mode, Reward screens.

// ─────────────────────────────────────────────────────────────
// SURAH LIST
// ─────────────────────────────────────────────────────────────
function ScreenSurahList({ go }) {
  const [tab, setTab] = React.useState('all');
  const filtered = tab === 'progress'
    ? D.juz30.filter(s => s.progress > 0 && s.progress < 100)
    : tab === 'done'
      ? D.juz30.filter(s => s.progress === 100)
      : D.juz30;

  return (
    <div style={{ flex: 1, background: T.c.bg, overflow: 'auto' }}>
      <div style={{ background: 'linear-gradient(180deg, #FFE3B8 0%, transparent 100%)', padding: '14px 18px 8px' }}>
        <Header title="Daftar Surat" left={<IconBtn onClick={() => go('home')}>←</IconBtn>} transparent
          right={<IconBtn>🔍</IconBtn>}
        />
        <div style={{
          background: '#fff', borderRadius: 22, padding: 14, marginTop: 4,
          boxShadow: T.shadow.soft, display: 'flex', alignItems: 'center', gap: 12,
        }}>
          <div style={{
            width: 52, height: 52, borderRadius: 16,
            background: 'linear-gradient(135deg, #7B5EA7, #5A3F86)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            color: '#fff', fontFamily: T.font.arabic, fontSize: 24, flexShrink: 0,
          }}>٣٠</div>
          <div style={{ flex: 1 }}>
            <div style={{ fontFamily: T.font.display, fontWeight: 800, fontSize: 16, color: T.c.ink }}>Juz Amma</div>
            <div style={{ fontFamily: T.font.body, fontSize: 12, color: T.c.inkSoft, fontWeight: 600 }}>37 surat · 4 selesai</div>
            <div style={{ marginTop: 6 }}><ProgressBar value={20} color={T.c.purple} height={8} /></div>
          </div>
        </div>
      </div>

      {/* Tabs */}
      <div style={{ display: 'flex', gap: 8, padding: '14px 18px 8px' }}>
        {[
          { id: 'all', label: 'Semua' },
          { id: 'progress', label: 'Sedang Hafal' },
          { id: 'done', label: 'Selesai' },
        ].map(t => {
          const a = t.id === tab;
          return (
            <button key={t.id} onClick={() => setTab(t.id)} style={{
              background: a ? T.c.orange : '#fff',
              color: a ? '#fff' : T.c.ink, border: 'none',
              padding: '8px 16px', borderRadius: 999,
              fontFamily: T.font.body, fontWeight: 800, fontSize: 12,
              cursor: 'pointer', boxShadow: a ? `0 3px 0 ${T.c.orangeDeep}` : T.shadow.chip,
            }}>{t.label}</button>
          );
        })}
      </div>

      <div style={{ padding: '4px 18px 24px', display: 'flex', flexDirection: 'column', gap: 10 }}>
        {filtered.map(s => <SurahCard key={s.no} s={s} onClick={() => !s.locked && go('reader', { surahNo: s.no })} />)}
      </div>
    </div>
  );
}

function SurahCard({ s, onClick }) {
  const done = s.progress === 100;
  return (
    <button onClick={onClick} disabled={s.locked} style={{
      background: '#fff', border: 'none', borderRadius: 18, padding: 12,
      display: 'flex', alignItems: 'center', gap: 12, textAlign: 'left',
      cursor: s.locked ? 'not-allowed' : 'pointer',
      boxShadow: T.shadow.soft, opacity: s.locked ? 0.55 : 1,
      position: 'relative',
    }}>
      <div style={{
        width: 52, height: 52, borderRadius: 16, flexShrink: 0,
        background: done ? 'linear-gradient(135deg, #6BC95C, #3FA02E)'
                         : s.progress > 0 ? 'linear-gradient(135deg, #FF8B3D, #E96A12)'
                                          : 'linear-gradient(135deg, #FFE3B8, #FFC993)',
        color: done || s.progress > 0 ? '#fff' : T.c.ink,
        display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
        fontFamily: T.font.display, fontWeight: 800, fontSize: 14,
      }}>
        {s.locked ? '🔒' : <>
          <div style={{ fontSize: 10, opacity: 0.85 }}>SURAT</div>
          <div style={{ marginTop: -2 }}>{s.no}</div>
        </>}
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, justifyContent: 'space-between' }}>
          <div style={{ fontFamily: T.font.display, fontWeight: 800, fontSize: 16, color: T.c.ink }}>{s.name}</div>
          <div style={{ fontFamily: T.font.arabic, fontSize: 20, color: T.c.ink, direction: 'rtl' }}>{s.arabic}</div>
        </div>
        <div style={{ fontFamily: T.font.body, fontSize: 12, color: T.c.inkSoft, fontWeight: 600 }}>{s.meaning} · {s.ayat} ayat</div>
        {s.progress > 0 && (
          <div style={{ display: 'flex', alignItems: 'center', gap: 6, marginTop: 6 }}>
            <div style={{ flex: 1 }}><ProgressBar value={s.progress} color={done ? T.c.green : T.c.orange} height={6} /></div>
            <span style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 800, color: done ? T.c.greenDeep : T.c.orangeDeep }}>{s.progress}%</span>
          </div>
        )}
      </div>
    </button>
  );
}

// ─────────────────────────────────────────────────────────────
// READER — Al-Falaq with toggle (arab / latin / id) & audio simulate
// ─────────────────────────────────────────────────────────────
function ScreenReader({ go, surahNo, mascot }) {
  const surah = D.alFalaq; // demo only
  const [show, setShow] = React.useState({ arab: true, latin: true, id: true, tajwid: true });
  const [playing, setPlaying] = React.useState(false);
  const [activeAyat, setActiveAyat] = React.useState(null);
  const [activeWord, setActiveWord] = React.useState(0);
  const [speed, setSpeed] = React.useState(1);

  // Audio simulation: when "playing", walk through words of active ayat
  React.useEffect(() => {
    if (!playing || activeAyat == null) return;
    const ay = surah.ayat[activeAyat];
    if (!ay) return;
    const wordDur = 600 / speed;
    const id = setTimeout(() => {
      if (activeWord < ay.words.length - 1) {
        setActiveWord(activeWord + 1);
      } else {
        // next ayat
        if (activeAyat < surah.ayat.length - 1) {
          setActiveAyat(activeAyat + 1);
          setActiveWord(0);
        } else {
          setPlaying(false);
        }
      }
    }, wordDur);
    return () => clearTimeout(id);
  }, [playing, activeAyat, activeWord, speed]);

  const playAyat = (idx) => {
    setActiveAyat(idx);
    setActiveWord(0);
    setPlaying(true);
  };

  return (
    <div style={{ flex: 1, background: T.c.bg, overflow: 'auto', position: 'relative' }}>
      {/* Header */}
      <div style={{
        background: 'linear-gradient(180deg, #FF8B3D 0%, #FFB87A 100%)',
        padding: '14px 14px 28px', color: '#fff', position: 'relative', overflow: 'hidden',
      }}>
        <Header transparent
          left={<IconBtn onClick={() => go('surah')} bg="rgba(255,255,255,0.25)" color="#fff">←</IconBtn>}
          title=""
          right={<IconBtn bg="rgba(255,255,255,0.25)" color="#fff">⋯</IconBtn>}
        />
        <div style={{ textAlign: 'center', padding: '0 0 8px' }}>
          <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, opacity: 0.85, letterSpacing: 1 }}>SURAT KE-{surah.no} · MAKKIYAH</div>
          <div style={{ fontFamily: T.font.display, fontSize: 28, fontWeight: 800, marginTop: 2, textShadow: '0 2px 0 rgba(0,0,0,0.15)' }}>Al-Falaq</div>
          <div style={{ fontFamily: T.font.arabic, fontSize: 42, marginTop: -2, lineHeight: 1 }}>{surah.arabic}</div>
          <div style={{ fontFamily: T.font.body, fontSize: 13, fontWeight: 700, opacity: 0.9, marginTop: 4 }}>{surah.meaning} · {surah.ayatCount} ayat</div>
        </div>
      </div>

      {/* Floating mascot bubble */}
      <div style={{ margin: '-22px 18px 0', position: 'relative', display: 'flex', alignItems: 'flex-end', gap: 8 }}>
        <div style={{ flexShrink: 0 }}>
          <MascotAvatar kind={mascot} size={56} bg="#fff" ring={T.c.orange} />
        </div>
        <div style={{
          background: '#fff', borderRadius: 18, padding: '10px 14px',
          boxShadow: T.shadow.soft, flex: 1, position: 'relative',
        }}>
          <div style={{ fontFamily: T.font.body, fontSize: 12, fontWeight: 700, color: T.c.ink, lineHeight: 1.3 }}>
            Tekan ▶ pada ayat untuk mendengar bacaannya 🎧
          </div>
        </div>
      </div>

      {/* Toggle row */}
      <div style={{ display: 'flex', gap: 6, padding: '14px 18px 0', flexWrap: 'wrap' }}>
        <ToggleChip on={show.arab} onClick={() => setShow({...show, arab: !show.arab})} label="Arab" />
        <ToggleChip on={show.tajwid} onClick={() => setShow({...show, tajwid: !show.tajwid})} label="Tajwid" />
        <ToggleChip on={show.latin} onClick={() => setShow({...show, latin: !show.latin})} label="Latin" />
        <ToggleChip on={show.id} onClick={() => setShow({...show, id: !show.id})} label="Arti" />
        <div style={{ flex: 1 }} />
        <button onClick={() => setSpeed(speed === 1 ? 0.75 : speed === 0.75 ? 0.5 : 1)} style={{
          background: '#fff', border: 'none', padding: '7px 12px', borderRadius: 999,
          fontFamily: T.font.body, fontWeight: 800, fontSize: 12, color: T.c.purpleDeep,
          cursor: 'pointer', boxShadow: T.shadow.chip,
        }}>{speed}x</button>
      </div>

      {/* Bismillah */}
      <div style={{ textAlign: 'center', padding: '20px 18px 8px' }}>
        <div style={{ fontFamily: T.font.arabic, fontSize: 30, color: T.c.ink, lineHeight: 1.6, direction: 'rtl' }}>
          بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ
        </div>
        <div style={{ fontFamily: T.font.body, fontSize: 12, color: T.c.inkSoft, fontWeight: 700, marginTop: 4 }}>
          Dengan nama Allah Yang Maha Pengasih, Maha Penyayang
        </div>
      </div>

      {/* Ayat list */}
      <div style={{ padding: '8px 18px 12px', display: 'flex', flexDirection: 'column', gap: 14 }}>
        {surah.ayat.map((ay, idx) => (
          <AyatCard key={ay.no} ay={ay} idx={idx} show={show}
            active={activeAyat === idx && playing}
            activeWord={activeAyat === idx && playing ? activeWord : -1}
            onPlay={() => playAyat(idx)}
            onStop={() => { setPlaying(false); }}
            onHafal={() => go('hafalan', { surahNo: 113, ayatIdx: idx })}
          />
        ))}
      </div>

      {/* Bottom action */}
      <div style={{ padding: '6px 18px 18px', display: 'flex', gap: 10 }}>
        <ChunkyBtn fullWidth size="lg" color="purple" deep="#5A3F86"
          icon="🎯" onClick={() => go('hafalan', { surahNo: 113, ayatIdx: 0 })}>
          Mulai Hafalan
        </ChunkyBtn>
      </div>

      {/* Audio mini-player */}
      {playing && (
        <div style={{
          position: 'absolute', left: 12, right: 12, bottom: 12,
          background: T.c.ink, color: '#fff', borderRadius: 22,
          padding: '10px 12px', display: 'flex', alignItems: 'center', gap: 10,
          boxShadow: '0 8px 24px rgba(0,0,0,0.25)', zIndex: 20,
        }}>
          <div style={{
            width: 36, height: 36, borderRadius: '50%', background: T.c.orange,
            display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 18,
            animation: 'spinSlow 6s linear infinite',
          }}>🎧</div>
          <div style={{ flex: 1 }}>
            <div style={{ fontFamily: T.font.body, fontSize: 11, opacity: 0.7, fontWeight: 700 }}>SEDANG DIPUTAR</div>
            <div style={{ fontFamily: T.font.display, fontSize: 14, fontWeight: 800 }}>Al-Falaq · Ayat {activeAyat + 1}</div>
          </div>
          <button onClick={() => setPlaying(false)} style={{
            width: 36, height: 36, borderRadius: '50%', background: T.c.orange,
            border: 'none', color: '#fff', fontSize: 16, cursor: 'pointer',
          }}>⏸</button>
        </div>
      )}
    </div>
  );
}

function ToggleChip({ on, onClick, label }) {
  return (
    <button onClick={onClick} style={{
      background: on ? T.c.orange : '#fff',
      color: on ? '#fff' : T.c.inkSoft,
      border: 'none', padding: '7px 12px', borderRadius: 999,
      fontFamily: T.font.body, fontWeight: 800, fontSize: 12,
      cursor: 'pointer', boxShadow: on ? `0 3px 0 ${T.c.orangeDeep}` : T.shadow.chip,
      display: 'inline-flex', alignItems: 'center', gap: 4,
    }}>
      <span style={{
        width: 14, height: 14, borderRadius: '50%',
        background: on ? '#fff' : T.c.line,
        display: 'inline-flex', alignItems: 'center', justifyContent: 'center',
        color: T.c.orange, fontSize: 11, fontWeight: 800,
      }}>{on ? '✓' : ''}</span>
      {label}
    </button>
  );
}

function AyatCard({ ay, idx, show, active, activeWord, onPlay, onStop, onHafal }) {
  return (
    <div style={{
      background: '#fff', borderRadius: 22, padding: 14,
      boxShadow: active ? `0 0 0 3px ${T.c.orange}, ${T.shadow.softLg}` : T.shadow.soft,
      position: 'relative', overflow: 'hidden',
      transition: 'box-shadow 220ms',
    }}>
      {/* Number badge */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 10 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
          <div style={{
            width: 32, height: 32, borderRadius: '50%',
            background: 'radial-gradient(circle, #FFC93C, #E8A916)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            color: '#fff', fontFamily: T.font.display, fontWeight: 800, fontSize: 13,
            boxShadow: 'inset 0 2px 0 rgba(255,255,255,0.5), 0 2px 0 #B07B00',
          }}>{ay.no}</div>
          <span style={{ fontFamily: T.font.body, fontSize: 12, color: T.c.inkSoft, fontWeight: 700 }}>Ayat {ay.no}</span>
        </div>
        <div style={{ display: 'flex', gap: 6 }}>
          <button onClick={active ? onStop : onPlay} style={{
            width: 36, height: 36, borderRadius: '50%',
            background: active ? T.c.coral : T.c.orange,
            border: 'none', color: '#fff', fontSize: 14, cursor: 'pointer',
            boxShadow: `0 3px 0 ${active ? '#C8456A' : T.c.orangeDeep}`,
          }}>{active ? '⏸' : '▶'}</button>
          <button onClick={onHafal} title="Mode Hafalan" style={{
            width: 36, height: 36, borderRadius: '50%',
            background: '#fff', border: `2px solid ${T.c.purple}`, color: T.c.purple, fontSize: 14, cursor: 'pointer',
          }}>🎯</button>
        </div>
      </div>

      {/* Arabic */}
      {show.arab && (
        <div style={{
          fontFamily: T.font.arabic, fontSize: 30, color: T.c.ink, lineHeight: 2,
          direction: 'rtl', textAlign: 'right', marginBottom: 8,
        }}>
          {ay.words.map((w, i) => {
            const isAct = i === activeWord;
            const tc = show.tajwid ? tajColor(w.t) : null;
            return (
              <span key={i} style={{
                color: isAct ? T.c.orangeDeep : (tc || 'inherit'),
                background: isAct ? '#FFE3CC' : 'transparent',
                padding: '0 4px', borderRadius: 8,
                transition: 'all 180ms',
                display: 'inline-block', margin: '0 2px',
              }}>{w.ar}</span>
            );
          })}
        </div>
      )}

      {/* Latin */}
      {show.latin && (
        <div style={{
          fontFamily: T.font.body, fontStyle: 'italic', fontSize: 13.5, lineHeight: 1.5,
          color: T.c.purpleDeep, fontWeight: 700, marginBottom: 6,
        }}>{ay.latin}</div>
      )}

      {/* Indonesian */}
      {show.id && (
        <div style={{ fontFamily: T.font.body, fontSize: 13, lineHeight: 1.5, color: T.c.inkSoft, fontWeight: 600 }}>
          {ay.id}
        </div>
      )}

      {/* Tajwid legend on first ayat */}
      {idx === 0 && show.tajwid && show.arab && (
        <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap', marginTop: 10, paddingTop: 10, borderTop: '1px dashed #F2DBB6' }}>
          <TajwidChip color={T.c.tajGhunnah} label="Ghunnah" />
          <TajwidChip color={T.c.tajMadd} label="Madd" />
          <TajwidChip color={T.c.tajQalqalah} label="Qalqalah" />
          <TajwidChip color={T.c.tajIdgham} label="Idgham" />
          <TajwidChip color={T.c.tajIkhfa} label="Ikhfa" />
        </div>
      )}
    </div>
  );
}

function TajwidChip({ color, label }) {
  return (
    <span style={{
      display: 'inline-flex', alignItems: 'center', gap: 5,
      padding: '4px 8px', borderRadius: 999,
      background: color + '18', fontFamily: T.font.body, fontSize: 10, fontWeight: 800, color,
    }}>
      <span style={{ width: 8, height: 8, borderRadius: '50%', background: color }} />
      {label}
    </span>
  );
}

// ─────────────────────────────────────────────────────────────
// HAFALAN MODE — focus 1 ayat, big, with loop and tap-to-hide
// ─────────────────────────────────────────────────────────────
function ScreenHafalan({ go, surahNo, ayatIdx = 0, mascot }) {
  const surah = D.alFalaq;
  const [idx, setIdx] = React.useState(ayatIdx);
  const ay = surah.ayat[idx];
  const [hide, setHide] = React.useState(false);
  const [loops, setLoops] = React.useState(0);
  const [playing, setPlaying] = React.useState(true);
  const [w, setW] = React.useState(0);

  React.useEffect(() => {
    setW(0);
    setLoops(0);
  }, [idx]);

  React.useEffect(() => {
    if (!playing) return;
    const t = setTimeout(() => {
      if (w < ay.words.length - 1) setW(w + 1);
      else { setLoops(l => l + 1); setW(0); }
    }, 700);
    return () => clearTimeout(t);
  }, [playing, w, ay.words.length]);

  const next = () => {
    if (idx < surah.ayat.length - 1) setIdx(idx + 1);
    else go('reward', { surahNo: 113 });
  };

  return (
    <div style={{
      flex: 1, position: 'relative', overflow: 'hidden',
      background: 'linear-gradient(180deg, #1B1840 0%, #2A2560 60%, #5A3F86 100%)',
    }}>
      {/* Stars */}
      <div style={{ position: 'absolute', inset: 0, overflow: 'hidden' }}>
        {Array.from({length: 40}).map((_,i) => (
          <div key={i} style={{
            position: 'absolute',
            left: `${(i*37)%100}%`, top: `${(i*53)%70}%`,
            width: 2 + (i%4), height: 2 + (i%4),
            background: '#fff', borderRadius: '50%',
            opacity: 0.4 + (i%5)*0.1,
            animation: `sparkleTwinkle ${2 + (i%3)}s ${(i%5)*0.3}s ease-in-out infinite`,
          }} />
        ))}
        {/* moon */}
        <svg style={{ position: 'absolute', top: 70, right: 24, opacity: 0.9 }} width="60" height="60" viewBox="0 0 60 60">
          <circle cx="30" cy="30" r="22" fill="#FFE9A8" />
          <circle cx="38" cy="22" r="20" fill="#2A2560" />
        </svg>
      </div>

      {/* Top */}
      <div style={{ position: 'relative', padding: '14px 16px', display: 'flex', alignItems: 'center', gap: 8, color: '#fff' }}>
        <IconBtn onClick={() => go('reader', { surahNo: 113 })} bg="rgba(255,255,255,0.15)" color="#fff">←</IconBtn>
        <div style={{ flex: 1, textAlign: 'center' }}>
          <div style={{ fontFamily: T.font.body, fontSize: 11, fontWeight: 700, opacity: 0.7, letterSpacing: 1 }}>MODE HAFALAN</div>
          <div style={{ fontFamily: T.font.display, fontSize: 16, fontWeight: 800 }}>Al-Falaq · Ayat {ay.no}</div>
        </div>
        <IconBtn bg="rgba(255,255,255,0.15)" color="#fff">⋯</IconBtn>
      </div>

      {/* Progress dots */}
      <div style={{ position: 'relative', display: 'flex', justifyContent: 'center', gap: 6, padding: '0 0 10px' }}>
        {surah.ayat.map((_, i) => (
          <div key={i} style={{
            width: i === idx ? 24 : 8, height: 8, borderRadius: 999,
            background: i <= idx ? '#FFC93C' : 'rgba(255,255,255,0.25)',
            transition: 'all 200ms',
          }} />
        ))}
      </div>

      {/* Ayat card */}
      <div style={{ position: 'relative', padding: '8px 18px', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <button onClick={() => setHide(!hide)} style={{
          background: 'rgba(255,255,255,0.95)', border: 'none', borderRadius: 28,
          padding: '32px 22px', cursor: 'pointer', width: '100%',
          boxShadow: '0 14px 30px rgba(0,0,0,0.3), inset 0 -8px 0 rgba(0,0,0,0.05)',
          position: 'relative', minHeight: 220,
        }}>
          {hide ? (
            <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
              <div style={{ fontSize: 48 }}>👁️</div>
              <div style={{ fontFamily: T.font.display, fontSize: 16, fontWeight: 800, color: T.c.purple }}>Coba ucapkan dari ingatanmu</div>
              <div style={{ fontFamily: T.font.body, fontSize: 12, color: T.c.inkSoft, fontWeight: 700 }}>tap untuk melihat lagi</div>
            </div>
          ) : (
            <>
              <div style={{
                fontFamily: T.font.arabic, fontSize: 42, color: T.c.ink, lineHeight: 1.9,
                direction: 'rtl', textAlign: 'center',
              }}>
                {ay.words.map((wd, i) => {
                  const isAct = i === w && playing;
                  return (
                    <span key={i} style={{
                      color: isAct ? T.c.orangeDeep : T.c.ink,
                      background: isAct ? '#FFE3CC' : 'transparent',
                      padding: '0 6px', borderRadius: 10,
                      display: 'inline-block', margin: '0 4px',
                      transform: isAct ? 'scale(1.08)' : 'scale(1)',
                      transition: 'all 200ms',
                    }}>{wd.ar}</span>
                  );
                })}
              </div>
              <div style={{ fontFamily: T.font.body, fontSize: 13, color: T.c.purpleDeep, fontStyle: 'italic', fontWeight: 700, textAlign: 'center', marginTop: 8 }}>
                {ay.latin}
              </div>
              <div style={{ fontFamily: T.font.body, fontSize: 12, color: T.c.inkSoft, fontWeight: 600, textAlign: 'center', marginTop: 6, lineHeight: 1.4 }}>
                {ay.id}
              </div>
            </>
          )}
        </button>

        {/* Loop counter */}
        <div style={{ marginTop: 14, display: 'flex', gap: 8, color: '#fff', alignItems: 'center', fontFamily: T.font.body, fontSize: 13, fontWeight: 700 }}>
          <span style={{ opacity: 0.75 }}>Pengulangan:</span>
          <span style={{
            background: '#FFC93C', color: T.c.orangeDeep, padding: '4px 10px', borderRadius: 999,
            fontWeight: 800, boxShadow: '0 2px 0 #B07B00',
          }}>{loops} / 5</span>
        </div>
      </div>

      {/* Mascot encouragement */}
      <div style={{ position: 'absolute', left: 18, bottom: 110, display: 'flex', alignItems: 'flex-end', gap: 8 }}>
        <Mascot kind={mascot} size={80} />
        <div style={{
          background: '#FFC93C', color: T.c.ink, padding: '8px 12px', borderRadius: 16,
          fontFamily: T.font.display, fontWeight: 800, fontSize: 13,
          boxShadow: '0 3px 0 #B07B00', marginBottom: 16,
        }}>
          {loops >= 3 ? 'Hebat! 🌟' : 'Ayo coba lagi 💪'}
        </div>
      </div>

      {/* Controls */}
      <div style={{
        position: 'absolute', left: 0, right: 0, bottom: 0,
        background: 'rgba(255,255,255,0.08)', backdropFilter: 'blur(10px)',
        padding: '14px 18px', display: 'flex', gap: 10, alignItems: 'center',
      }}>
        <button onClick={() => setPlaying(!playing)} style={{
          width: 54, height: 54, borderRadius: '50%',
          background: '#FFC93C', border: 'none', color: T.c.orangeDeep, fontSize: 22, cursor: 'pointer',
          boxShadow: '0 4px 0 #B07B00', flexShrink: 0,
        }}>{playing ? '⏸' : '▶'}</button>
        <button onClick={() => { setW(0); setLoops(0); }} style={{
          background: 'rgba(255,255,255,0.18)', border: 'none', color: '#fff',
          padding: '12px 14px', borderRadius: 18, fontFamily: T.font.body, fontWeight: 800, fontSize: 13, cursor: 'pointer',
        }}>🔁 Ulang</button>
        <button onClick={() => setHide(!hide)} style={{
          background: 'rgba(255,255,255,0.18)', border: 'none', color: '#fff',
          padding: '12px 14px', borderRadius: 18, fontFamily: T.font.body, fontWeight: 800, fontSize: 13, cursor: 'pointer',
        }}>{hide ? '👁️ Buka' : '🙈 Tutup'}</button>
        <ChunkyBtn color="green" deep={T.c.greenDeep} onClick={next} icon="✓">{idx === surah.ayat.length - 1 ? 'Selesai' : 'Lanjut'}</ChunkyBtn>
      </div>
    </div>
  );
}

// ─────────────────────────────────────────────────────────────
// REWARD — confetti, mascot cheer, stars
// ─────────────────────────────────────────────────────────────
function ScreenReward({ go, mascot }) {
  const [show, setShow] = React.useState(false);
  React.useEffect(() => { const t = setTimeout(() => setShow(true), 60); return () => clearTimeout(t); }, []);
  return (
    <div style={{
      flex: 1, position: 'relative', overflow: 'hidden',
      background: 'linear-gradient(180deg, #FFD89A 0%, #FF8B3D 60%, #FF6F91 100%)',
      display: 'flex', flexDirection: 'column', alignItems: 'center',
    }}>
      <Confetti active={show} pieces={90} />
      <FloatBg palette={['#FFE099', '#FFFFFF', '#FFC93C', '#FF6F91']} />

      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '20px 24px', textAlign: 'center', position: 'relative' }}>
        {/* Mascot with starburst */}
        <div style={{ position: 'relative', marginBottom: 16 }}>
          <svg style={{ position: 'absolute', inset: -30, animation: 'spinSlow 18s linear infinite' }} width="220" height="220" viewBox="0 0 200 200">
            <g fill="#FFE099" opacity="0.8">
              {Array.from({length: 16}).map((_,i)=>{
                const a = (i*22.5)*Math.PI/180;
                return <ellipse key={i} cx={100+76*Math.cos(a)} cy={100+76*Math.sin(a)} rx="6" ry="14" transform={`rotate(${i*22.5} ${100+76*Math.cos(a)} ${100+76*Math.sin(a)})`} />
              })}
            </g>
          </svg>
          <div style={{
            background: '#fff', borderRadius: '50%', padding: 14,
            boxShadow: '0 12px 0 rgba(200,71,11,0.4), 0 0 60px rgba(255,201,60,0.6)',
            animation: 'mascotBounce 1s ease-in-out infinite',
          }}>
            <Mascot kind={mascot} size={130} mood="cheer" float={false} />
          </div>
        </div>

        <div style={{
          fontFamily: T.font.display, fontSize: 36, fontWeight: 800, color: '#fff',
          textShadow: '0 4px 0 #C8470B', marginBottom: 4,
        }}>MasyaAllah!</div>
        <div style={{ fontFamily: T.font.display, fontSize: 18, fontWeight: 800, color: '#fff', opacity: 0.95 }}>
          Ayat berhasil dihafal 🌟
        </div>

        {/* Stars */}
        <div style={{ marginTop: 18 }}><Stars count={3} filled={3} size={42} gap={8} /></div>

        {/* Rewards row */}
        <div style={{
          marginTop: 22, background: '#fff', borderRadius: 24, padding: '14px 18px',
          display: 'flex', gap: 18, boxShadow: '0 8px 0 rgba(200,71,11,0.25)',
        }}>
          <RewardItem icon="⭐" value="+20" label="XP" color={T.c.yellow} />
          <RewardItem icon="🪙" value="+5" label="Koin" color={T.c.orange} />
          <RewardItem icon="🔥" value="+1" label="Streak" color={T.c.coral} />
        </div>
      </div>

      <div style={{ padding: '0 24px 28px', width: '100%', display: 'flex', flexDirection: 'column', gap: 10 }}>
        <ChunkyBtn fullWidth size="lg" color="yellow" deep="#B07B00" onClick={() => go('hafalan', { surahNo: 113, ayatIdx: 0 })}>
          Lanjut Ayat Berikutnya
        </ChunkyBtn>
        <button onClick={() => go('home')} style={{
          background: 'rgba(255,255,255,0.25)', border: '2px solid rgba(255,255,255,0.5)',
          color: '#fff', padding: '12px 16px', borderRadius: 999,
          fontFamily: T.font.body, fontWeight: 800, fontSize: 14, cursor: 'pointer',
          backdropFilter: 'blur(4px)',
        }}>Kembali ke Beranda</button>
      </div>
    </div>
  );
}

function RewardItem({ icon, value, label, color }) {
  return (
    <div style={{ textAlign: 'center' }}>
      <div style={{
        width: 50, height: 50, borderRadius: 16, margin: '0 auto',
        background: color + '25', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 26,
      }}>{icon}</div>
      <div style={{ fontFamily: T.font.display, fontWeight: 800, fontSize: 18, color: T.c.ink, marginTop: 4 }}>{value}</div>
      <div style={{ fontFamily: T.font.body, fontSize: 10, fontWeight: 700, color: T.c.inkSoft }}>{label}</div>
    </div>
  );
}

Object.assign(window, { ScreenSurahList, ScreenReader, ScreenHafalan, ScreenReward });
