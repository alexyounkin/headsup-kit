#!/bin/sh
set -eu
test "$*" = 'app-server -c analytics.enabled=false -c otel.exporter="none" -c otel.trace_exporter="none" -c otel.metrics_exporter="none"'
IFS= read -r init
case "$init" in *'"id":1,"method":"initialize"'*) ;; *) exit 1;; esac
case "$0" in
    *-timeout) IFS= read -r unused; exit 1;;
    *-error) printf '%s\n' '{"id":1,"error":{"message":"discard-me"}}'; exit 0;;
esac
printf '%s\n' '{"id":1,"result":{"userAgent":"synthetic"}}'
IFS= read -r ready
test "$ready" = '{"method":"initialized","params":{}}'
IFS= read -r request
test "$request" = '{"id":2,"method":"account/rateLimits/read"}'
printf '%s\n' '{"method":"unrelated","params":{"ignored":"discard-me"}}'
now=$(date +%s)
printf '{"id":2,"result":{"rateLimits":{"primary":{"usedPercent":23,"windowDurationMins":10080,"resetsAt":%d},"secondary":{"usedPercent":88,"windowDurationMins":300,"resetsAt":%d},"ignored":"discard-me"},"rateLimitResetCredits":{"availableCount":2,"credits":[{"status":"available","expiresAt":%d},{"status":"available","expiresAt":%d},{"status":"redeemed","expiresAt":1}]}}}\n' "$((now+183600))" "$((now+2520))" "$((now+259200))" "$((now+172800))"
