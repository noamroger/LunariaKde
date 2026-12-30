#!/bin/bash
# In the container: runs a command with the environment of the session.
set -a; . /tmp/env.sh; . /tmp/bus.sh; set +a
cd "$HOME" || exit 1
exec "$@"
