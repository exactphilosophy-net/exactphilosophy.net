#!/usr/bin/env bash

function webDeploy {
  set -e -u
  trap 'echo "$(tput bold)${0##*/} failed$(tput sgr 0)" >&2' EXIT

  local sharedDir="${BASH_SOURCE[0]%/*}"
  . "$sharedDir/ssh-publisher.sh"
  . "$sharedDir/web-validator.sh"

  local webDomain="$1"
  local sshTargetId="$2"
  local webDir="$3"
  local htmlFilesToValidateExpr="$4"
  # shift to dirsToSkipForSizeValidation array
  shift 4

  webValidator_validateHtmlFiles "$webDir" "$htmlFilesToValidateExpr" # verbose
  sshPublisher_publish ~/tech/sym/"$sshTargetId" "$webDir" "$sshTargetId"
  webValidator_validateFileSizes "$webDir" "$webDomain" "$@"

  trap - EXIT
}
