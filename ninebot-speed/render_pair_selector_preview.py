#!/usr/bin/env python3
"""Render preview (simulation) for the vehicle-pairing selector, code15."""
import math, pathlib, subprocess, tempfile
from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent
HOME = pathlib.Path.home()
FONT = ROOT / "app/src/main/assets/fonts/MiSans-Bold.ttf"
FONT2 = ROOT / "app/src/main/assets/fonts/MiSans-Semibold.ttf"
ICON = ROOT / "icon_bright_source.png"
OUT_PNG = HOME / "workspace/your_files/preview/ninebot-speed-pair-selector-preview.png"
OUT_MP4 = HOME / "workspace/your_files/preview/ninebot-speed-pair-selector-preview.mp4"
W, H = 900, 1950
BG = (242, 245, 248); SURFACE = (255, 255, 255); ALT = (238, 242, 246)
BORDER = (216, 224, 232); TEXT = (28, 43, 56); MUTED = (107, 122, 137)
ACCENT = (58, 90, 124); BLUE = (0, 110, 255)

def font(size, bold=True):
    return ImageFont.truetype(str(FONT if bold else FONT2), size)

def rr(d, box, r, fill, outline=BORDER, width=2):
    d.rounded_rectangle(box, radius=r, fill=fill, outline=outline, width=width)

def center(d, box, text, f, color):
    x0, y0, x1, y1 = box
    bb = d.textbbox((0, 0), text, font=f)
    d.text(((x0 + x1 - (bb[2] - bb[0])) / 2 - bb[0],
            (y0 + y1 - (bb[3] - bb[1])) / 2 - bb[1]), text, font=f, fill=color)

def chevron(d, cx, cy, s=16, color=MUTED):
    d.line([(cx - s, cy - s // 2), (cx, cy + s // 2), (cx + s, cy - s // 2)],
           fill=color, width=5, joint="curve")

def frame(t):
    """t in [0,1]: selector press -> dialog rises -> rows appear -> row picked."""
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img, "RGBA")
    # header
    d.text((64, 70), "九号速度", font=font(54), fill=TEXT)
    d.text((64, 140), "我的车辆", font=font(30, False), fill=MUTED)
    # hero card
    rr(d, (48, 220, 852, 760), 44, SURFACE)
    d.text((92, 258), "车辆连接", font=font(28), fill=MUTED)
    rr(d, (690, 248, 808, 300), 26, ALT)
    center(d, (690, 248, 808, 300), "未连接", font(26), MUTED)
    if ICON.exists():
        icon = Image.open(ICON).convert("RGBA").resize((120, 120))
        img.paste(icon, (92, 330), icon)
    d.text((244, 344), "连接你的九号", font=font(46), fill=TEXT)
    d.text((244, 408), "开启蓝牙，发现附近车辆", font=font(28, False), fill=MUTED)
    # selector box (press scale early)
    press = 1 - 0.02 * math.sin(min(max(t / 0.18, 0), 1) * math.pi) if t < 0.18 else 1
    cx, cy = 450, 560
    w2, h2 = 360 * press, 72 * press
    box = (cx - w2, cy - h2, cx + w2, cy + h2)
    picked = t > 0.88
    rr(d, box, 32, (232, 242, 255) if picked else ALT,
       outline=BLUE if picked else BORDER, width=3 if picked else 2)
    d.text((box[0] + 36, box[1] + 22), "选择车辆配对", font=font(27), fill=MUTED)
    d.text((box[0] + 36, box[1] + 62),
           "MzMIX2024 · 已选择，等待配对认证" if picked else "未选择车辆 · 点选附近车辆",
           font=font(34), fill=TEXT)
    chevron(d, box[2] - 52, cy)
    # buttons
    rr(d, (92, 656, 438, 732), 30, ACCENT, outline=ACCENT)
    center(d, (92, 656, 438, 732), "扫描车辆", font(32), (255, 255, 255))
    rr(d, (462, 656, 808, 732), 30, ALT)
    center(d, (462, 656, 808, 732), "配对认证", font(32), MUTED)
    # dialog sheet rises after press
    p = min(max((t - 0.18) / 0.22, 0), 1)
    p = 1 - (1 - p) ** 3
    if t > 0.86:  # dialog closes after the user picks a vehicle
        p *= max(0.0, 1 - (t - 0.86) / 0.12)
    if p > 0:
        dy = int((1 - p) * 700)
        top = 830 + dy
        d.rectangle((0, 780, W, H), fill=(20, 30, 45, int(90 * p)))
        rr(d, (48, top, 852, 1840 + dy), 44, SURFACE)
        d.text((92, top + 44), "选择车辆配对", font=font(42), fill=TEXT)
        d.text((92, top + 112), "点选要配对的车辆（不会自动连接）。",
               font=font(28, False), fill=MUTED)
        rows = [
            ("MzMIX2024", "0WDA••••••  -52 dBm  [****1A:2B]"),
            ("F90M / Fz110", "N9DF••••••  -67 dBm  [****3C:4D]"),
            ("MZ MIX 25", "2PDE••••••  -74 dBm  [****5E:6F]"),
        ]
        for i, (name, meta) in enumerate(rows):
            rp = min(max((t - 0.42 - i * 0.12) / 0.16, 0), 1)
            if rp <= 0:
                continue
            y = top + 190 + i * 190 + int((1 - rp) * 40)
            sel = t > 0.78 and i == 0
            rr(d, (92, y, 808, y + 156), 30,
               (232, 242, 255) if sel else ALT,
               outline=BLUE if sel else BORDER, width=3 if sel else 2)
            d.text((128, y + 28), name, font=font(36), fill=TEXT)
            d.text((128, y + 88), meta, font=font(27, False), fill=MUTED)
            if sel:
                center(d, (640, y + 44, 776, y + 112), "已选择", font(30), BLUE)
        center(d, (92, top + 790, 808, top + 880), "关闭", font(32), MUTED)
    d.text((64, 1880), "预览模拟 · 非真机截图", font=font(24, False), fill=MUTED)
    return img

def main():
    OUT_PNG.parent.mkdir(parents=True, exist_ok=True)
    frame(0.82).save(OUT_PNG)
    print("png", OUT_PNG)
    fps, seconds = 60, 4
    with tempfile.TemporaryDirectory() as td:
        for i in range(fps * seconds):
            frame(i / (fps * seconds - 1)).save(f"{td}/{i:04d}.png")
        subprocess.run(["ffmpeg", "-y", "-framerate", str(fps), "-i", f"{td}/%04d.png",
                        "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18",
                        str(OUT_MP4)], check=True, capture_output=True)
    print("mp4", OUT_MP4)

if __name__ == "__main__":
    main()
