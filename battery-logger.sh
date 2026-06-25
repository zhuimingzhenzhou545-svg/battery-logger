#!/system/bin/sh
# Battery Logger - 电量变化记录脚本
# 格式：电量n%，n时n分n秒，耗时n时n分n秒

LOG_DIR="/data/adb/battery-logger"
LOG_FILE="$LOG_DIR/battery.log"
STATE_FILE="$LOG_DIR/.last_state"

# 创建目录
mkdir -p "$LOG_DIR"

# 写入日志头（仅文件不存在或为空时）
if [ ! -s "$LOG_FILE" ]; then
  echo "========== Battery Logger Started ==========" >> "$LOG_FILE"
  echo "开机时间: $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"
  echo "============================================" >> "$LOG_FILE"
fi

# 读取上次记录的电量和时间
last_level=""
last_epoch=""
if [ -f "$STATE_FILE" ]; then
  last_level=$(sed -n '1p' "$STATE_FILE")
  last_epoch=$(sed -n '2p' "$STATE_FILE")
fi

# 格式化耗时：秒 -> X时X分X秒
format_duration() {
  local secs=$1
  local h=$((secs / 3600))
  local m=$(((secs % 3600) / 60))
  local s=$((secs % 60))

  local result=""
  if [ "$h" -gt 0 ]; then
    result="${h}时"
  fi
  if [ "$m" -gt 0 ]; then
    result="${result}${m}分"
  fi
  result="${result}${s}秒"

  echo "$result"
}

# 主循环：每 30 秒检测一次电量
while true; do
  # 获取当前电量（兼容不同 Android 版本）
  current_level=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)
  if [ -z "$current_level" ]; then
    current_level=$(dumpsys battery 2>/dev/null | grep 'level:' | awk '{print $2}')
  fi

  # 获取当前时间
  current_time=$(date '+%-H时%-M分%-S秒')
  current_epoch=$(date +%s)

  # 电量变化时记录
  if [ -n "$current_level" ] && [ "$current_level" != "$last_level" ]; then
    if [ -n "$last_level" ] && [ -n "$last_epoch" ]; then
      # 计算耗时
      duration=$((current_epoch - last_epoch))
      duration_str=$(format_duration "$duration")
      echo "电量${current_level}%，${current_time}，耗时${duration_str}" >> "$LOG_FILE"
    else
      # 首次记录（无上次数据）
      echo "电量${current_level}%，${current_time}" >> "$LOG_FILE"
    fi

    # 更新状态
    last_level="$current_level"
    last_epoch="$current_epoch"
    echo "$last_level" > "$STATE_FILE"
    echo "$last_epoch" >> "$STATE_FILE"
  fi

  sleep 30
done
