"""Tells the colors along the left side of a photo of the app: near the top, in the
middle and near the foot, as #262624 #1F1E1D #262624.

Usage: python3 -I tool/smoke/photo_colors.py <photo.bmp> <column> <inset>
<column> is how far from the left side they are read, and <inset>, how far from the
top and from the foot, in pixels of the photo. The photo has 3 or 4 bytes for each
pixel, with blue first and no compression.
"""

import pathlib
import struct
import sys


def side_colors(photo, column, inset):
    start, = struct.unpack_from('<I', photo, 10)
    width, height, _, bits = struct.unpack_from('<iiHH', photo, 18)
    if photo[:2] != b'BM' or bits not in (24, 32):
        raise ValueError(f'expected a BMP of 24 or 32 bits, found {photo[:2]} of {bits}')
    row_size = (width * bits // 8 + 3) // 4 * 4
    # A height below zero says that the rows go from the top to the foot.
    is_top_down = height < 0
    height = abs(height)

    def color_at(y):
        row = y if is_top_down else height - 1 - y
        place = start + row * row_size + column * bits // 8
        blue, green, red = photo[place:place + 3]
        return f'#{red:02X}{green:02X}{blue:02X}'

    return [color_at(y) for y in (inset, height // 2, height - 1 - inset)]


print(*side_colors(pathlib.Path(sys.argv[1]).read_bytes(), int(sys.argv[2]), int(sys.argv[3])))
