# generates a sequence similar to "f00(x)=f01(x); f01(x)=f02(x); ..."

def gen_fnn_sequence(start: int, stop: int):
  parts = []
  width = len(str(stop))
  for i in range(start, stop):
    k = i + 1
    prefix = "" if i == start else "\n" if (i - start) % 5 == 0 else " "
    part = f"{prefix}f{i:0{width}d}(x)=f{k:0{width}d}(x)"
    parts.append(part)
  return ";".join(parts)

print(gen_fnn_sequence(0,130))
