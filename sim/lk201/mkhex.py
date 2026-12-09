"""bin -> one-byte-per-line hex.
  mkhex.py <in.bin> <out.hex>
"""
import sys
b = open(sys.argv[1], 'rb').read()
open(sys.argv[2], 'w').write('\n'.join('%02X' % v for v in b) + '\n')
