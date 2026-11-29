#!/usr/bin/env bash

function updateWeb {
  set -e -u
  trap 'echo "$(tput bold)$(basename "$0") failed$(tput sgr 0)" >&2' EXIT
  
  cd "${0%/*}"

  # typically set to a tag once frozen to a specific state
  local gitBranchOrTag=main

  local webSrc=~/me/web
  local webTmp=/tmp/series/v1/web
  local webInc="web"

  local webs=(
    welcome
    way spacetime metamorphosis greek iching origins
    evolutions feelings starsigns artemis
    synthesis measurement psyche dreams
    references series links
  )
  # not included (off-topic in this tome): noindex patafont

  cd "${0%/*}"

  # checkout web to temp dir
  mkdir -p "$webTmp"
  rm -rf "$webTmp"
  git clone "$webSrc" "$webTmp"
  (cd "$webTmp" && git checkout "$gitBranchOrTag")

  # copy needed sources and remove temp dir
  rm -rf "$webInc"
  mkdir -p "$webInc/source"
  cp "$webTmp/source/def-lib.tex" "$webTmp"/source/i-* "$webInc/source"
  local web
  for web in "${webs[@]}"; do
    mkdir "$webInc/$web"
    cp "$webTmp/$web/$web.tex" "$webInc/$web"
    local img
    for img in "$webTmp/$web"/i-*; do
      [ -e "$img" ] || continue # skip if no i-* images
      cp "$img" "$webInc/$web"
    done
  done
  rm -rf "$webTmp"

  # create web inc file
  {
    echo '\bookWebBegin'
    printf '\\bookWebPage{%s}\n' "${webs[@]}" # iterates over webs
    echo '\bookWebEnd'
  } >"${webInc}-inc.tex"

  trap - EXIT
}

updateWeb
