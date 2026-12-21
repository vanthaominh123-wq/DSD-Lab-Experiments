# edit.py IN OUT OLD NEW - copy IN to OUT replacing the text OLD (must occur exactly once) by NEW
import sys
src, dst, old, new = sys.argv[1:5]
old = old.encode().decode('unicode_escape'); new = new.encode().decode('unicode_escape')
s = open(src).read()
n = s.count(old)
if n != 1: sys.exit(f"edit.py: '{old}' occurs {n} times in {src}")
open(dst, 'w').write(s.replace(old, new))
