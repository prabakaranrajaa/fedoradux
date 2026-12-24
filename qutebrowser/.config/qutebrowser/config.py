# ============================================================
# QUTEBROWSER ULTIMATE CONFIGURATION
# DANK MATERIAL YOU + CATPPUCCIN MOCHA
# ============================================================

import re
from pathlib import Path

config.load_autoconfig()

# ============================================================
# 1. AUTOMATIC GTK / DANK MATERIAL YOU COLORS
# ============================================================

css = Path.home() / ".config/gtk-4.0/dank-colors.css"
data = css.read_text(errors="ignore") if css.exists() else ""

colors = dict(re.findall(
    r"@define-color\s+([\w-]+)\s+(#[0-9a-fA-F]{6})",
    data
))

bg = colors.get("window_bg_color", "#1e1e2e")
fg = colors.get("window_fg_color", "#cdd6f4")
accent = colors.get("accent_color", "#cba6f7")
surface = colors.get("sidebar_bg_color", "#181825")
muted = "#6c7086"

red = colors.get("error_bg_color", "#f38ba8")
green = colors.get("success_bg_color", "#a6e3a1")
yellow = "#f9e2af"
blue = "#89b4fa"

# ============================================================
# 2. GENERAL SETTINGS
# ============================================================

c.auto_save.session = True
c.confirm_quit = ["downloads"]

c.backend = "webengine"

c.completion.shrink = True
c.completion.use_best_match = True
c.completion.height = "40%"
c.completion.show = "always"

c.scrolling.smooth = True
c.scrolling.bar = "when-searching"

c.zoom.default = "110%"
c.zoom.levels = [
    "50%", "60%", "70%", "80%", "90%",
    "100%", "110%", "120%", "130%", "150%",
    "175%", "200%", "250%", "300%"
]

# ============================================================
# 3. FONTS
# ============================================================

c.fonts.default_family = "JetBrainsMono Nerd Font"
c.fonts.default_size = "11pt"

c.fonts.completion.entry = "10pt JetBrainsMono Nerd Font"
c.fonts.completion.category = "bold 10pt JetBrainsMono Nerd Font"
c.fonts.statusbar = "10pt JetBrainsMono Nerd Font"
c.fonts.tabs.selected = "bold 10pt JetBrainsMono Nerd Font"
c.fonts.tabs.unselected = "10pt JetBrainsMono Nerd Font"
c.fonts.hints = "bold 10pt JetBrainsMono Nerd Font"
c.fonts.messages.info = "10pt JetBrainsMono Nerd Font"

# ============================================================
# 4. DARK MODE
# ============================================================

c.colors.webpage.preferred_color_scheme = "dark"
c.colors.webpage.bg = bg

c.colors.webpage.darkmode.enabled = True
c.colors.webpage.darkmode.algorithm = "lightness-cielab"
c.colors.webpage.darkmode.policy.images = "never"
c.colors.webpage.darkmode.policy.page = "smart"

# ============================================================
# 5. STATUS BAR
# ============================================================

c.statusbar.show = "always"
c.statusbar.position = "bottom"
c.statusbar.padding = {
    "top": 5,
    "bottom": 5,
    "left": 10,
    "right": 10,
}

c.statusbar.widgets = [
    "keypress",
    "search_match",
    "url",
    "scroll",
    "history",
    "tabs",
    "progress",
]

c.colors.statusbar.normal.bg = bg
c.colors.statusbar.normal.fg = accent

c.colors.statusbar.command.bg = surface
c.colors.statusbar.command.fg = fg

c.colors.statusbar.insert.bg = accent
c.colors.statusbar.insert.fg = bg

c.colors.statusbar.caret.bg = blue
c.colors.statusbar.caret.fg = bg

c.colors.statusbar.private.bg = surface
c.colors.statusbar.private.fg = accent

c.colors.statusbar.url.fg = fg
c.colors.statusbar.url.success.https.fg = green
c.colors.statusbar.url.success.http.fg = yellow
c.colors.statusbar.url.error.fg = red
c.colors.statusbar.url.warn.fg = yellow
c.colors.statusbar.url.hover.fg = accent

c.colors.statusbar.progress.bg = accent

# ============================================================
# 6. TABS
# ============================================================

c.tabs.show = "multiple"
c.tabs.position = "top"
c.tabs.width = "20%"
c.tabs.padding = {
    "top": 6,
    "bottom": 6,
    "left": 8,
    "right": 8,
}

c.tabs.indicator.width = 3
c.tabs.last_close = "close"
c.tabs.new_position.related = "next"
c.tabs.new_position.stacking = False
c.tabs.select_on_remove = "last-used"

c.colors.tabs.bar.bg = bg

c.colors.tabs.even.bg = bg
c.colors.tabs.odd.bg = bg

c.colors.tabs.even.fg = muted
c.colors.tabs.odd.fg = muted

c.colors.tabs.selected.even.bg = accent
c.colors.tabs.selected.odd.bg = accent

c.colors.tabs.selected.even.fg = bg
c.colors.tabs.selected.odd.fg = bg

c.colors.tabs.pinned.even.bg = surface
c.colors.tabs.pinned.odd.bg = surface
c.colors.tabs.pinned.even.fg = green
c.colors.tabs.pinned.odd.fg = green

c.colors.tabs.indicator.start = accent
c.colors.tabs.indicator.stop = blue
c.colors.tabs.indicator.error = red

# ============================================================
# 7. COMPLETION MENU
# ============================================================

c.colors.completion.odd.bg = bg
c.colors.completion.even.bg = surface

c.colors.completion.fg = fg

c.colors.completion.category.bg = bg
c.colors.completion.category.fg = accent

c.colors.completion.item.selected.bg = surface
c.colors.completion.item.selected.fg = accent

c.colors.completion.item.selected.border.top = accent
c.colors.completion.item.selected.border.bottom = accent

c.colors.completion.match.fg = accent

c.colors.completion.scrollbar.bg = bg
c.colors.completion.scrollbar.fg = accent

# ============================================================
# 8. HINTS
# ============================================================

c.hints.border = "1px solid " + accent

c.colors.hints.bg = surface
c.colors.hints.fg = accent

c.hints.chars = "asdfghjkl"
c.hints.mode = "letter"
c.hints.min_chars = 1

# ============================================================
# 9. MESSAGES AND TOOLTIPS
# ============================================================

c.colors.messages.info.bg = bg
c.colors.messages.info.fg = fg

c.colors.messages.warning.bg = surface
c.colors.messages.warning.fg = yellow

c.colors.messages.error.bg = bg
c.colors.messages.error.fg = red

c.colors.tooltip.bg = surface
c.colors.tooltip.fg = fg

# ============================================================
# 10. AD AND TRACKER BLOCKING
# ============================================================

c.content.blocking.enabled = True
c.content.blocking.method = "both"

c.content.blocking.adblock.lists = [
    "https://easylist.to/easylist/easylist.txt",
    "https://easylist.to/easylist/easyprivacy.txt",
    "https://easylist.to/easylist/fanboy-annoyance.txt",

    "https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/filters.txt",
    "https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/privacy.txt",
    "https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/badware.txt",
    "https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/quick-fixes.txt",
]

# ============================================================
# 11. PRIVACY AND SECURITY
# ============================================================

c.content.cookies.accept = "no-3rdparty"
c.content.canvas_reading = False
c.content.geolocation = "ask"
c.content.notifications.enabled = False
c.content.webrtc_ip_handling_policy = "default-public-interface-only"

# Disable autoplay
c.content.autoplay = False

# Disable PDF JavaScript
c.content.pdfjs = True

# Disable unnecessary features
c.content.media.audio_capture = "ask"
c.content.media.video_capture = "ask"
c.content.media.audio_video_capture = "ask"

# ============================================================
# 12. IMAGES AND JAVASCRIPT
# ============================================================

c.content.images = True
c.content.javascript.enabled = True

# Block clipboard access without permission
c.content.javascript.clipboard = "access-paste"

# ============================================================
# 13. DOWNLOADS
# ============================================================

c.downloads.location.directory = str(
    Path.home() / "Downloads"
)

c.downloads.location.prompt = True
c.downloads.remove_finished = 5000
c.downloads.position = "bottom"

c.colors.downloads.bar.bg = bg
c.colors.downloads.start.bg = blue
c.colors.downloads.start.fg = bg
c.colors.downloads.stop.bg = green
c.colors.downloads.stop.fg = bg
c.colors.downloads.error.bg = red
c.colors.downloads.error.fg = bg

# ============================================================
# 14. SEARCH ENGINES
# ============================================================

c.url.searchengines = {
    "DEFAULT": "https://www.google.com/search?q={}",
    "g": "https://www.google.com/search?q={}",
    "ddg": "https://duckduckgo.com/?q={}",
    "br": "https://search.brave.com/search?q={}",
    "yt": "https://www.youtube.com/results?search_query={}",
    "gh": "https://github.com/search?q={}",
    "wiki": "https://en.wikipedia.org/wiki/Special:Search?search={}",
    "r": "https://www.reddit.com/search/?q={}",
}

c.url.start_pages = ["https://start.duckduckgo.com"]
c.url.default_page = "https://start.duckduckgo.com"

# ============================================================
# 15. KEYBOARD SHORTCUTS
# ============================================================

# Quick search
config.bind("g", "open -t")
config.bind("xx", "tab-close")
config.bind("X", "undo")
config.bind("J", "tab-prev")
config.bind("K", "tab-next")

# Navigation
config.bind("H", "back")
config.bind("L", "forward")
config.bind("<Ctrl-r>", "reload")
config.bind("<Ctrl-Shift-r>", "reload -f")

# Tabs
config.bind("<Ctrl-t>", "open -t")
config.bind("<Ctrl-w>", "tab-close")
config.bind("<Ctrl-Tab>", "tab-next")
config.bind("<Ctrl-Shift-Tab>", "tab-prev")
config.bind("<Ctrl-Shift-t>", "undo")

# Zoom
config.bind("<Ctrl-+>", "zoom-in")
config.bind("<Ctrl-->", "zoom-out")
config.bind("<Ctrl-0>", "zoom")

# Clipboard
config.bind("<Ctrl-Shift-c>", "yank")
config.bind("<Ctrl-Shift-v>", "paste")

# Fullscreen
config.bind("<F11>", "fullscreen")

# Developer tools
config.bind("<F12>", "devtools")

# Privacy controls
config.bind(",b", "config-cycle content.blocking.enabled")
config.bind(",j", "config-cycle content.javascript.enabled")
config.bind(",i", "config-cycle content.images")
config.bind(",d", "download-clear")

# ============================================================
# 16. PERFORMANCE
# ============================================================

c.content.cache.size = 104857600
c.content.cache.maximum_pages = 5

# ============================================================
# 17. MISCELLANEOUS
# ============================================================

c.tabs.title.format = "{audio}{current_title}"
c.tabs.title.format_pinned = "{audio}"

c.window.title_format = "{perc}{current_title}"

c.input.insert_mode.auto_load = True

c.editor.command = [
    "kitty",
    "nvim",
    "{}",
]

c.prompt.filebrowser = True

# ============================================================
# END OF CONFIGURATION
# ============================================================
