from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024


def vertical_gradient(size, top, bottom):
    base = Image.new("RGBA", (size, size), top)
    draw = ImageDraw.Draw(base)
    for y in range(size):
        t = y / (size - 1)
        color = tuple(int(top[i] * (1 - t) + bottom[i] * t) for i in range(4))
        draw.line((0, y, size, y), fill=color)
    return base


def add_soft_glow(image, accent):
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)

    glow_draw.ellipse((120, 84, 920, 820), fill=(*accent[:3], 50))
    glow_draw.ellipse((210, 180, 814, 784), fill=(255, 255, 255, 26))

    glow = glow.filter(ImageFilter.GaussianBlur(90))
    image.alpha_composite(glow)


def add_glyph(image, accent):
    glyph_shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(glyph_shadow)

    top_bar = (318, 300, 706, 430)
    shadow_draw.rounded_rectangle(
        (top_bar[0], top_bar[1] + 20, top_bar[2], top_bar[3] + 20),
        radius=56,
        fill=(0, 0, 0, 34),
    )

    columns = [
        (334, 484, 450, 738),
        (476, 436, 594, 784),
        (620, 530, 738, 716),
    ]
    for rect in columns:
        shadow_draw.rounded_rectangle(
            (rect[0], rect[1] + 20, rect[2], rect[3] + 20),
            radius=48,
            fill=(0, 0, 0, 28),
        )

    glyph_shadow = glyph_shadow.filter(ImageFilter.GaussianBlur(24))
    image.alpha_composite(glyph_shadow)

    glyph = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    glyph_draw = ImageDraw.Draw(glyph)

    glyph_draw.rounded_rectangle(top_bar, radius=56, fill=(255, 255, 255, 242))
    glyph_draw.ellipse((638, 324, 726, 412), fill=accent)

    column_fills = [
        ((334, 484, 450, 738), (255, 255, 255, 232)),
        ((476, 436, 594, 784), accent),
        ((620, 530, 738, 716), (255, 255, 255, 168)),
    ]
    for rect, fill in column_fills:
        glyph_draw.rounded_rectangle(rect, radius=48, fill=fill)

    image.alpha_composite(glyph)


def add_surface_depth(image):
    highlight = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    highlight_draw = ImageDraw.Draw(highlight)
    highlight_draw.rounded_rectangle((42, 42, SIZE - 42, SIZE - 42), radius=240, outline=(255, 255, 255, 44), width=8)
    highlight = highlight.filter(ImageFilter.GaussianBlur(10))
    image.alpha_composite(highlight)



def make_icon(bg_top, bg_bottom, accent, output_path):
    image = vertical_gradient(SIZE, bg_top, bg_bottom)
    image = image.filter(ImageFilter.GaussianBlur(0.3))

    add_soft_glow(image, accent)
    add_surface_depth(image)
    add_glyph(image, accent)

    image.save(output_path)


base_path = "/Users/yunuskaynarpinar/Desktop/Photopilot/Photopilot/PhotoPilot/Assets.xcassets/AppIcon.appiconset"
make_icon((82, 109, 171, 255), (20, 27, 44, 255), (156, 206, 255, 255), f"{base_path}/AppIcon-Light.png")
make_icon((32, 39, 61, 255), (8, 11, 19, 255), (151, 204, 255, 255), f"{base_path}/AppIcon-Dark.png")
make_icon((70, 102, 166, 255), (17, 26, 47, 255), (120, 181, 255, 255), f"{base_path}/AppIcon-Tinted.png")
