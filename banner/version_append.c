
/* ==== FullMoon Kernel banner (appended to init/version.c by build/build.sh) ==== */
#include <linux/init.h>
#include <linux/fs.h>
#include <linux/proc_fs.h>
#include <linux/seq_file.h>
#include <linux/kernel.h>
#include <linux/kconfig.h>

#ifndef FULLMOON_PROFILE
#define FULLMOON_PROFILE "custom"
#endif

/*
 * The near side of the Moon, sampled from NASA's CGI Moon Kit.
 * One entry per line: a single printk() record is cut at about 1000 characters.
 */
static const char * const fullmoon_art[] = {
	"",
	"          @#*##@@##@@",
	"       -=+==-==++++=+#**",
	"     :.:--...::==+====+**#      " "FullMoon Kernel",
	"    ..-:::..::-==..:.-*#***     " "---------------",
	"   ...::.----:-=-:.:..--*+:=",
	"  *...:=:=++-::=--=:....:+=+*   " "device  : Samsung Galaxy Tab A7 Lite (SM-T220)",
	"  *:....:-----==*#*+-.---..=+   " "kernel  : " UTS_RELEASE,
	"  *+:...:::--=++*#*@#++++:-++   " "profile : " FULLMOON_PROFILE,
	"   **==::-=::-++****##==+=++    " "build   : " UTS_VERSION,
	"    @**-:=-=-=#@######**@@#",
	"     **++++#@@@@@@@##*####      " "the moon is a harsh mistress",
	"       ****#@@@@@###@##+",
	"          @@@@@@@@@@@",
	"",
};

static void fullmoon_feature(struct seq_file *m, const char *name, const char *state)
{
	seq_printf(m, "    %-10s : %s\n", name, state);
}

static int fullmoon_show(struct seq_file *m, void *v)
{
	int i;

	for (i = 0; i < ARRAY_SIZE(fullmoon_art); i++)
		seq_printf(m, "%s\n", fullmoon_art[i]);

	seq_puts(m, "  features (full list: /proc/config.gz)\n");
	fullmoon_feature(m, "wireguard", IS_ENABLED(CONFIG_WIREGUARD) ? "in-kernel" : "-");
	fullmoon_feature(m, "mac80211", IS_ENABLED(CONFIG_MAC80211) ? "yes" : "-");
	fullmoon_feature(m, "wext", IS_ENABLED(CONFIG_CFG80211_WEXT) ? "yes" : "-");
	fullmoon_feature(m, "usb host", IS_ENABLED(CONFIG_USB_XHCI_HCD) ? "xhci" : "-");
	fullmoon_feature(m, "hid gadget", IS_ENABLED(CONFIG_USB_CONFIGFS_F_HID) ? "yes" : "-");
	fullmoon_feature(m, "rtl8812au", IS_ENABLED(CONFIG_88XXAU) ? "yes" : "-");
	fullmoon_feature(m, "ath9k-htc", IS_ENABLED(CONFIG_ATH9K_HTC) ? "yes" : "-");
	fullmoon_feature(m, "rt2800usb", IS_ENABLED(CONFIG_RT2800USB) ? "yes" : "-");
	fullmoon_feature(m, "mt76 usb", IS_ENABLED(CONFIG_MT76_USB) ? "yes" : "-");
	fullmoon_feature(m, "ksm", IS_ENABLED(CONFIG_KSM) ? "yes" : "-");
	fullmoon_feature(m, "psi", IS_ENABLED(CONFIG_PSI) ? "yes" : "-");
	fullmoon_feature(m, "zswap", IS_ENABLED(CONFIG_ZSWAP) ? "yes" : "-");
	fullmoon_feature(m, "bpf jit", IS_ENABLED(CONFIG_BPF_JIT_ALWAYS_ON) ? "always-on" :
			 IS_ENABLED(CONFIG_BPF_JIT) ? "yes" : "-");
	fullmoon_feature(m, "pstore ram", IS_ENABLED(CONFIG_PSTORE_RAM) ? "armed" : "-");
	return 0;
}

static int fullmoon_open(struct inode *inode, struct file *file)
{
	return single_open(file, fullmoon_show, NULL);
}

static const struct file_operations fullmoon_fops = {
	.open    = fullmoon_open,
	.read    = seq_read,
	.llseek  = seq_lseek,
	.release = single_release,
};

static int __init fullmoon_banner_init(void)
{
	int i;

	for (i = 0; i < ARRAY_SIZE(fullmoon_art); i++)
		printk(KERN_INFO "%s\n", fullmoon_art[i]);
	proc_create("fullmoon", 0444, NULL, &fullmoon_fops);
	return 0;
}
late_initcall(fullmoon_banner_init);
/* ==== end FullMoon banner ==== */
