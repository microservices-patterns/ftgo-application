# shared helpers, sourced by the other scripts
cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p logs

dc() { docker compose "$@" 2> >(grep -v 'is obsolete' >&2); }

wait_for_mysql() {
  for i in $(seq 60); do
    dc exec -T mysql mysqladmin -h127.0.0.1 -uroot -prootpassword ping >/dev/null 2>&1 && return 0
    sleep 3
  done
  echo "mysql did not start"; return 1
}

# prints the last HTTP status of the health endpoint
wait_for_health() {
  local code
  for i in $(seq 60); do
    code=$(curl -s -o /dev/null -w '%{http_code}' localhost:$1/actuator/health)
    [ "$code" = 200 ] && break
    sleep 5
  done
  echo "$code"
}
