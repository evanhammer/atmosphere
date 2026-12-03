for name in LINEAR_API_KEY SENTRY_AUTH_TOKEN; do
  [[ -n ${(P)name} ]] || export $name="$(security find-generic-password -a "$USER" -s $name -w 2>/dev/null)"
done

# Opt out of CLI telemetry that honors the convention (impeccable, among others).
export DO_NOT_TRACK=1
