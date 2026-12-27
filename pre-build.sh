#!/usr/bin/env bash

# set -e
### Отключение log wireguard debug
# sed -i 's/func_enable_kernel_param "CONFIG_WIREGUARD_DEBUG"/func_disable_kernel_param # "CONFIG_WIREGUARD_DEBUG"/' padavan-ng/trunk/build_firmware.sh

### Change building server timezone 
# ln -snf /usr/share/zoneinfo/Europe/Astrakhan /etc/localtime
# apt update
# DEBIAN_FRONTEND=noninteractive apt install tzdata -y

### Wi-Fi Country Code
# sed -i 's/UA/RU/g' padavan-ng/trunk/user/shared/defaults.h

### NTP servers
# sed -i 's/pool.ntp.org/ru.pool.ntp.org/' padavan-ng/trunk/user/shared/defaults.h
# sed -i 's/time.in.ua/time.nist.gov/' padavan-ng/trunk/user/shared/defaults.h

### Настройка BusyBox (включение netcat)
# busybox_cfg="padavan-ng/trunk/configs/boards/busybox.config"

# if [[ -f "$busybox_cfg" ]]; then
#   busybox_enable() {
#     sed -i "s/# $1 is not set/1=y/" "$busybox_cfg"
#   }
# 
#   busybox_enable CONFIG_NC
#   busybox_enable CONFIG_NC_EXTRA
#   busybox_enable CONFIG_NC_110_COMPAT
# 
#   if ! grep -q "^CONFIG_NETCAT=y" "$busybox_cfg"; then
#     echo "CONFIG_NETCAT=y" >> "$busybox_cfg"
#   fi
# else
#   echo "Внимание: файл $busybox_cfg не найден!"
# fi

KERNEL_CFG="padavan-ng/trunk/configs/boards/XIAOMI/MI-MINI/kernel-3.4.x.config"

if [[ ! -f "$KERNEL_CFG" ]]; then
    echo "❌ Error: Kernel config file not found: $KERNEL_CFG"
    exit 1
fi

echo "🔧 Setting NFQUEUE options in $KERNEL_CFG..."

OPTIONS=(
    "CONFIG_NETFILTER_NETLINK"
    "CONFIG_NETFILTER_NETLINK_QUEUE"
    "CONFIG_NETFILTER_XT_TARGET_NFQUEUE"
    "CONFIG_NETFILTER_XT_MATCH_MULTIPORT"
)

for opt in "${OPTIONS[@]}"; do
    # If the option is present in any form (enabled, as a module or commented out) - replace it with =y
    if grep -qE "^(# )?${opt}(=| is not set)" "$KERNEL_CFG"; then
        sed -i -E "s|^(# )?${opt}(=.*\| is not set)|${opt}=y|" "$KERNEL_CFG"
    else
        # If the line wasn't in the config at all, append it to the end.
        echo "${opt}=y" >> "$KERNEL_CFG"
    fi

    # Checking the result
    if grep -q "^${opt}=y$" "$KERNEL_CFG"; then
        echo "✅ Success: ${opt}=y"
    else
        echo "❌ Installation error ${opt}=y"
        exit 1
    fi
done

