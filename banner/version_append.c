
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

static const char fullmoon_art[] =
"\n"
"                _.-\"\"\"-._                FullMoon Kernel\n"
"              .'         '.              ----------------\n"
"             /   0x46 0x55  \\             device : Galaxy Tab A7 Lite\n"
"            |   0x4C 0x4C     |                     SM-T220 / gta7litewifi\n"
"            |   0x4D 0x4F     |            kernel : " UTS_RELEASE "\n"
"            |   0x4F 0x4E     |            profil : " FULLMOON_PROFILE "\n"
"             \\   F U L L    /             build  : " UTS_VERSION "\n"
"              '. M O O N  .'\n"
"                '-._____.-'              \"the moon is a harsh mistress\"\n"
"\n";

static int fullmoon_show(struct seq_file *m, void *v)
{
	seq_puts(m, fullmoon_art);
	seq_puts(m, "features  (full set: /proc/config.gz)\n");
	seq_printf(m, "  wireguard  : %s\n", IS_ENABLED(CONFIG_WIREGUARD) ? "in-kernel" : "-");
	seq_printf(m, "  mac80211   : %s\n", IS_ENABLED(CONFIG_MAC80211) ? "yes" : "-");
	seq_printf(m, "  wext       : %s\n", IS_ENABLED(CONFIG_CFG80211_WEXT) ? "yes" : "-");
	seq_printf(m, "  usb host   : %s\n", IS_ENABLED(CONFIG_USB_XHCI_HCD) ? "xhci" : "-");
	seq_printf(m, "  hid gadget : %s\n", IS_ENABLED(CONFIG_USB_CONFIGFS_F_HID) ? "yes" : "-");
	seq_printf(m, "  rtl8812au  : %s\n", IS_ENABLED(CONFIG_88XXAU) ? "yes" : "-");
	seq_printf(m, "  ath9k-htc  : %s\n", IS_ENABLED(CONFIG_ATH9K_HTC) ? "yes" : "-");
	seq_printf(m, "  rt2800usb  : %s\n", IS_ENABLED(CONFIG_RT2800USB) ? "yes" : "-");
	seq_printf(m, "  mt76 usb   : %s\n", IS_ENABLED(CONFIG_MT76_USB) ? "yes" : "-");
	seq_printf(m, "  ksm        : %s\n", IS_ENABLED(CONFIG_KSM) ? "yes" : "-");
	seq_printf(m, "  psi        : %s\n", IS_ENABLED(CONFIG_PSI) ? "yes" : "-");
	seq_printf(m, "  zswap      : %s\n", IS_ENABLED(CONFIG_ZSWAP) ? "yes" : "-");
	seq_printf(m, "  bpf jit    : %s\n",
		   IS_ENABLED(CONFIG_BPF_JIT_ALWAYS_ON) ? "always-on" :
		   IS_ENABLED(CONFIG_BPF_JIT) ? "yes" : "-");
	seq_printf(m, "  pstore ram : %s\n", IS_ENABLED(CONFIG_PSTORE_RAM) ? "armed" : "-");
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
	printk(KERN_INFO "%s", fullmoon_art);
	proc_create("fullmoon", 0444, NULL, &fullmoon_fops);
	return 0;
}
late_initcall(fullmoon_banner_init);
/* ==== end FullMoon banner ==== */
