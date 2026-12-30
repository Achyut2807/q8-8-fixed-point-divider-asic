"""Render the short Icarus trace produced by scripts/test.sh +TRACE to stdout."""
import sys
from pathlib import Path

names = {}
changes = {s: [] for s in ("Clock", "X", "Z", "Y")}
data = Path(sys.argv[1]).read_text()
assert "1ps" in data, "Expected a 1 ps trace"
for line in data.splitlines():
    if line.startswith("$var "):
        names[line.split()[3]] = line.split()[4]
    elif line.startswith("#"):
        t = int(line[1:]) // 1000
    elif line == "$dumpoff":
        break
    elif line.startswith(("b", "0", "1")):
        value, key = line[1:].split() if line.startswith("b") else (line[0], line[1:])
        changes[names[key]].append((t, value))
edges = [t for t, bit in changes["Clock"] if bit == "1"]
assert edges == [5, 15, 25, 35, 45, 55] and t == 59

def pos(ns):
    return 120 + ns * 16

def text(x, y, value, size=16, color="#17324b", anchor="start"):
    print(f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}" text-anchor="{anchor}">{value}</text>')

print('<svg xmlns="http://www.w3.org/2000/svg" width="1110" height="428" viewBox="0 0 1110 428"><title>Divider startup and first five results from Icarus VCD</title><rect width="1110" height="428" rx="16" fill="#f3f7fb"/><g font-family="DejaVu Sans, sans-serif">')
text(28,39,"Captured inputs and registered quotient",24)
text(28,66,"Icarus Verilog   /   10 ns clock   /   X and Y in hexadecimal   /   Z in decimal",15)
for i, ns in enumerate(edges):
    x = pos(ns)
    text(x,105,f"E{i} · {ns} ns",15,"#355382","middle")
    print(f'<path d="M{x} 114V338" stroke="#91a7bc" stroke-dasharray="4 4"/>')
for j, name in enumerate(("Clock","X","Z","Y")):
    y = 144 + j * 55
    text(28,y+6,name,18)
    row = changes[name]
    for i, (ns, value) in enumerate(row):
        start = pos(ns)
        stop = pos(row[i+1][0] if i+1 < len(row) else t)
        if name == "Clock":
            v = y + (13 if value == "0" else -13)
            print(f'<path d="M{start} {2*y-v if i else v}V{v}H{stop}" fill="none" stroke="#17324b" stroke-width="2"/>')
        else:
            label = "XXXX" if "x" in value else format(int(value,2),"d" if name=="Z" else "04X")
            color = "#607183" if "x" in value else "#007369" if name == "Y" else "#33568f"
            print(f'<path d="M{start} {y}l6 -18H{stop-6}l6 18 -6 18H{start+6}Z" fill="{color}"/>')
            text((start+stop)//2,y+6,label,17,"white","middle")
text(28,371,"E1 → E2     0181 ÷ 2 = 00C0. The discarded low bit truncates half a Q8.8 step.",17)
text(28,401,"E3 → E4     0007 ÷ 8 = 0000. The next result is also zero, so Y stays low at E5.",17)
print("</g></svg>")
