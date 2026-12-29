import tarfile,io,gzip,os,sys,hashlib
src,out=sys.argv[1:3]
files=['app.json','icon.svg','bin/charon','bin/ipsec-dial','bin/swanctl']+[f'share/doc/{x}' for x in sorted(os.listdir(src+'/share/doc'))] 
b=io.BytesIO()
with tarfile.open(fileobj=b,mode='w',format=tarfile.GNU_FORMAT) as t:
    def add(n,d,m,k=tarfile.REGTYPE):
        i=tarfile.TarInfo(n);i.size=len(d);i.mode=m;i.type=k;i.uname=i.gname='root';t.addfile(i,io.BytesIO(d))
    seen=set()
    for n in files:
        p=''
        for part in n.split('/')[:-1]:
            p=(p+'/'+part).strip('/')
            if p not in seen: seen.add(p);add(p,b'',0o755,tarfile.DIRTYPE)
        add(n,open(src+'/'+n,'rb').read(),0o755 if n.startswith('bin/') else 0o644)
d=gzip.compress(b.getvalue(),9,mtime=0);open(out,'wb').write(d);print(len(d),hashlib.sha256(d).hexdigest())
