#define HEX_COLOR(hex)				\
	{ .red   = ((hex >> 24) & 0xff) * 257,	\
	  .green = ((hex >> 16) & 0xff) * 257,	\
	  .blue  = ((hex >> 8) & 0xff) * 257,	\
	  .alpha = (hex & 0xff) * 257 }

static bool ipc = false;
static bool hidden = false;
static bool bottom = false;
static bool hide_vacant = false;
static uint32_t vertical_padding = 4;
static bool status_commands = true;
static bool center_title = true;
static bool custom_title = false;
static bool active_color_title = true;
static uint32_t buffer_scale = 1;
static char *fontstr = "JetBrainsMono Nerd Font:size=12";
static char *tags_names[] = { "1", "2", "3", "4", "5", "6", "7", "8", "9" };

static pixman_color_t active_fg_color = HEX_COLOR(0xebdbb2ff);
static pixman_color_t active_bg_color = HEX_COLOR(0x3c3836ff);
static pixman_color_t occupied_fg_color = HEX_COLOR(0xebdbb2ff);
static pixman_color_t occupied_bg_color = HEX_COLOR(0x282828ff);
static pixman_color_t inactive_fg_color = HEX_COLOR(0xa89984ff);
static pixman_color_t inactive_bg_color = HEX_COLOR(0x282828ff);
static pixman_color_t urgent_fg_color = HEX_COLOR(0x282828ff);
static pixman_color_t urgent_bg_color = HEX_COLOR(0xfb4934ff);
static pixman_color_t middle_bg_color = HEX_COLOR(0x282828ff);
static pixman_color_t middle_bg_color_selected = HEX_COLOR(0x3c3836ff);
