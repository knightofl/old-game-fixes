# analysis/evidence/sound/commands.md from the request logs (sumreq.out), the static sites and the texts below
import re,ast,collections
W='analysis/evidence/sound/'
seen=collections.defaultdict(collections.Counter); obs=collections.defaultdict(set)
for l in open(W+'sumreq.out'):
    m=re.match(r'(\w\w) (\S+) (\{.*\})$',l)
    if m: seen[m[1]].update(ast.literal_eval(m[3])); obs[m[1]].add(m[2])
st=collections.defaultdict(list)
for l in open(W+'static_sites.txt'):
    a,b,n=l.split('|')[0].split()
    if a=='8529': continue
    st[b].append((a,n))
for c in ('40','42','43','44','46','47','48'): st[c].append(('8529','stage_music'))
T={'00':'silence: title, continue screen, back to the attract mode','03':'extra life','04':'shot hits armour (enemy that takes no damage there, last boss)','05':'player lands after a jump','06':'enemy of stage type 3 comes in / opens (foe types 4, 7)','07':'foe type C, weak point hit test (right side version of $09)',
'09':'enemy shot, kind 1','0C':'enemy shot, kinds 2 and 3; foe type C','0D':'emitters 30-33','0E':'player rifle, base stages','0F':'player rifle','10':'laser; electric shock of the closed base wall','11':'machine gun; foe type 7 fires','12':'fire gun','13':'spread gun','14':'player shot ends at the back wall of a base','15':'hit on an enemy that survives',
'17':'foe type 8 launches','19':'steps of the walker (type 20)','1A':'boss 34','1B':'hit on the last boss (3A)','1E':'explosion, shots against the enemies of the bases (stage type 5)','1F':'explosion (death sound)','21':'object of the finale explodes (object_explode)','22':'explosion of boss parts, right','23':'explosion of boss parts, left','24':'end of the running deaths 10/11, everything dies',
'27':'soldier dies','28':'enemy dies, right half of the picture','29':'enemy dies, left half','2D':'large explosion (enemy shot type 3, death sound)','2E':'very large explosion: cores and bosses','2F':'weapon box opens','30':'hit on a core with more than 8 hit points','31':'hit on a core, last 8 hit points','32':'target 10 of the bases, every 64 frames','33':'hum of target 11, every 64 frames',
'35':'weapon item picked up','36':'dead player falls on the floor','37':'water: enter, leave, dive, die','39':'player dies','3A':'name entry, button','3B':'coin','40':'music: stage index 0 (type 3)','42':'music: stage 3','43':'music: stage 6, from the event at CAC4','44':'music: bases, stages 1 and 4','45':'music: name entry','46':'music: stage 6, start','47':'music: stages 2, 5 (7 while it exists as a stage)','48':'music: stage 6, last part (CB1D)',
'49':'music: ending','4A':'music: continue screen','4B':'jingle: stage 2 boss beaten, lift arrives','4C':'jingle: last boss beaten','4D':'music: full screen picture of the attract mode','70':'stereo, after power on','71':'mono, after power on (DIP switch)','80':'fade the music out: core or boss beaten, name entry finished'}
o='''# Which command is which sound in the game
Seen: requests counted in the logs req_*.txt (attract mode, all stages, all weapons, deaths, continue, ending, service). `demo` = not in a game, `sN` = stage index. Sites = address of the call of sound_request in the main CPU; `(code)` = in the listing, never run in these logs.
Sent %s, run by the sound CPU %s, lost %s (see 805D in analysis/bugs/sound.md); no tune was lost.
Meaning: INFERRED from the name of the routine that makes the request; nobody listened to the sounds.
The sound test (b2:68E0, list b2:6901; not run in these logs) can send every number except $01-$04, $4B-$4D, $70 and $71.

| command | meaning | sites | seen |
|---|---|---|---|
'''%re.search(r'sent (\d+) dispatched (\d+) lost (\d+)',open(W+'sumreq.out').read()).groups()
for c in ['%02X'%i for i in [*range(0,0x3c),*range(0x40,0x4e),0x70,0x71,0x80]]:
    if not st[c] and c not in seen:
        if c=='71': st[c]=[('80F6','main_start')]
        else:
            o+=f'| ${c} | '+('**never requested** anywhere' if c in ('01','02') else '**not used in the game**, only in the sound test of the service mode')+f' | {"" if c in ("01","02") else "b2:68E0 svc_send_sound (code)"} | - |\n'; continue
    s=', '.join(a+' '+n+('' if a in obs[c] else ' (code)') for a,n in st[c]); 
    miss=[a for a in obs[c] if a not in [x for x,_ in st[c]]]
    if miss: s+=' '+' '.join(miss)
    o+=f"| ${c} | {T.get(c,'?')} | {s} | {' '.join(f'{k}:{v}' for k,v in sorted(seen[c].items())) or 'not seen'} |\n"
open(W+'commands.md','w').write(o)
