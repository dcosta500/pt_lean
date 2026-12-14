"""Render the "21 %" progress video (1920x1080, 30 fps) with the soundtrack.

    python3 video/render_21.py <song.mp3> <out.mp4>              # full video
    python3 video/render_21.py <song.mp3> <out.png> 5,16.5,40    # preview stills

Every square of the grid is one in-force article with formal content, ordered by the year of its act; its state comes from
results/coverage.json (tools/coverage.py). Times are pinned to the soundtrack, which starts START seconds into the song.
"""
import collections
import json
import os
import re
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from render import (BG, FPS, GREY, H, INK, RED, RED_BG, W, alpha_col, big_number, ease, ease_io, fmt, header, mix, mono, prog, sans,
                    SIDE, serif, side_list, typed)

START = 20.3  # seconds of the song skipped
DROP = 15.0   # first drop (35.3 s into the song)
SURGE = 38.4  # second drop (58.7 s)
END = 49.95   # last hit (70.25 s)
DUR = 52.0
THEOREMS = 13751  # theorem/lemma declarations in the Law modules that compile (2026-12-13)

# ---------- data ----------
cov = json.load(open("results/coverage.json"))
year = lambda a: int(m[1]) if (m := re.search(r"/(\d{4})", a["act"])) else 0
cov.sort(key=lambda a: (year(a), a["act"], a["ord"]))
N = len(cov)
n = collections.Counter(a["status"] for a in cov)
FORMALIZED, TRIAGED = n["formalized"], n["triaged"]
DONE = FORMALIZED + TRIAGED
PCT = 100 * DONE / N
kinds = collections.Counter(k for a in cov for k in a["kinds"])

ROWS, PITCH = 108, 4
COLS = -(-N // ROWS)
GX, GY = (W - COLS * PITCH) // 2, 440
col = np.arange(N) // ROWS
row = np.arange(N) % ROWS
done = np.array([a["status"] in ("formalized", "triaged") for a in cov])
rng = np.random.default_rng(5)
jit = rng.random(N)

# articles of the confirmed issues (ISSUES.md)
ISSUES = {("Lei 110/2009", "281"), ("Lei 15/2001", "89"), ("Lei 7/2009", "521"), ("DL 48/1995", "279"), ("DL 48/1995", "69-B"),
          ("Lei 2/2014", "95"), ("Lei 2/2014", "83"), ("DL 433/1999", "293"), ("DL 73/2010", "55"), ("Lei 82-E/2014", "101-A"),
          ("DL 18/2008", "256-A"), ("Lei 150/1999", "66"), ("DL 215/1989", "66-A"), ("DL 215/1989", "66"), ("DL 215/1989", "36-A"),
          ("DL 262/1986", "279"), ("DL 73/2010", "2"), ("Lei 2/2014", "103"), ("Lei 41/2013", "1102")}
pos = {}
for i, a in enumerate(cov):
    k = (a["act"], a["label"])
    if k == ("DL 73/2010", "2") and a["ctx"] != "decreto":
        continue
    if k in ISSUES and k not in pos and a["status"] == "formalized":
        pos[k] = i
assert len(pos) == len(ISSUES) == 19, ISSUES - set(pos)
MARKS = sorted(pos.values())


def xy(i):
    return GX + int(col[i]) * PITCH + 1, GY + int(row[i]) * PITCH + 1


def draw_grid(img, d, appear=1.0, lit=0.0, fade=1.0, axis=True):
    """appear: left-to-right reveal of the faint squares; lit: the done ones turn dark."""
    a = np.asarray(img).copy()
    c = col / COLS
    vis = np.clip((appear * 1.25 - c - 0.15 * jit) / 0.1, 0, 1)
    on = np.clip((lit * 1.2 - 0.75 * c - 0.3 * jit) / 0.12, 0, 1) * done
    bg, faint, ink = (np.array(x, float) for x in (BG, (214, 214, 209), INK))
    base = bg + (faint - bg) * vis[:, None]
    rgb = base + (ink - base) * on[:, None]
    rgb = (bg + (rgb - bg) * fade).astype(np.uint8)
    for dx in range(PITCH - 1):
        for dy in range(PITCH - 1):
            a[GY + row * PITCH + dy, GX + col * PITCH + dx] = rgb
    img.paste(Image.fromarray(a))
    if axis:
        ys = np.array([year(x) for x in cov])
        for y in (1966, 1986, 1999, 2009, 2015, 2021):
            i = int(np.searchsorted(ys, y))
            d.text((GX + int(col[i]) * PITCH, GY + ROWS * PITCH + 14), str(y), font=mono(17), fill=alpha_col(GREY, fade * min(appear, 1)))


# ---------- scenes ----------
def scene_title(img, d, t):
    a = 1 - prog(t, 3.2, 3.6)
    crop = SIDE.crop((0, int(t * 22), 260, int(t * 22) + 700))
    img.paste(Image.blend(Image.new("RGB", crop.size, BG), crop, a), (1320, 190))
    d.text((120, 300), typed("Estamos a pôr o direito", prog(t, 0.2, 1.1)), font=serif(84), fill=alpha_col(INK, a))
    d.text((120, 402), typed("português", prog(t, 1.1, 1.5)), font=serif(84), fill=alpha_col(INK, a))
    p = ease(prog(t, 1.75, 2.2))
    d.text((120, 504 + 14 * (1 - p)), "em Lean.", font=sans(82), fill=alpha_col(INK, a * p))


def scene_corpus(img, d, t):
    a = ease(prog(t, 3.6, 4.0))
    draw_grid(img, d, appear=ease_io(prog(t, 3.4, 8.2)), fade=a)
    big_number(d, 120, 130, N * ease_io(prog(t, 3.7, 6.6)), "artigos",
               "em vigor com prazos, taxas, valores ou limites.", a)
    d.text((GX, 920), "cada quadrado é um artigo, por ano do diploma", font=mono(20), fill=alpha_col(GREY, a * ease(prog(t, 5.5, 6.0))))
    side_list(d, [(fmt(kinds["deadline"]), "com prazos", False), (fmt(kinds["rate"]), "com taxas", False),
                  (fmt(kinds["penalty"]), "com sanções", False)], 8.6, t, x=1260, y=140, a=a)
    if t > 12:
        x = GX + COLS * PITCH * prog(t, 12, DROP)
        d.line([(x, GY - 12), (x, GY + ROWS * PITCH + 6)], fill=alpha_col(INK, 0.6), width=2)


def scene_drop(img, d, t):
    out = 1 - prog(t, 21.3, 21.7)
    draw_grid(img, d, lit=ease(prog(t, DROP, DROP + 2.2)), fade=out)
    p = ease(prog(t, DROP, DROP + 1.3))
    d.text((120, 96), f"{PCT * p:.0f} %", font=mono(230, 620), fill=alpha_col(INK, out))
    d.text((122, 368), "já tratados, artigo a artigo.", font=serif(40), fill=alpha_col(GREY, out))
    side_list(d, [(fmt(FORMALIZED), "formalizados em Lean", False), (fmt(TRIAGED), "revistos, sem nada a calcular", False),
                  (fmt(THEOREMS), "teoremas verificados", False)], DROP + 1.2, t, x=1020, y=140, a=out)
    flash = 1 - prog(t, DROP, DROP + 0.35)
    if flash > 0:
        img.paste(Image.blend(img, Image.new("RGB", (W, H), (255, 255, 255)), 0.6 * flash ** 2))


CODES = ["Código Civil", "Código do Trabalho", "Código de Processo Civil", "Código das Sociedades Comerciais", "Código dos Contratos Públicos", "Código Contributivo", "Código do IRS", "Código do IRC",
         "Código do IVA", "Lei Geral Tributária", "Procedimento e Processo Tributário", "Infrações Tributárias (RGIT)",
         "Instituições de Crédito (RGICSF)"]


def scene_codes(img, d, t):
    a = ease(prog(t, 21.7, 22.0)) * (1 - prog(t, 26.6, 27.0))
    d.text((120, 190), "Sem artigos por tratar:", font=serif(54), fill=alpha_col(INK, a))
    for i, c in enumerate(CODES):
        p = ease(prog(t, 22.1 + i * 0.16, 22.4 + i * 0.16))
        x, y = 120 + (i // 7) * 860, 320 + (i % 7) * 76
        k = a * p
        d.line([(x, y + 22), (x + 9, y + 32), (x + 26, y + 10)], fill=alpha_col(INK, k), width=4)
        d.text((x + 50 - 14 * (1 - p), y), c, font=serif(36), fill=alpha_col(INK, k))


def tag(d, s, a):
    d.text((120, 190), s, font=mono(26, 500), fill=alpha_col(GREY, a))


def scene_sum(img, d, t):
    a = ease(prog(t, 27.0, 27.3)) * (1 - prog(t, 32.4, 32.8))
    tag(d, "Código Contributivo · art. 281.º, n.º 1, al. e), iii)", a)
    f = serif(58)
    d.text((120, 260), "«2012 em 19,3 % cabendo respectivamente", font=f, fill=alpha_col(INK, a))
    d.text((120, 340), "11,7 % e 7,7 % à entidade empregadora e ao trabalhador»", font=f, fill=alpha_col(INK, a))
    p = ease(prog(t, 28.8, 29.2))
    g = mono(110, 600)
    s = "11,7 + 7,7 = "
    d.text((120, 560), s, font=g, fill=alpha_col(INK, a * p))
    q = ease(prog(t, 29.6, 29.9))
    d.text((120 + d.textlength(s, font=g), 560), "19,4", font=g, fill=alpha_col(RED, a * q))
    d.text((120, 730), "A soma na lei está errada por 0,1 pontos.", font=serif(38), fill=alpha_col(GREY, a * ease(prog(t, 30.2, 30.6))))


def scene_capital(img, d, t):
    a = ease(prog(t, 32.8, 33.1)) * (1 - prog(t, 38.0, SURGE))
    tag(d, "Código das Sociedades Comerciais · art. 279.º, n.º 2", a)
    f = serif(58)
    s1, s2 = "«o capital mínimo prescrito no ", "n.º 3 do artigo 276.º"
    x, w = 120 + d.textlength(s1, font=f), d.textlength(s2, font=f)
    d.text((120, 260), s1, font=f, fill=alpha_col(INK, a))
    h = ease(prog(t, 33.5, 34.0))
    if h > 0:
        d.rectangle([x - 4, 262, x + (w + 8) * h, 332], fill=alpha_col(RED_BG, a))
    d.text((x, 260), s2, font=f, fill=alpha_col(mix(INK, RED, h), a))
    d.text((x + w, 260), "»", font=f, fill=alpha_col(INK, a))
    for i, (num, val, lab, c) in enumerate((("n.º 3", "1 cêntimo", "valor mínimo de uma ação", RED),
                                            ("n.º 5", "50 000 €", "capital mínimo da sociedade", INK))):
        p = ease(prog(t, 34.2 + i * 0.9, 34.7 + i * 0.9)) * a
        y = 440 + i * 170
        d.text((120, y + 36), num, font=mono(34, 500), fill=alpha_col(GREY, p))
        d.text((300, y), val, font=mono(84, 600), fill=alpha_col(c, p))
        d.text((1000, y + 30), lab, font=serif(40), fill=alpha_col(GREY, p))
    d.text((120, 820), "A lei remete para o número errado.", font=serif(38), fill=alpha_col(GREY, a * ease(prog(t, 36.0, 36.4))))


def scene_issues(img, d, t):
    out = 1 - prog(t, 44.8, 45.2)
    draw_grid(img, d, lit=1.0, fade=0.38 * out, axis=False)
    for k, i in enumerate(MARKS):
        p = prog(t, SURGE + k * 0.09, SURGE + k * 0.09 + 0.45)
        if p <= 0:
            continue
        x, y = xy(i)
        r = 9 + 34 * (1 - ease(p))
        d.ellipse([x - r, y - r, x + r, y + r], outline=alpha_col(RED, out), width=3, fill=alpha_col(RED, out) if p > 0.55 else None)
    big_number(d, 120, 110, 19 * ease(prog(t, SURGE, SURGE + 1.2)), "", "problemas novos confirmados na lei", out, size=190, color=RED,
               dot=False, sub_size=46)
    p = ease(prog(t, SURGE + 1.8, SURGE + 2.2)) * out
    d.text((1100, 170), "129", font=mono(90, 600), fill=alpha_col(INK, p))
    d.text((1100, 282), "outros dependem de como se lê o texto", font=serif(36), fill=alpha_col(GREY, p))
    d.text((120, 920), "revistos 75 de 391 módulos novos · a lista completa dos 19, com ligações à lei, está no repositório", font=mono(20),
           fill=alpha_col(GREY, ease(prog(t, SURGE + 2.6, SURGE + 3.0)) * out))


def scene_outro(img, d, t):
    def center(s, y, f, c, a):
        d.text(((W - d.textlength(s, font=f)) / 2, y), s, font=f, fill=alpha_col(c, a))
    a = ease(prog(t, 45.2, 45.7))
    center("21 % feito.", 330, serif(120), INK, a)
    x0, x1, y = 460, 1460, 530
    d.rectangle([x0, y, x1, y + 14], fill=alpha_col((214, 214, 209), a))
    d.rectangle([x0, y, x0 + (x1 - x0) * PCT / 100 * ease(prog(t, 45.6, 46.8)), y + 14], fill=alpha_col(INK, a))
    center("O direito português em Lean.", 600, serif(40), GREY, ease(prog(t, 46.6, 47.0)))
    center("github.com/luistodobom/pt_lean", 690, mono(32, 560), INK, ease(prog(t, 47.2, 47.6)))


SCENES = [(3.6, scene_title), (DROP, scene_corpus), (21.7, scene_drop), (27.0, scene_codes), (32.8, scene_sum), (SURGE, scene_capital),
          (45.2, scene_issues), (DUR + 1, scene_outro)]


def frame(t):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    next(s for end, s in SCENES if t < end)(img, d, t)
    header(d, 1 - prog(t, 44.8, 45.2))
    return img


def main():
    song, out = sys.argv[1], sys.argv[2]
    if len(sys.argv) > 3:
        for t in map(float, sys.argv[3].split(",")):
            frame(t).save(out.replace(".png", f"_{t:05.2f}.png"))
        return
    ff = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
                           "-ss", str(START), "-i", song, "-t", str(DUR), "-map", "0:v", "-map", "1:a",
                           "-af", f"afade=t=in:d=0.3,afade=t=out:st={END}:d={DUR - END - 0.05:.2f}",
                           "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", "-preset", "medium", "-c:a", "aac", "-b:a", "192k",
                           "-movflags", "+faststart", out], stdin=subprocess.PIPE)
    total = int(DUR * FPS)
    for i in range(total):
        ff.stdin.write(frame(i / FPS).tobytes())
        if i % 150 == 0:
            print(f"{i}/{total}", file=sys.stderr)
    ff.stdin.close()
    if ff.wait():
        sys.exit("ffmpeg failed")


if __name__ == "__main__":
    main()
