#!/usr/bin/env bash

function sshPublisher_publish {
  local sshConfigDir="$1"
  local sshSourceDir="$2"
  local sshTargetId="$3"
  local sshUser sshHost sshKeyfile sshTargetDir
  . "$sshConfigDir/ssh-config.sh"
  sshConfig_set "$sshConfigDir" "$sshTargetId"
  #logValuesAndFail
  SECONDS=0
  rsync -e "ssh -i ${sshKeyfile}" -rtP "${sshSourceDir}/" "${sshUser}@${sshHost}:${sshTargetDir}" --delete --exclude=".*"
  echo "published in $SECONDS sec"
}

function logValuesAndFail {
  echo "sshConfigDir: '$sshConfigDir'"
  echo "sshSourceDir: '$sshSourceDir'"
  echo "sshTargetId:  '$sshTargetId'"
  echo "sshUser:      '$sshUser'"
  echo "sshHost:      '$sshHost'"
  echo "sshKeyfile:   '$sshKeyfile'"
  echo "sshTargetDir: '$sshTargetDir'"
  exit 1
}
