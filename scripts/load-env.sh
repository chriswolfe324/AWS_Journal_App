#!/usr/bin/env bash

# stop the script if a command fails (e), uses a variable that was not set (u)
# a failure in the middle still counts as a failure (o)
set -euo pipefail

#--------------------------------
# create the folder where the settings will live and lock it down
# so only root can access
umask 077
mkdir -p /etc/journal/

#--------------------------------
# get the settings from parameter store in plain text
# the folder where they are

aws ssm get-parameters-by-path \
  --path "/journal/prod/" \
  --region us-east-2 \
  --with-decryption \
  --query 'Parameters[*].[Name,Value]' \
  --output text \
  | while IFS=$'\t' read -r name value; do
      echo "${name##*/}=${value}"
    done > /etc/journal/env


#---------------------------------
# lock down the file
# owner can r/w. group/everyone else = nothing

chown root:root /etc/journal/env
chmod 600 /etc/journal/env


#-------------------------------