local kbd_layout = os.getenv("XKB_DEFAULT_LAYOUT") or os.getenv("HYPRLAND_KB_LAYOUT") or "latam"

hl.config({
	general = {
		gaps_in = 1,
		gaps_out = 0,
		border_size = 0,
		layout = "dwindle",

		resize_on_border = true,
		extend_border_grab_area = 15,
		hover_icon_on_border = true,
	},

	decoration = {
		rounding = 0,
		active_opacity = 1.0,
		inactive_opacity = 1.0,

		blur = {
			enabled = true,
			size = 12,
			passes = 4,
			new_optimizations = true,
			popups = true,
			noise = 0.008,
			contrast = 1.05,
			brightness = 0.96,
			vibrancy = 0.28,
			vibrancy_darkness = 0.15,
		},
	},

	input = {
		kb_layout = kbd_layout,
		touchpad = {
			natural_scroll = true,
		},
	},

	misc = {
		disable_hyprland_logo = true,
	},
	dwindle = {
		preserve_split = true,
	},
})

-- ============================================================
-- APLICACIONES
-- ============================================================

hl.bind("SUPER + T", hl.dsp.exec_cmd("ghostty"))

hl.bind(
	"SUPER + SPACE",
	hl.dsp.exec_cmd("rofi -show drun -wayland-layer overlay")
)
hl.bind(
	"SUPER + SHIFT + SPACE",
	hl.dsp.exec_cmd("~/.local/bin/rofi-file-search")
)

hl.on("hyprland.start", function()
	hl.exec_cmd("cliphist wipe")
	hl.exec_cmd("~/.local/bin/set-wallpaper ~/Pictures/wallpaper/current")
	hl.exec_cmd("sh -c '[ -f ~/.local/state/dotfiles/theme/current ] || ~/.local/bin/theme-apply dark-oled'")
	hl.exec_cmd("~/.local/bin/waybar-session start")
	hl.exec_cmd("~/.local/bin/battery-notify")
	hl.exec_cmd("env LANG=C.UTF-8 LC_ALL=C.UTF-8 /usr/libexec/polkit-mate-authentication-agent-1")
	hl.exec_cmd("~/.local/bin/network-keyring-agent")
	hl.exec_cmd("quickshell -c default")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("~/.local/bin/screen-manager set-nightlight off")
end)

-- ============================================================
-- VENTANAS
-- ============================================================

hl.bind("ALT + F4", hl.dsp.window.close())
hl.bind("SUPER + F", hl.dsp.window.fullscreen())

-- ============================================================
-- WORKSPACES
-- ============================================================

hl.bind(
	"SUPER + ALT + LEFT",
	hl.dsp.focus({ workspace = "r-1" })
)

hl.bind(
	"SUPER + ALT + RIGHT",
	hl.dsp.focus({ workspace = "r+1" })
)

hl.bind(
	"SUPER + ALT + SHIFT + LEFT",
	hl.dsp.window.move({
		workspace = "r-1",
		follow = true,
	})
)

hl.bind(
	"SUPER + ALT + SHIFT + RIGHT",
	hl.dsp.window.move({
		workspace = "r+1",
		follow = true,
	})
)

for i = 1, 9 do
	local ws = tostring(i)
	hl.bind("SUPER + " .. ws, hl.dsp.focus({ workspace = ws }))
	hl.bind(
		"SUPER + SHIFT + " .. ws,
		hl.dsp.window.move({
			workspace = ws,
			follow = true,
		})
	)
end

-- ============================================================
-- NAVEGACIÓN Y MOVIMIENTO ENTRE VENTANAS
-- ============================================================

local directions = {
	LEFT = "l",
	RIGHT = "r",
	UP = "u",
	DOWN = "d",
}

for key, dir in pairs(directions) do
	hl.bind("SUPER + " .. key, hl.dsp.focus({ direction = dir }))
	hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end

-- ============================================================
-- ANIMACIONES
-- ============================================================

hl.curve(
	"smooth",
	{
		type = "bezier",
		points = {
			{ 0.16, 1.0 },
			{ 0.30, 1.0 },
		},
	}
)

hl.animation({
	leaf = "windows",
	enabled = true,
	speed = 3,
	bezier = "smooth",
	style = "popin 92%",
})

hl.animation({
	leaf = "windowsIn",
	enabled = true,
	speed = 3,
	bezier = "smooth",
	style = "popin 92%",
})

hl.animation({
	leaf = "windowsOut",
	enabled = true,
	speed = 2.5,
	bezier = "smooth",
    style = "popin 94%",
})

hl.animation({
	leaf = "windowsMove",
	enabled = true,
	speed = 2.8,
	bezier = "smooth",
})

hl.animation({
	leaf = "fade",
	enabled = true,
	speed = 2.5,
	bezier = "smooth",
})

hl.animation({
	leaf = "workspaces",
	enabled = true,
	speed = 2.4,
	bezier = "smooth",
	style = "slidefade 12%",
})

-- ============================================================
-- ESCRITORIO
-- ============================================================

hl.bind("SUPER + E", hl.dsp.exec_cmd("nautilus"))

hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume --limit 1.5 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ repeating = true }
)

hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume --limit 1.5 @DEFAULT_AUDIO_SINK@ 5%-"),
	{ repeating = true }
)

hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true }
)

hl.bind(
	"XF86AudioPlay",
	hl.dsp.exec_cmd("sh -c 'playerctl play-pause'")
)

hl.bind(
	"XF86AudioNext",
	hl.dsp.exec_cmd("sh -c 'playerctl next'")
)

hl.bind(
	"XF86AudioPrev",
	hl.dsp.exec_cmd("sh -c 'playerctl previous'")
)

hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("~/.local/bin/brightness-osd up"),
	{ repeating = true }
)

hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("~/.local/bin/brightness-osd down"),
	{ repeating = true }
)

local blurred_layers = { "waybar", "notifications", "quickshell" }
for _, ns in ipairs(blurred_layers) do
	hl.layer_rule({
		match = {
			namespace = ns,
		},
		blur = true,
		blur_popups = true,
		ignore_alpha = 0.15,
	})
end

-- ============================================================
-- ROFI
-- ============================================================

hl.curve(
	"rofiSmooth",
	{
		type = "bezier",
		points = {
			{ 0.16, 1.0 },
			{ 0.30, 1.0 },
		},
	}
)

hl.animation({
	leaf = "layers",
	enabled = true,
	speed = 2.2,
	bezier = "rofiSmooth",
	style = "popin 94%",
})

hl.layer_rule({
	match = {
		namespace = "rofi",
	},
	blur = true,
	blur_popups = true,
	ignore_alpha = 0.15,
	animation = "popin 94% rofiSmooth",
})

hl.bind(
	"PRINT",
	hl.dsp.exec_cmd("~/.local/bin/take-screenshot")
)

hl.bind(
	"SUPER + V",
	hl.dsp.exec_cmd("~/.local/bin/rofi-clipboard")
)

hl.bind(
	"SUPER + L",
	hl.dsp.exec_cmd("hyprlock")
)

hl.bind(
	"SUPER + N",
	hl.dsp.exec_cmd("~/.local/bin/screen-manager toggle-nightlight")
)

hl.bind(
	"SUPER + W",
	hl.dsp.exec_cmd("~/.local/bin/random-wallpaper")
)

hl.bind(
	"SUPER + SHIFT + W",
	hl.dsp.exec_cmd("~/.local/bin/wallpaper-picker")
)

hl.bind(
    "SUPER + P",
    hl.dsp.exec_cmd("~/.local/bin/rofi-project")
)

hl.bind(
    "SUPER + SHIFT + O",
    hl.dsp.exec_cmd("~/.local/bin/ocr-screen")
)

hl.bind(
    "SUPER + SHIFT + C",
    hl.dsp.exec_cmd("~/.local/bin/color-picker")
)

hl.bind("SUPER + G", function()
	local window = hl.get_active_window()

	if window == nil then
		return
	end

	if window.floating then
		hl.dispatch(hl.dsp.window.float({ action = "unset" }))
	else
		hl.dispatch(hl.dsp.window.float({ action = "set" }))
		hl.dispatch(hl.dsp.window.resize({
			x = 1000,
			y = 650,
		}))
		hl.dispatch(hl.dsp.window.center())
	end
end)

hl.window_rule({
	match = {
		content = "game",
		fullscreen = true,
	},
	confine_pointer = true,
})
hl.window_rule({
	match = {
		class = "^cs2$",
	},
	confine_pointer = true,
})

local floating_classes = {
	"^polkit-mate-authentication-agent-1$",
	"^pavucontrol$",
	"^org\\.pulseaudio\\.pavucontrol$",
	"^nm-connection-editor$",
	"^blueman-manager$",
	"^xdg-desktop-portal-gtk$",
}

for _, cls in ipairs(floating_classes) do
	hl.window_rule({
		match = {
			class = cls,
		},
		float = true,
		center = true,
	})
end

local floating_titles = {
	"^(Open File|Select a File|Choose wallpaper|Open Folder|Save As|Library|File Upload).*$",
	"^(Abrir archivo|Guardar como|Seleccionar archivo|Abrir carpeta).*$",
}

for _, t in ipairs(floating_titles) do
	hl.window_rule({
		match = {
			title = t,
		},
		float = true,
		center = true,
	})
end

hl.window_rule({
	match = {
		title = "^(Picture-in-Picture|Picture in picture)$",
	},
	float = true,
	pin = true,
})

hl.window_rule({
	match = {
		float = true,
	},
	rounding = 10,
})

-- Mouse bindings para manipular ventanas flotantes libremente
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.window_rule({
    match = { class = "^xdg-desktop-portal-gtk$" },
    size = "900 600",
})

hl.bind("SUPER + SHIFT + T", hl.dsp.exec_cmd("~/.local/bin/toggle-scratchpad"))

hl.window_rule({
    match = { class = "^ghostty-scratchpad$" },
    float = true,
    size = "1000 650",
    center = true,
    workspace = "special:scratchpad",
})

hl.window_rule({
    match = { class = "^imv$" },
    animation = "none",
    float = true,
    center = true,
})

-- Display & Presentation controls
hl.bind("SUPER + D", hl.dsp.exec_cmd("~/.local/bin/rofi-display"))
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd("hyprctl dispatch movewindow mon:+1"))
hl.bind("SUPER + CTRL + M", hl.dsp.exec_cmd("hyprctl dispatch movecurrentworkspacetomonitor +1"))

-- Theme selector
hl.bind("SUPER + C", hl.dsp.exec_cmd("~/.local/bin/rofi-theme"))

-- Keybinds cheat sheet
hl.bind("SUPER + K", hl.dsp.exec_cmd("~/.local/bin/keybinds-popup"))
