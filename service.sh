#!/system/bin/sh
# Battery Logger - 开机后启动电量记录脚本
# service.sh 在系统启动完成后由 Magisk 执行

MODDIR=${0%/*}

# 等待系统完全启动
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  sleep 3
done

# 再等 10 秒让系统稳定
sleep 10

# 后台启动电量记录脚本
sh "$MODDIR/battery-logger.sh" &
