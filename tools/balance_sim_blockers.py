#!/usr/bin/env python3
"""Balance sim from live state_data.gd tables (P3-5 split) (local only).
Player model matches balance_sim_premium.py: hit=(wpn+(9+lv)*0.6)*50/(50+def),
effDPS=hit/0.6s swing *0.92 acc *0.30 uptime *1.30 weakness (bosses).
Mobs: no weakness/uptime 0.55 (trash), TTK target 2-20s at region weapon.
Incoming: mob dmg per hit vs player HP pool (base 100 + lv*6 assumed), hits-to-die.
Flags outliers only; tuning decisions stay with Hamza/Hajar gate."""
import re

src = open('/home/hatch/workspace/graphic-design-office/game/scripts/systems/state_data.gd').read()

def table(name):
    m = re.search(r'const %s := \{(.*?)\n\}' % name, src, re.S)
    rows = {}
    for line in m.group(1).splitlines():
        km = re.match(r'\s*"(\w+)": \{(.*)\},?\s*$', line)
        if km:
            rows[km.group(1)] = {k: float(v) for k, v in
                                 re.findall(r'"(\w+)": (-?[\d.]+)', km.group(2))}
    return rows

weapons, mobs = table('WEAPONS'), table('MONSTER_TYPES')
print(f'parsed weapons={len(weapons)} monster_types={len(mobs)}')

def dps(wpn_dmg, lv, df, uptime, weak=1.0):
    return (wpn_dmg + (9 + lv) * 0.6) * 50 / (50 + df) / 0.6 * 0.92 * uptime * weak

# mob TTK at three progression points
for label, wid, lv in [('early', 'wpn_cold_hammer', 1), ('mid', 'wpn_frost_hammer', 30),
                       ('late', 'wpn_void_blade', 55)]:
    w = weapons[wid]['dmg']
    ttks = sorted((m['hp'] / dps(w, lv, m.get('def', 0), 0.55), k) for k, m in mobs.items())
    print(f'\nMOB TTK {label} ({wid} dmg={w:.0f} lv={lv}): min={ttks[0][0]:.1f}s {ttks[0][1]} '
          f'median={ttks[len(ttks)//2][0]:.1f}s max={ttks[-1][0]:.1f}s {ttks[-1][1]}')
    slow = [(k, round(t, 1)) for t, k in ttks if t > 25]
    if slow: print('  FLAG >25s (sponge at this tier):', slow)

# incoming damage: hits to kill player
for label, lv in [('early', 1), ('mid', 30), ('late', 55)]:
    pool = 100 + lv * 6
    hits = sorted((pool / max(1.0, m['dmg']), k) for k, m in mobs.items())
    print(f'INCOMING {label} pool={pool}: deadliest={hits[0][1]} {hits[0][0]:.1f} hits, '
          f'median={hits[len(hits)//2][0]:.1f} hits')

# kings/wardens from def tables (hp/shield/def inline)
for name, pat in [('KINGS', r'"(?:nassaj|ghawwas|marid|banna|katib|seventh|rootheart)": \{[^}]*"hp": (\d+), "echo_hp": \d+, "shield": (\d+), "dmg": (\d+), "acc": \d+, "def": (\d+)'),
                  ('WARDENS', r'"(?:nebula|salt|reed|anvil|canyon|balcony|drowned|waste_deep)": \{[^}]*"hp": (\d+), "shield": (\d+), "dmg": (\d+), "acc": \d+, "def": (\d+)')]:
    rows = re.findall(pat, src)
    print(f'\n{name} n={len(rows)}')
    for hp, sh, dmg, df in rows:
        hp, sh, dmg, df = map(float, (hp, sh, dmg, df))
        # assume region-appropriate weapon dmg ~ hp/120, lv ~ def
        t = (hp + sh) / dps(max(11.0, hp / 120), df, df, 0.30, 1.30) / 60
        print(f'  hp={hp:.0f}+sh{sh:.0f} def={df:.0f} dmg={dmg:.0f} TTKweak~{t:.2f}m')
print('\nNOTE simulation only; boss fun/TTK unplaytested on device (Hajar blocker stands).')
