"""Summarize identically configured guest boots, including firmware and menu."""
import sys
import statistics
from pathlib import Path

rows = [line.split() for line in Path(sys.argv[1]).read_text().splitlines()]
print("### QEMU UEFI · 2 vCPU · 8192 MiB · Live desktop")
print("\n| Build | ISO bytes | Boots (s) | Median (s) |")
print("| --- | ---: | --- | ---: |")
for label in ('previous', 'current'):
    times = [int(t)/1000 for name,t,_ in rows if name == label]
    sizes = {size for name,_,size in rows if name == label}
    if len(times) != 3 or len(sizes) != 1:
        sys.exit('Incomplete boot sample')
    print(f"| {label} | {sizes.pop()} | {', '.join(map(str,times))} | {statistics.median(times)} |")
print("\nIncludes firmware and menu time. Guest polls every five seconds.")
