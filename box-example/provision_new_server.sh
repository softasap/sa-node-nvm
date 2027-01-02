#!/bin/bash

# Bootstraps a brand-new server (root login) with python3 + the deploy user,
# then you can run provision_box.sh against it. Connection parameters come
# from the environment:
#   REMOTE_HOST   (required) address of the target box
#   BOX_USER      (optional, default root)
#   BOX_DEPLOY_PASS    (optional) ssh password, if not using keys
#   BOX_NAME      (optional, default newserverinstance)

# Static parameters
WORKSPACE=$(
  cd "$(dirname "$0")"
  pwd
)

BOX_PLAYBOOK=$WORKSPACE/bootstrap_server.yml
BOX_NAME=${BOX_NAME:-newserverinstance}
BOX_ADDRESS=${REMOTE_HOST:?REMOTE_HOST is required}
BOX_USER=${BOX_DEPLOY_USER:-root}

# Write safe shell scripts
set -euf -o pipefail
# Keep environment clean
export LC_ALL="C"

EXTRA_OPTS=()
if [ -n "${BOX_DEPLOY_PASS:-}" ]; then
  EXTRA_OPTS+=(--extra-vars "ansible_password=${BOX_DEPLOY_PASS}")
fi

ansible-playbook -i "${BOX_ADDRESS}," -u "${BOX_USER}" \
  "${EXTRA_OPTS[@]}" "$BOX_PLAYBOOK"
