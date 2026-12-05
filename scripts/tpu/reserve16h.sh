#!/bin/bash
# reserve12h.sh: 3 chained 4h slots, each held by srun inside its own screen session
OPTS="-N1 --exclusive -t 04:00:00" # add -p dev-2x2x1 or other flags if needed

submit() { # $1 = slot number, $2 = job ID of the previous slot (empty for slot 1)
  local name="vllm-dev-$1" prev="$2" id=""
  local dep=()
  [ -n "$prev" ] && dep=(--dependency="after:${prev}+230?afterany:${prev}")

  screen -dmS "hold$1" srun $OPTS "${dep[@]}" -J "$name" sleep infinity

  for _ in $( # wait for srun to register the job
    seq 30
  ); do
    id=$(squeue -h -u "$USER" -n "$name" -o %i | head -1)
    [ -n "$id" ] && break
    sleep 1
  done
  [ -z "$id" ] && {
    echo "no job ID found for $name" >&2
    exit 1
  }
  echo "$id"
}

J1=$(submit 1)
J2=$(submit 2 "$J1")
J3=$(submit 3 "$J2")
J4=$(submit 3 "$J3")
echo "slots: $J1 $J2 $J3 $J4"
squeue -u "$USER" -o "%i %j %T %N %E"
