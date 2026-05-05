#!/bin/sh

set -eu

VENDOR_ID="${1:-5345}"
PRODUCT_ID="${2:-1234}"
DRIVER_NAME="${3:-usb_serial_simple}"

if [ "$(id -u)" -ne 0 ]; then
    echo "Run as root so the script can write to /sys/bus/usb/drivers/$DRIVER_NAME/unbind." >&2
    exit 1
fi

found=0

for interface_dir in /sys/bus/usb/devices/*:*; do
    [ -e "$interface_dir" ] || continue
    [ -r "$interface_dir/../idVendor" ] || continue
    [ -r "$interface_dir/../idProduct" ] || continue

    vendor_id=$(cat "$interface_dir/../idVendor")
    product_id=$(cat "$interface_dir/../idProduct")

    [ "$vendor_id" = "$VENDOR_ID" ] || continue
    [ "$product_id" = "$PRODUCT_ID" ] || continue

    driver_path=$(readlink "$interface_dir/driver" 2>/dev/null || true)
    [ -n "$driver_path" ] || continue

    current_driver=${driver_path##*/}
    [ "$current_driver" = "$DRIVER_NAME" ] || continue

    interface_name=${interface_dir##*/}
    printf '%s' "$interface_name" > "/sys/bus/usb/drivers/$DRIVER_NAME/unbind"
    echo "Unbound $DRIVER_NAME from $interface_name"
    found=1
done

if [ "$found" -eq 0 ]; then
    echo "No $DRIVER_NAME binding found for ${VENDOR_ID}:${PRODUCT_ID}."
fi
