IP="${TABLET_CAM_IP:-}"
SERIAL="${TABLET_CAM_SERIAL:-}"
FACING="${TABLET_CAM_FACING:-}"
RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp}"
PID_FILE="$RUNTIME_DIR/tablet-cam.pid"
LOG_FILE="$RUNTIME_DIR/tablet-cam.log"
NOTIFY_ID=9840

notify() {
  notify-send -a "Tablet Camera" -r "$NOTIFY_ID" -i camera-web "tablet camera" "$1"
}

find_sink() {
  if [ -n "${TABLET_CAM_SINK:-}" ]; then
    printf '%s\n' "$TABLET_CAM_SINK"
    return 0
  fi

  local dev
  for dev in /sys/devices/virtual/video4linux/video*; do
    if [ -e "$dev" ]; then
      printf '/dev/%s\n' "$(basename "$dev")"
      return 0
    fi
  done
  return 1
}

resolve_usb() {
  local devices
  devices=$(adb devices -l 2>/dev/null || true)

  local serial
  serial=$(printf '%s\n' "$devices" | awk -v target="$SERIAL" '
    $0 ~ /(^|[[:space:]])usb:/ && $2 == "device" && (target == "" || $1 == target) {
      print $1
      exit
    }
  ')
  if [ -n "$serial" ]; then
    printf '%s\n' "$serial"
    return 0
  fi

  local unauth
  unauth=$(printf '%s\n' "$devices" | awk -v target="$SERIAL" '
    $0 ~ /(^|[[:space:]])usb:/ && $2 == "unauthorized" && (target == "" || $1 == target) {
      print $1
      exit
    }
  ')
  if [ -n "$unauth" ]; then
    return 2
  fi

  return 1
}

resolve_wifi() {
  if ! command -v avahi-browse >/dev/null 2>&1; then
    return 0
  fi

  avahi-browse -rtp _adb-tls-connect._tcp 2>/dev/null | awk -F';' -v ip="$IP" '
    $1 == "=" && $3 == "IPv4" && (ip == "" || $8 == ip) {
      print $8 ":" $9
      exit
    }
  ' || true
}

get_pid() {
  if [ -r "$PID_FILE" ]; then
    local pid
    pid=$(cat "$PID_FILE" 2>/dev/null || true)
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
      if ps -p "$pid" -o args= 2>/dev/null | grep -q "scrcpy"; then
        printf '%s\n' "$pid"
        return 0
      fi
    fi
    rm -f "$PID_FILE"
  fi
  return 1
}

stop_cam() {
  local pid
  if pid=$(get_pid); then
    kill "$pid" 2>/dev/null || true
    for _ in 1 2 3 4 5; do
      kill -0 "$pid" 2>/dev/null || break
      sleep 0.2
    done
    kill -9 "$pid" 2>/dev/null || true
    rm -f "$PID_FILE"
    notify "stopped"
  else
    notify "not running"
  fi
}

start_cam() {
  if get_pid >/dev/null; then
    notify "already running"
    return 0
  fi

  local sink
  if ! sink=$(find_sink) || [ ! -e "$sink" ]; then
    notify "no virtual camera device found"
    return 1
  fi

  local target=""
  local transport=""
  local usb_rc=0

  target=$(resolve_usb) || usb_rc=$?
  if [ "$usb_rc" -eq 0 ] && [ -n "$target" ]; then
    transport="usb"
  elif [ "$usb_rc" -eq 2 ]; then
    notify "usb device unauthorized (accept prompt on tablet)"
    return 1
  else
    target=$(resolve_wifi)
    if [ -z "$target" ]; then
      if [ -n "$IP" ]; then
        notify "no usb device or wireless debugging at $IP"
      else
        notify "no usb or wireless debugging device found"
      fi
      return 1
    fi

    adb connect "$target" >/dev/null 2>&1 || true
    if ! adb -s "$target" get-state >/dev/null 2>&1; then
      notify "failed to connect adb at $target"
      return 1
    fi
    transport="wifi"
  fi

  local scrcpy_args=(
    -s "$target"
    --video-source=camera
    --no-window
    --v4l2-sink="$sink"
  )
  if [ -n "$FACING" ]; then
    scrcpy_args+=(--camera-facing="$FACING")
  fi

  setsid scrcpy "${scrcpy_args[@]}" </dev/null >"$LOG_FILE" 2>&1 &
  local pid
  pid=$!

  sleep 1
  if ! kill -0 "$pid" 2>/dev/null; then
    rm -f "$PID_FILE"
    notify "failed to start (check $LOG_FILE)"
    return 1
  fi

  printf '%s\n' "$pid" >"$PID_FILE"
  notify "started ($transport: $target -> $sink)"
}

case "${1:-toggle}" in
start)
  start_cam
  ;;
stop)
  stop_cam
  ;;
toggle)
  if get_pid >/dev/null; then
    stop_cam
  else
    start_cam
  fi
  ;;
status)
  if pid=$(get_pid); then
    echo "running (pid $pid)"
  else
    echo "stopped"
    exit 1
  fi
  ;;
*)
  echo "Usage: $(basename "$0") {toggle|start|stop|status}"
  exit 1
  ;;
esac
