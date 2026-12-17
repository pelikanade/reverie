#!/usr/bin/env python3
"""Generate fcitx5 themes that follow the COSMIC theme.

Writes cosmic-dark and cosmic-light under ~/.local/share/fcitx5/themes from
COSMIC's computed theme (~/.config/cosmic/com.system76.CosmicTheme.*/v2, or the
system defaults in /usr/share/cosmic): the frosted background color, accent,
corner radii and text colors. fcitx5 draws rounded corners only from images,
and its own accent-color support only recolors flat rectangles, so the theme is
rendered to SVG here and regenerated whenever the COSMIC theme changes.
"""

import os
import re
import subprocess
from pathlib import Path

HOME = Path.home()
CONFIG_DIRS = [
    Path(os.environ.get("XDG_CONFIG_HOME", HOME / ".config")) / "cosmic",
    Path("/usr/share/cosmic"),
]
THEMES = Path(os.environ.get("XDG_DATA_HOME", HOME / ".local/share")) / "fcitx5/themes"

SHADOW = 0  # room around the panel for a drop shadow, in px; 0 keeps the
# popup surface the size of the panel
BORDER = 1
# cosmic-comp shifts and does not clip ext-background-effect blur regions
# (https://github.com/pop-os/cosmic-comp/issues/3159), which smears a blurred
# band past the panel's right and bottom edges. Until that is fixed the panel
# is drawn without blur, a little more opaque than COSMIC's frosted color so
# text behind it does not show through.
BLUR = False
UNBLURRED_ALPHA = 0.9

# fcitx5 places the highlight by growing the text box by the highlight margin,
# and the text box sits inside the content margin plus the text margin. With
# the text margin equal to the highlight margin on each axis, the highlight
# lands exactly CONTENT px from the window edge on every side.
CONTENT = BORDER + 4
HIGHLIGHT_X = 10
HIGHLIGHT_Y = 6


def read_key(theme: str, key: str) -> str | None:
    for base in CONFIG_DIRS:
        path = base / f"com.system76.CosmicTheme.{theme}" / "v2" / key
        if path.is_file():
            return path.read_text()
    return None


def field(ron: str, name: str) -> str:
    """The first `name: "#RRGGBBAA"` at the top level of a RON color struct."""
    depth = 0
    for match in re.finditer(r'[()]|(\w+):\s*"(#[0-9A-Fa-f]{8})"', ron):
        token = match.group(0)
        if token == "(":
            depth += 1
        elif token == ")":
            depth -= 1
        elif depth == 1 and match.group(1) == name:
            return match.group(2)
    raise KeyError(name)


def radius(ron: str | None, name: str, default: int) -> int:
    if ron:
        match = re.search(rf"{name}:\s*\(([\d.]+)", ron)
        if match:
            return round(float(match.group(1)))
    return default


def rgba(color: str) -> tuple[str, float]:
    """#RRGGBBAA -> (#RRGGBB, alpha) for SVG fill/fill-opacity."""
    return "#" + color[1:7], int(color[7:9], 16) / 255


def with_alpha(color: str, alpha: float) -> str:
    return color[:7] + f"{round(alpha * 255):02X}"


def fcitx_color(color: str) -> str:
    """fcitx5 reads #RRGGBBAA too, but drop the alpha when it is opaque."""
    return color[:7] if color[7:9].upper() == "FF" else color


def rounded_rect(x, y, w, h, r, fill, stroke=None, stroke_width=0, extra=""):
    color, alpha = rgba(fill)
    attrs = f'x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" ry="{r}" fill="{color}" fill-opacity="{alpha:.3f}"'
    if stroke:
        scolor, salpha = rgba(stroke)
        attrs += f' stroke="{scolor}" stroke-opacity="{salpha:.3f}" stroke-width="{stroke_width}"'
    return f"<rect {attrs} {extra}/>"


def svg(w, h, body, defs=""):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
        f"<defs>{defs}</defs>{body}</svg>\n"
    )


def panel_svgs(r, fill, border, shadow_alpha):
    """Panel and blur mask with the same geometry, 9-sliced by fcitx5."""
    inner = 2 * (r + BORDER) + 8
    size = inner + 2 * SHADOW
    # The shadow is masked to the outside of the panel, so it does not darken
    # the translucent background through it.
    defs = (
        '<filter id="s" x="-50%" y="-50%" width="200%" height="200%">'
        '<feGaussianBlur stdDeviation="3.5"/></filter>'
        f'<mask id="m"><rect width="{size}" height="{size}" fill="#fff"/>'
        + rounded_rect(SHADOW, SHADOW, inner, inner, r, "#000000FF")
        + "</mask>"
    )
    half = BORDER / 2
    body = (
        '<g mask="url(#m)">'
        + rounded_rect(SHADOW, SHADOW + 1.5, inner, inner, r, with_alpha("#000000FF", shadow_alpha), extra='filter="url(#s)"')
        + "</g>"
        + rounded_rect(SHADOW + half, SHADOW + half, inner - BORDER, inner - BORDER, r - half, fill, border, BORDER)
    )
    mask = rounded_rect(SHADOW, SHADOW, inner, inner, r, "#000000FF")
    return svg(size, size, body, defs), svg(size, size, mask), SHADOW + r + BORDER


def pill_svg(r, fill):
    """Highlight, 9-sliced with HIGHLIGHT_X/HIGHLIGHT_Y margins."""
    w, h = 2 * HIGHLIGHT_X + 4, 2 * HIGHLIGHT_Y + 4
    return svg(w, h, rounded_rect(0, 0, w, h, r, fill))


def arrow_svg(points, fill):
    color, alpha = rgba(fill)
    return svg(16, 20, f'<path d="{points}" fill="{color}" fill-opacity="{alpha:.3f}"/>')


def generate(theme: str) -> None:
    background = read_key(theme, "background")
    frosted = read_key(theme, "transparent_background") or background
    accent = read_key(theme, "accent")
    if not (background and accent):
        return
    radii = read_key(theme, "corner_radii")
    dark = theme == "Dark"

    panel_fill = field(frosted, "base")
    if not BLUR:
        panel_fill = with_alpha(panel_fill, max(rgba(panel_fill)[1], UNBLURRED_ALPHA))
    text = field(background, "on")
    accent_base = field(accent, "base")
    accent_on = field(accent, "on")
    hover = field(re.search(r"component:\s*(\(.*?\))", frosted, re.S).group(1), "hover")
    border = with_alpha(text, 0.12 if dark else 0.16)
    dim_text = with_alpha(text, 0.6)

    r_panel = radius(radii, "radius_m", 8)
    # Concentric with the panel corner, so the gap stays even around it.
    r_item = min(max(r_panel - CONTENT, radius(radii, "radius_xs", 2)), HIGHLIGHT_Y)

    out = THEMES / f"cosmic-{theme.lower()}"
    out.mkdir(parents=True, exist_ok=True)
    panel, mask, panel_margin = panel_svgs(r_panel, panel_fill, border, 0.35 if dark else 0.18)
    highlight = pill_svg(r_item, accent_base)
    menu_highlight = pill_svg(r_item, hover)
    files = {
        "panel.svg": panel,
        "mask.svg": mask,
        "highlight.svg": highlight,
        "menu-highlight.svg": menu_highlight,
        "prev.svg": arrow_svg("M10 6 5.5 10 10 14Z", dim_text),
        "next.svg": arrow_svg("M6 6 10.5 10 6 14Z", dim_text),
        "arrow.svg": arrow_svg("M6 6 10.5 10 6 14Z", text),
        "radio.svg": svg(24, 24, f'<circle cx="12" cy="12" r="3.5" fill="{rgba(text)[0]}"/>'),
    }
    pad = SHADOW + CONTENT
    files["theme.conf"] = f"""# Generated by fcitx5-cosmic-theme from the COSMIC {theme.lower()} theme.
[Metadata]
Name=COSMIC {theme}
Version=1
Author=reverie
Description=Follows the COSMIC theme: frosted background, accent and corner radii
ScaleWithDPI=True

[InputPanel]
NormalColor={fcitx_color(text)}
HighlightCandidateColor={fcitx_color(accent_on)}
HighlightColor={fcitx_color(accent_on)}
HighlightBackgroundColor={fcitx_color(accent_base)}
EnableBlur={BLUR}
BlurMask=mask.svg
PageButtonAlignment=Last Candidate

[InputPanel/Background]
Image=panel.svg

[InputPanel/Background/Margin]
Left={panel_margin}
Right={panel_margin}
Top={panel_margin}
Bottom={panel_margin}

[InputPanel/BlurMargin]
Left={SHADOW}
Right={SHADOW}
Top={SHADOW}
Bottom={SHADOW}

[InputPanel/ShadowMargin]
Left={SHADOW}
Right={SHADOW}
Top={SHADOW}
Bottom={SHADOW}

[InputPanel/ContentMargin]
Left={pad}
Right={pad}
Top={pad}
Bottom={pad}

[InputPanel/TextMargin]
Left={HIGHLIGHT_X}
Right={HIGHLIGHT_X}
Top={HIGHLIGHT_Y}
Bottom={HIGHLIGHT_Y}

[InputPanel/Highlight]
Image=highlight.svg

[InputPanel/Highlight/Margin]
Left={HIGHLIGHT_X}
Right={HIGHLIGHT_X}
Top={HIGHLIGHT_Y}
Bottom={HIGHLIGHT_Y}

[InputPanel/PrevPage]
Image=prev.svg

[InputPanel/PrevPage/ClickMargin]
Left=4
Right=4
Top=4
Bottom=4

[InputPanel/NextPage]
Image=next.svg

[InputPanel/NextPage/ClickMargin]
Left=4
Right=4
Top=4
Bottom=4

[Menu]
NormalColor={fcitx_color(text)}
HighlightCandidateColor={fcitx_color(text)}
EnableBlur={BLUR}
BlurMask=mask.svg

[Menu/Background]
Image=panel.svg

[Menu/Background/Margin]
Left={panel_margin}
Right={panel_margin}
Top={panel_margin}
Bottom={panel_margin}

[Menu/BlurMargin]
Left={SHADOW}
Right={SHADOW}
Top={SHADOW}
Bottom={SHADOW}

[Menu/ShadowMargin]
Left={SHADOW}
Right={SHADOW}
Top={SHADOW}
Bottom={SHADOW}

[Menu/ContentMargin]
Left={pad}
Right={pad}
Top={pad}
Bottom={pad}

[Menu/Highlight]
Image=menu-highlight.svg

[Menu/Highlight/Margin]
Left={HIGHLIGHT_X}
Right={HIGHLIGHT_X}
Top={HIGHLIGHT_Y}
Bottom={HIGHLIGHT_Y}

[Menu/Separator]
Color={fcitx_color(border)}

[Menu/CheckBox]
Image=radio.svg

[Menu/SubMenu]
Image=arrow.svg

[Menu/TextMargin]
Left={HIGHLIGHT_X}
Right={HIGHLIGHT_X}
Top={HIGHLIGHT_Y}
Bottom={HIGHLIGHT_Y}
"""
    for name, content in files.items():
        path = out / name
        if not path.is_file() or path.read_text() != content:
            tmp = path.with_suffix(path.suffix + ".tmp")
            tmp.write_text(content)
            tmp.replace(path)


def main() -> None:
    for theme in ("Dark", "Light"):
        generate(theme)
    # This can run before Wayland is ready. Never start fcitx5 via D-Bus:
    # the desktop autostart entry will launch it with the display environment.
    subprocess.run(
        ["busctl", "--user", "--auto-start=no", "call", "org.fcitx.Fcitx5",
         "/controller", "org.fcitx.Fcitx.Controller1", "ReloadAddonConfig", "s", "classicui"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False,
    )


if __name__ == "__main__":
    main()
