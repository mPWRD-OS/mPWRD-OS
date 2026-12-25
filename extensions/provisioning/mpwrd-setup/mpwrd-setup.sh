# Unattended first boot from mpwrd-setup.txt on the boot partition.
# The settings are listed in mpwrd-setup.example.txt.

function post_family_tweaks__install_mpwrd_setup() {
	display_alert "Extension: ${EXTENSION}" "Installing mpwrd-setup" "info"
	run_host_command_logged install -D -m 755 "${EXTENSION_DIR}/mpwrd-setup" "${SDCARD}/usr/lib/mpwrd/mpwrd-setup"
	run_host_command_logged install -D -m 644 "${EXTENSION_DIR}/mpwrd-setup.service" "${SDCARD}/etc/systemd/system/mpwrd-setup.service"
	chroot_sdcard systemctl enable mpwrd-setup.service
}

# The example goes on the partition a computer can open. Boards without one get no example.
function pre_umount_final_image__910_mpwrd_setup_example() {
	local boot_dir
	for boot_dir in /boot/firmware /boot/efi; do
		mountpoint -q "${MOUNT}${boot_dir}" || continue
		run_host_command_logged cp "${EXTENSION_DIR}/mpwrd-setup.example.txt" "${MOUNT}${boot_dir}/"
	done
}
