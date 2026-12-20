from pathlib import Path
import sys
p = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('icon.jpg')
if not p.exists():
    raise SystemExit('icon source missing: %s' % p)
b = p.read_bytes()
out = Path(sys.argv[2]) if len(sys.argv) > 2 else Path('DTempleSuIconData.h')
out.write_text('#pragma once\nstatic const unsigned char kDAIFloatingBearIconJPG[] = {'
              + ','.join(str(x) for x in b) + '};\n'
              + 'static const unsigned int kDAIFloatingBearIconJPGLen = %d;\n' % len(b))
print('Embedded image:', len(b))
