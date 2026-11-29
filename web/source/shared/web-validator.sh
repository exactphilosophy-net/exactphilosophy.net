#!/usr/bin/env bash

# compares file sizes between local and published files
function webValidator_validateFileSizes {
  local sourceDir="$1"
  local targetDomain="$2"
  shift 2
  echo -n "validate sizes "
  SECONDS=0
  local errors=()

  local -a files
  mapfile -t files < <(cd "$sourceDir" && find -L -- * -type f)
  local file
  for file in "${files[@]}"; do
    #echo "$file"
    if [[ "$file" == *".DS_Store" || "$file" == *$'Icon\r' ]]; then
      continue
    fi
    local skip=0
    local skipDir
    for skipDir in "$@"; do
      if [[ "$file" == "$skipDir/"* ]]; then
        #echo -n "!"
        skip=1
        break
      fi
    done
    if [ $skip -eq 1 ]; then
      continue
    fi

    local out="="
    # only get headers for status and content-length, not body
    local headers; headers=$(curl --silent --head --location "https://$targetDomain/$file" 2>&1 | tr -d '\r')
    local status; status=$(awk '/^HTTP\/2/{print $2}' <<<"$headers")
    local info=
    if [ "$status" != "200" ]; then
      # file missing online or could not download
      out="-"
      info="HTTP status: $status"
    else
      # file online, compare sizes - rsync should normally have ensured that files are identical
      # (use real file in desktop folder not symlink, -L fails if target file is updated)
      # (downloading and then comparing with "cmp" or "md5" was about 5x slower for xphi, 5 vs 1 min)
      # (calculating md5 by nginx on pi zero would also be slow, already 3 sec for 70 MB file file)
      local sizeLocal; sizeLocal=$(stat -f%z "$sourceDir/$file")
      local sizeRemote; sizeRemote=$(awk '/^content-length:/{print $2}' <<<"$headers")
      if [ "$sizeLocal" != "$sizeRemote" ]; then
        # file different online
        out="≠"
        info="size: local $sizeLocal <=> $sizeRemote remote"
      fi
    fi
    echo -n "$out"
    if [ "$out" != "=" ]; then
      errors+=("$out $file ($info)")
    fi
  done

  if (( ${#errors[@]} )); then
    echo
    printf '%s\n' "${errors[@]}" # loops over errors
    echo
    exit 1
  fi
  echo " $SECONDS sec"
}

# validates html files locally using the Java "Nu Html Checker" (vnu),
# the engine behind the W3C validator, required here to be installed
# as "vnu" binary e.g. via homebrew
function webValidator_validateHtmlFiles {
  local sourceDir="$1"
  local htmlFilesToValidateExpr="$2"
  local out="${3:-/dev/stdout}"

  local validateFailed="validate html failed:"
  if ! command -v vnu >/dev/null; then
    echo "$validateFailed vnu not installed"
    exit 1
  fi

  local -a htmlFilesToValidate
  mapfile -t htmlFilesToValidate < <(cd "$sourceDir" && eval "$htmlFilesToValidateExpr")
  #echo "htmlFilesToValidate ---${htmlFilesToValidate[*]}---" >>"$out"
  local nFiles=${#htmlFilesToValidate[@]}
  if [ "$nFiles" -eq 0 ]; then
    echo "$validateFailed no files to validate"
    exit 1
  fi

  SECONDS=0
  echo -n "validate html ." >>"$out"
  local result
  result=$(cd "$sourceDir" && (vnu --html --stdout "${htmlFilesToValidate[@]}" || true))
  if [ "$result" != "" ]; then
    echo >>"$out"
    echo "$validateFailed"
    printf '%s\n\n' "$result"
    exit 1
  fi
  local stars; stars=$(head -c "$nFiles" < /dev/zero | tr '\0' '*')
  echo "$stars $SECONDS sec" >>"$out"
}
