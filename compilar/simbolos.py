# O que o kernel do console exporta de verdade: le __ksymtab do Image oficial
# (entradas PREL32 de 12 bytes: valor, nome, namespace) e os .ko oficiais.
import sys, os, subprocess, re, array
img, mods, out = sys.argv[1:4]
rows = {}; undef = set()
for d, _, fs in os.walk(mods):
    for f in fs:
        if not f.endswith(".ko"): continue
        p = os.path.join(d, f)
        for l in subprocess.run(["aarch64-linux-gnu-nm", p], capture_output=True, text=True).stdout.splitlines():
            c = l.split()
            if c[-1].startswith("__ksymtab_"): rows[c[-1][10:]] = "kernel/" + p.split("kernel/")[-1][:-3]
            elif c[-2] == "U": undef.add(c[-1])
b = open(img, "rb").read(); n = len(b) // 4 * 4
a = array.array("i", b[:n])
ident = re.compile(rb"[A-Za-z_]\w*\0")
def nome(e):          # nome da entrada que comeca no offset e
    if e < 0 or e + 12 > n: return None
    t = e + 4 + a[(e + 4) // 4]
    if not 0 < t < n: return None
    m = ident.match(b, t)
    v = e + a[e // 4]
    return m.group(0)[:-1].decode() if m and len(m.group(0)) > 2 and 0 <= v < n + (64 << 20) else None
alvo = b.find(b"\0usb_submit_urb\0", 0x960000) + 1
alvos = {m.start() + 1 for m in re.finditer(rb"\0(usb_submit_urb|filp_open|kthread_stop)\0", b)}
vm = set()
for i in range(len(a)):
    if (i * 4 + a[i]) in alvos:
        e = i * 4 - 4; ini = e; fim = e
        while nome(ini - 12): ini -= 12
        while nome(fim + 12): fim += 12
        q = (fim - ini) // 12 + 1
        print("tabela em", hex(ini), "entradas", q)
        if q > 100: vm |= {nome(x) for x in range(ini, fim + 1, 12)}
for s in vm: rows.setdefault(s, "vmlinux")
with open(out, "w") as f:
    for s in sorted(rows): f.write(f"0x00000000\t{s}\t{rows[s]}\tEXPORT_SYMBOL\t\n")
print("exportados:", len(rows), "| do kernel:", len(vm))
print("prova: usados pelos modulos oficiais e nao achados:", sorted(undef - set(rows))[:20])
