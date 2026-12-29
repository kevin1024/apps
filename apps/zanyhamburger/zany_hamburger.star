"""
Applet: Zany Hamburger
Summary: Zany Golf bouncing hamburger
Description: The iconic bouncing hamburger from Zany Golf Hole #2 (Hamburger Hole) springing open in mid-air over the cup while a golf ball sneaks in for a putt.
Author: kevin1024
"""

load("images/sprite_00.png", SPRITE_00_ASSET = "file")
load("images/sprite_01.png", SPRITE_01_ASSET = "file")
load("images/sprite_02.png", SPRITE_02_ASSET = "file")
load("images/sprite_03.png", SPRITE_03_ASSET = "file")
load("images/sprite_04.png", SPRITE_04_ASSET = "file")
load("images/sprite_05.png", SPRITE_05_ASSET = "file")
load("images/sprite_06.png", SPRITE_06_ASSET = "file")
load("images/sprite_07.png", SPRITE_07_ASSET = "file")
load("images/sprite_08.png", SPRITE_08_ASSET = "file")
load("images/sprite_09.png", SPRITE_09_ASSET = "file")
load("images/sprite_10.png", SPRITE_10_ASSET = "file")
load("images/sprite_11.png", SPRITE_11_ASSET = "file")
load("render.star", "render")
load("schema.star", "schema")

BG_GREEN = SPRITE_00_ASSET.readall()
BG_BLACK = SPRITE_01_ASSET.readall()
BALL = SPRITE_02_ASSET.readall()

# All 9 real 1988 Apple IIGS SPRITES8.SPR bouncing hamburger frames (closed -> fully expanded!)
BURGERS = [
    (SPRITE_03_ASSET.readall(), 20, 14),
    (SPRITE_04_ASSET.readall(), 20, 15),
    (SPRITE_05_ASSET.readall(), 20, 17),
    (SPRITE_06_ASSET.readall(), 20, 18),
    (SPRITE_07_ASSET.readall(), 20, 20),
    (SPRITE_08_ASSET.readall(), 20, 23),
    (SPRITE_09_ASSET.readall(), 20, 24),
    (SPRITE_10_ASSET.readall(), 20, 26),
    (SPRITE_11_ASSET.readall(), 20, 27),
]

# Exact 1988 Apple IIGS 65816 single "clicking fast" ramp straight from CODE ($8370/$837F/$8416):
# 1.0s rest -> ONE ramp (Levels 5 -> 6 -> 7 -> 9 -> 10 -> 11 -> 12 -> 12 w/ putt) -> 3.4s post-putt settle
# Total = 150 frames = 15.0s @ 100ms/step (one complete ramp per 15s Tidbyt display slot;
# identical rest frames collapse in WebP with zero extra size).
# Each tuple is (sprite_idx, y_top), where y_top = 16 - round(top_lift * 16 / 51).
RAMP = [
    # Level 5 (6f, peak lift 2px)
    (1, 16),
    (2, 15),
    (2, 14),
    (1, 14),
    (0, 15),
    (0, 15),
    # Level 6 (8f, peak lift 3px)
    (1, 16),
    (2, 14),
    (3, 13),
    (3, 13),
    (2, 13),
    (1, 13),
    (0, 14),
    (0, 15),
    # Level 7 (11f, peak lift 6px)
    (1, 16),
    (2, 14),
    (3, 13),
    (4, 11),
    (4, 11),
    (4, 10),
    (3, 10),
    (2, 11),
    (1, 12),
    (0, 13),
    (0, 15),
    # Level 9 (13f, peak lift 8px)
    (1, 16),
    (2, 14),
    (3, 12),
    (4, 11),
    (5, 9),
    (5, 9),
    (5, 8),
    (4, 8),
    (3, 9),
    (2, 10),
    (1, 11),
    (0, 13),
    (0, 15),
    # Level 10 (15f, peak lift 10px)
    (1, 16),
    (2, 15),
    (3, 12),
    (4, 10),
    (5, 8),
    (5, 7),
    (5, 6),
    (5, 6),
    (5, 6),
    (4, 6),
    (3, 7),
    (2, 8),
    (1, 10),
    (0, 12),
    (0, 15),
    # Level 11 (17f, peak lift 13px - full 9-frame accordion!)
    (1, 16),
    (2, 15),
    (3, 12),
    (4, 10),
    (5, 8),
    (6, 6),
    (7, 5),
    (8, 4),
    (7, 3),
    (6, 3),
    (5, 3),
    (4, 4),
    (3, 5),
    (2, 7),
    (1, 9),
    (0, 12),
    (0, 14),
    # Level 12 #1 (18f, peak lift 16px - max-height bounce!)
    (1, 16),
    (2, 13),
    (3, 9),
    (4, 7),
    (5, 5),
    (6, 3),
    (7, 2),
    (8, 1),
    (8, 0),
    (7, 0),
    (6, 0),
    (5, 1),
    (4, 2),
    (3, 4),
    (2, 6),
    (1, 8),
    (0, 11),
    (0, 14),
    # Level 12 #2 (18f, peak lift 16px - red golf ball drops underneath into the cup!)
    (1, 16),
    (2, 13),
    (3, 9),
    (4, 7),
    (5, 5),
    (6, 3),
    (7, 2),
    (8, 1),
    (8, 0),
    (7, 0),
    (6, 0),
    (5, 1),
    (4, 2),
    (3, 4),
    (2, 6),
    (1, 8),
    (0, 11),
    (0, 14),
]

INTRO_REST = 10
OUTRO_REST = 34
BALL_START = INTRO_REST + len(RAMP) - 18  # Frame 98: start of Level 12 #2
SCHEDULE = [(0, 16)] * INTRO_REST + RAMP + [(0, 16)] * OUTRO_REST
NUM_FRAMES = len(SCHEDULE)

def place(x, y, child):
    return render.Padding(
        pad = (x, y, 0, 0),
        child = child,
    )

def main(config):
    bg_style = config.get("bg_style", "green")
    show_ball = config.bool("show_ball", True)
    speed_ms = int(config.get("speed_ms", "100"))

    bg_src = BG_BLACK if bg_style == "black" else BG_GREEN

    frames = []
    for f in range(NUM_FRAMES):
        b_idx, by = SCHEDULE[f]
        bsp, bw, bh = BURGERS[b_idx]

        layers = [
            render.Image(src = bg_src, width = 64, height = 32),
        ]

        # Little red golf ball rolling down the isometric green and dropping into the cup during Level 12 #2!
        if show_ball:
            if f >= BALL_START and f <= BALL_START + 11:
                u = (f - BALL_START) / 11.0
                bx = int(60 + (30 - 60) * u + 0.5)
                by_ball = int(13 + (26 - 13) * u + 0.5)
                layers.append(place(bx, by_ball, render.Image(src = BALL, width = 3, height = 3)))
            elif f == BALL_START + 12 or f == BALL_START + 13:
                layers.append(place(31, 26, render.Box(width = 1, height = 1, color = "#E0E0E0")))

        layers.append(place(22, by, render.Image(src = bsp, width = bw, height = bh)))

        frames.append(
            render.Box(
                width = 64,
                height = 32,
                color = "#000000",
                child = render.Stack(children = layers),
            ),
        )

    return render.Root(
        delay = speed_ms,
        child = render.Animation(children = frames),
    )

def get_schema():
    return schema.Schema(
        version = "1",
        fields = [
            schema.Dropdown(
                id = "bg_style",
                name = "Course Style",
                desc = "Classic Hole #2 putting green or pure black background",
                icon = "flag",
                default = "green",
                options = [
                    schema.Option(display = "Hole #2 Putting Green", value = "green"),
                    schema.Option(display = "Pure Black", value = "black"),
                ],
            ),
            schema.Toggle(
                id = "show_ball",
                name = "Rolling Golf Ball",
                desc = "Sink a putt underneath the bouncing hamburger",
                icon = "circle",
                default = True,
            ),
            schema.Dropdown(
                id = "speed_ms",
                name = "Bounce Speed",
                desc = "Animation frame delay in milliseconds",
                icon = "gauge",
                default = "100",
                options = [
                    schema.Option(display = "Fast", value = "75"),
                    schema.Option(display = "Authentic 1988 (100ms)", value = "100"),
                    schema.Option(display = "Relaxed", value = "130"),
                ],
            ),
        ],
    )
