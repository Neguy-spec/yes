import math
import os
import struct
import sys
import zlib

SCALE = 2
SIZE = 1024 * SCALE
HALF = SIZE / 2.0
RADIUS = 230 * SCALE

buf = bytearray(SIZE * SIZE * 4)


def clamp(value, low=0.0, high=1.0):
    return max(low, min(high, value))


def signed_distance_round_rect(x, y, half_w, half_h, radius):
    qx = abs(x - HALF) - (half_w - radius)
    qy = abs(y - HALF) - (half_h - radius)
    return math.hypot(max(qx, 0.0), max(qy, 0.0)) + min(max(qx, qy), 0.0) - radius


def set_pixel(x, y, color):
    i = (y * SIZE + x) * 4
    buf[i] = color[0]
    buf[i + 1] = color[1]
    buf[i + 2] = color[2]
    buf[i + 3] = color[3]


def blend(x, y, color):
    if x < 0 or y < 0 or x >= SIZE or y >= SIZE:
        return
    i = (y * SIZE + x) * 4
    a = color[3] / 255.0
    if a <= 0:
        return
    if a >= 1:
        buf[i] = color[0]
        buf[i + 1] = color[1]
        buf[i + 2] = color[2]
        buf[i + 3] = 255
        return
    inv = 1.0 - a
    da = buf[i + 3] / 255.0
    out_a = a + da * inv
    if out_a <= 0:
        return
    for c in range(3):
        src = color[c] * a
        dst = buf[i + c] * da * inv
        buf[i + c] = int(clamp((src + dst) / out_a, 0, 255))
    buf[i + 3] = int(out_a * 255)


for y in range(SIZE):
    ny = (y - HALF) / HALF
    for x in range(SIZE):
        nx = (x - HALF) / HALF
        dist = signed_distance_round_rect(x, y, HALF - 6 * SCALE, HALF - 6 * SCALE, RADIUS)
        alpha = clamp(0.5 - dist, 0.0, 1.0)
        if alpha <= 0:
            continue
        base = (
            int(11 + 18 * clamp((ny + 1) / 2)),
            int(16 + 9 * clamp((ny + 1) / 2)),
            int(41 + 28 * clamp((ny + 1) / 2)),
            int(alpha * 255),
        )
        glow = math.exp(-((nx * nx + ny * ny) * 2.4))
        base = (
            min(255, int(base[0] + 18 * glow)),
            min(255, int(base[1] + 38 * glow)),
            min(255, int(base[2] + 62 * glow)),
            base[3],
        )
        set_pixel(x, y, base)


def fill_polygon(points, color_fn):
    ys = [p[1] for p in points]
    y_min = max(0, int(min(ys)))
    y_max = min(SIZE - 1, int(math.ceil(max(ys))))
    edges = list(zip(points, points[1:] + points[:1]))
    for y in range(y_min, y_max + 1):
        scan = y + 0.5
        xs = []
        for (x1, y1), (x2, y2) in edges:
            if y1 == y2:
                continue
            if min(y1, y2) <= scan < max(y1, y2):
                t = (scan - y1) / (y2 - y1)
                xs.append(x1 + t * (x2 - x1))
        xs.sort()
        for i in range(0, len(xs) - 1, 2):
            x_start = max(0, int(math.ceil(xs[i])))
            x_end = min(SIZE - 1, int(xs[i + 1]))
            for x in range(x_start, x_end + 1):
                blend(x, y, color_fn(x, y))


p_top = [(512, 175), (820, 350), (512, 525), (204, 350)]
p_left = [(204, 350), (512, 525), (512, 855), (204, 680)]
p_right = [(512, 525), (820, 350), (820, 680), (512, 855)]
p_top = [(int(x * SCALE), int(y * SCALE)) for x, y in p_top]
p_left = [(int(x * SCALE), int(y * SCALE)) for x, y in p_left]
p_right = [(int(x * SCALE), int(y * SCALE)) for x, y in p_right]


def top_color(x, y):
    t = clamp((y / SIZE) * 1.2)
    return (int(94 + 60 * t), int(229 - 40 * t), int(238 - 20 * t), 255)


def left_color(x, y):
    t = clamp((y / SIZE) * 1.1)
    return (int(28 + 30 * t), int(112 + 60 * t), int(232 + 15 * t), 255)


def right_color(x, y):
    t = clamp((y / SIZE) * 1.1)
    return (int(121 + 60 * t), int(63 + 35 * t), int(224 + 20 * t), 255)


fill_polygon(p_left, left_color)
fill_polygon(p_right, right_color)
fill_polygon(p_top, top_color)


def distance_to_segment(px, py, a, b):
    ax, ay = a
    bx, by = b
    dx = bx - ax
    dy = by - ay
    length_sq = dx * dx + dy * dy
    if length_sq == 0:
        return math.hypot(px - ax, py - ay)
    t = clamp(((px - ax) * dx + (py - ay) * dy) / length_sq)
    return math.hypot(px - (ax + t * dx), py - (ay + t * dy))


def draw_line(a, b, color, thickness):
    x_min = max(0, int(min(a[0], b[0]) - thickness))
    x_max = min(SIZE - 1, int(max(a[0], b[0]) + thickness))
    y_min = max(0, int(min(a[1], b[1]) - thickness))
    y_max = min(SIZE - 1, int(max(a[1], b[1]) + thickness))
    half = thickness / 2.0
    for y in range(y_min, y_max + 1):
        for x in range(x_min, x_max + 1):
            if distance_to_segment(x + 0.5, y + 0.5, a, b) <= half:
                blend(x, y, color)


def interp(a, b, t):
    return (
        int(a[0] + (b[0] - a[0]) * t),
        int(a[1] + (b[1] - a[1]) * t),
    )


grid_color = (225, 244, 255, 130)
outline_color = (190, 235, 255, 220)
thick = 5 * SCALE

for face in (p_top, p_left, p_right):
    for t in (1 / 3, 2 / 3):
        draw_line(interp(face[0], face[1], t), interp(face[3], face[2], t), grid_color, thick)
        draw_line(interp(face[0], face[3], t), interp(face[1], face[2], t), grid_color, thick)

for face in (p_top, p_left, p_right):
    for i in range(4):
        draw_line(face[i], face[(i + 1) % 4], outline_color, 7 * SCALE)

draw_line(p_top[0], p_left[2], outline_color, 5 * SCALE)
draw_line(p_top[1], p_right[2], outline_color, 5 * SCALE)

down = bytearray(1024 * 1024 * 4)
for y in range(1024):
    for x in range(1024):
        sx = x * SCALE
        sy = y * SCALE
        total = [0, 0, 0, 0]
        for dy in range(SCALE):
            for dx in range(SCALE):
                i = ((sy + dy) * SIZE + (sx + dx)) * 4
                for c in range(4):
                    total[c] += buf[i + c]
        o = (y * 1024 + x) * 4
        for c in range(4):
            down[o + c] = total[c] // (SCALE * SCALE)


def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)


raw = bytearray()
for y in range(1024):
    raw.append(0)
    row = down[y * 1024 * 4:(y + 1) * 1024 * 4]
    raw.extend(row)

png = b"\x89PNG\r\n\x1a\n"
png += chunk(b"IHDR", struct.pack(">IIBBBBB", 1024, 1024, 8, 6, 0, 0, 0))
png += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
png += chunk(b"IEND", b"")

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
output = sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, "FILES", "AppIcon.png")
os.makedirs(os.path.dirname(output), exist_ok=True)
with open(output, "wb") as handle:
    handle.write(png)
print("wrote", output, len(png), "bytes")
