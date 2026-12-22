#!/usr/bin/env python3
"""Typpruefung ohne Xcode - auf jedem Mac mit den Command Line Tools.

    python3 werkzeuge/typpruefung.py /pfad/zu/einer/KOPIE/des/Projekts

Prueft App-Code fuer Mac und (ueber Mac Catalyst) iPhone/iPad, je Debug und
Release. Die Makros von SwiftData fehlen in den Command Line Tools und
werden in Kopien (Ordner "stub" neben dem Projekt) durch Platzhalter ersetzt.
Nicht geprueft: Uhr, Tests, Makro-Inhalte (#Predicate), Laufzeit.
Ersetzt keinen Xcode-Build.
"""
import re,subprocess,pathlib,sys
R=pathlib.Path(sys.argv[1]);O=R.parent/'stub';O.mkdir(exist_ok=True)
def block(s,i):
    d=0
    while True:
        if s[i]=='{':d+=1
        elif s[i]=='}':
            d-=1
            if d==0:return i+1
        i+=1
fs=[]
for p in sorted(R.rglob('*.swift')):
    q=str(p.relative_to(R))
    if q.startswith(('WatchApp','werkzeuge','HippominderLilly2Tests','HippominderLilly2UITests')) or 'Widget/' in q:continue
    s=p.read_text()
    while (m:=re.search(r'^#Preview[^{]*\{',s,re.M)):
        e=block(s,m.end()-1);s=s[:m.start()]+'\n'*s[m.start():e].count('\n')+s[e:]
    while (m:=re.search(r'#Predicate(<\w+>)?\s*\{',s)):
        e=block(s,m.end()-1);s=s[:m.start()]+'stubPredicate()'+'\n'*s[m.start():e].count('\n')+s[e:]
    s=re.sub(r'@Model\s*\n(?:final )?class (\w+) \{',r'\nfinal class \1: PersistentModel, Observable { required init(backingData: any BackingData<\1>) { fatalError() }; var persistentBackingData: any BackingData<\1> { get { fatalError() } set {} }; static var schemaMetadata: [Schema.PropertyMetadata] { [] }',s)
    s=re.sub(r'@Attribute\([^)]*\) ','',s)
    s=re.sub(r'@Query(\([^\n]*\))? private var (\w+): \[(\w+)\]',lambda m:f'private var _{m[2]}: Query<{m[3]}, [{m[3]}]> = Query{m[1] or "()"}; private var {m[2]}: [{m[3]}] {{ _{m[2]}.wrappedValue }}',s)
    t=O/q.replace('/','__');t.write_text(f'#sourceLocation(file: "{q}", line: 1)\n'+s);fs.append(str(t))
z=O/'zz.swift';z.write_text('import Foundation\nfunc stubPredicate<T>() -> Predicate<T> { Predicate<T>({ _ in PredicateExpressions.build_Arg(true) }) }\n');fs.append(str(z))
sdk=subprocess.check_output(['xcrun','--show-sdk-path'],text=True).strip()
for n,t,x in [('MAC','arm64-apple-macosx15.0',[]),('IOS','arm64-apple-ios18.2-macabi',['-Fsystem',sdk+'/System/iOSSupport/System/Library/Frameworks','-I',sdk+'/System/iOSSupport/usr/lib/swift'])]:
  for d in [['-D','DEBUG'],[]]:
    r=subprocess.run(['swiftc','-typecheck','-swift-version','5','-module-name','Hippominder','-sdk',sdk,'-target',t]+x+d+fs,capture_output=True,text=True)
    e=sorted(set(l for l in r.stderr.splitlines() if ' error: ' in l or l.startswith('error:')))
    print('==',n,'DEBUG' if d else 'RELEASE','rc',r.returncode,'Fehler',len(e),flush=True);print('\n'.join(e[:25]),flush=True)
print('ENDE')
