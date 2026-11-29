#!/usr/bin/env bash

# needs TeX Live, GraphicsMagick, Ghostscript, vnu
# (macOS: MacTeX comes with Ghostscript, rest e.g. via Homebrew)

function main {
  protect
  setup
  [ $# -gt 0 ] || set -- web
  local targets="web|pdfs|imgs|publish|validate|*.img|*/|odyssey|series|texlog|fontlist|debug"
  local arg
  for arg in "$@"; do
    if [[ "$arg" != @($targets) ]]; then
      printf "unknown target '%s'\n$(tput bold)usage: ${0##*/} [%s]*$(tput sgr 0)\n" "$arg" "$targets" >&2
      exit 1
    fi
  done
  for arg in "$@"; do
    case "$arg" in
      web) web;; pdfs) pdfs;; imgs) imgs;;
      publish) publish;; validate) validate;;
      *.img) img "${arg%.*}" "";;
      */) imgOneLangOrAll "${arg%/}";;
      odyssey) odyssey;;
      series) series;;
      texlog) initTexLog;; fontlist) fontlist;;
      debug) set -x;;
    esac
  done
  success
}

function protect {
  # set -x / +x to debug a section
  set -e -u -E
  shopt -s nullglob
  trap 'ERRLINE=$LINENO' ERR
  trap 'dofail $? "${ERRLINE:-$LINENO}"' EXIT
}

function dofail {
  local rc="$1"
  local line="$2"
  echo "$(tput bold)${0##*/} failed$(tput sgr 0) $(tput setaf 7)(rc $rc around line $line, ${gWebTmp:--})$(tput sgr 0)" >&2
}

function setup {
  cd "${0%/*}/.."
  gWebTmp="$(mktemp -d /tmp/web.XXXXXXXXXX)"

  gWebDomain="www.exactphilosophy.net"
  gWebUrl="https://$gWebDomain/"
  gWebSink=~/Desktop/sink

  gWebDir=$PWD
  gWebPairs=(
    welcome:index-de
    way:weg
     spacetime:raumzeit
     metamorphosis:metamorphose
     greek:griechisch
     iching:iging
     origins:urspruenge
    evolutions:evolutionen
     feelings:gefuehle
     starsigns:sternzeichen
     artemis:artemis-de
     noindex:noindex-de
    synthesis:synthese
     measurement:messung
     psyche:psyche-de
     dreams:traeume
    references:referenzen
    patafont:patafont-de
    series:reihe
    links:links-de
  )
  gWebs=("${gWebPairs[@]%:*}")

  gArtDir="art"
  gArts=(
    garden/garden
    garden/jardin
    garden/garten
    xphi/what-is-exactphilosophy
    iching/elemental-changes-i-ching
    iching/elementare-wandlungen-i-ging
    star-signs/elementary-star-signs
    star-signs/elementare-sternzeichen
    astro-how/how-astrology-might-really-work
    astro-how/wie-astrologie-wirklich-funktionieren-koennte
    astro-teasers/astro-teasers
    cognition/sources-of-cognition
    cognition/quellen-der-erkenntnis
    elements/the-pyramids-and-the-four-elements
    elements/the-roots-of-the-four-elements-in-empedocles-poem-and-similarly-veiled-in-the-hippocratic-oath
    meta/are-dark-matter-and-energy-neutrinos
    meta/life-is-awareness
    paradoxes/paradox-of-love
    paradoxes/paradox-of-measurement
    paradoxes/paradox-of-solar-eclipses
    paradoxes/paradox-of-decoherence
    paradoxes/paradox-of-pi
    caesar-rodney/caesar-rodney-birth-time
    lilith/lilith-premiere-mention
    lilith/lilith-first-mention
    lilith/lilith-erste-erwaehnung
    dada/dada-und-duchamps-fountain
    dada/dada-and-duchamps-fountain
    dada/dada-et-la-fontaine-de-duchamp
    amber/ambers-seen-and-not-heard-prank
    secrets/prague-played-dan-brown-in-the-secret-of-secrets
    artemisia/white-red-black-and-triple-moon-goddess
    artemisia/white-red-black-and-the-green-goddess
    artemisia/sleeping-beauty-dreaming
    artemisia/future
    artemisia/mysteries-of-life
    artemisia/inside-sleeping-beauty-dreaming
    tesla/teslacard-postcard-action-2010
    tma/mountain-astrologer-ads
    delphi/delphi-for-palm-os
    hood/sherwood-forrest
    zeitzeugnisse/discoveries-revisited
    zeitzeugnisse/web-archives
    zeitzeugnisse/usenet-odyssey
    zeitzeugnisse/mondfaden
    zeitzeugnisse/timeline
    cargo-cult-astrology/cargo-cult-astrology
    cargo-cult-astrology/cargo-kult-astrologie
    zeitzeugnisse/wei-chi
    zeitzeugnisse/renegades
    zeitzeugnisse/where-its-at
    lego/moebius-lego
    art/die-neugierige-statue
    art/elemental-improvisation
    art/visual-art-gallery
    art/way-of-the-fox
  )

  gSeriesDir="series/series"
  gSeries=(
    v1e1-snapshot-space-time-elements
    b1a1-schnappschuss-raum-zeit-elemente
    #
    v2e1-snapshot-collective-beings
    b2a1-schnappschuss-kollektive-wesen
    #
    v3e1-snapshot-zodiac-signs-as-metamorphoses-between-elements
    b3a1-schnappschuss-tierkreiszeichen-als-metamorphosen-zwischen-elementen
    #
    v4e1-snapshot-elemental-changes-in-the-i-ching
    b4a1-schnappschuss-elementare-wandlungen-im-i-ging
    #
    v5e1-snapshot-artemis
    b5a1-schnappschuss-artemis
    #
    v6e1-snapshot-sedna-times
    b6a1-schnappschuss-sedna-zeiten
    #
    v7e1-snapshot-as-horoscope-so-below
    b7a1-schnappschuss-wie-horoskop-so-unten
    #
    v8e1-snapshot-astro-research
    b8a1-schnappschuss-astro-forschung
    #
    v9e1-snapshot-usenet-jewels
    b9a1-schnappschuss-forumsperlen
    #
    v10e1-snapshot-letters-to-a-magpie
    b10a1-schnappschuss-briefe-an-eine-elster
  )

  gLangs=(en de)
  gMenus=(contents mobile)
  gTempExts=(.aux .log .out .synctex.gz ".synctex(busy)" .toc -luamml-mathml.html)

  gTexLog=0
  gTexLogDir=~/Desktop/texlog

  . source/shared/ssh-publisher.sh
  . source/shared/web-validator.sh
}

function isMenu {
  local menu="$1"
  [[ " ${gMenus[*]} " == *" $menu "* ]]
}

function otherLang {
  local lang="$1"
  if [ "$lang" == "en" ]; then
    echo "de"
  else
    echo "en"
  fi
}

function isIndex {
  local web="$1"
  local lang="$2"
  [ "$web" == "welcome" ] && [ "$lang" == "en" ]
}

function getSeriesVolume {
  local filename="$1"
  local regex="^[a-z]([0-9]+)[a-z].*"
  [[ "$filename" =~ $regex ]]
  echo "${BASH_REMATCH[1]}"
}

function webTarget {
  local web="$1"
  local lang="$2"
  if isIndex "$web" "$lang"; then
    echo "index"
    return
  fi
  local webPair
  for webPair in "${gWebPairs[@]}"; do
    if [ "$web" == "${webPair%:*}" ]; then
      if [ "$lang" == "en" ]; then
        echo "${webPair%:*}"
      else
        echo "${webPair#*:}"
      fi
      return
    fi
  done
  exit 1
}

function itemSub {
  local item="$1"
  if isMenu "$item"; then
    echo "source"
  else
    echo "$item"
  fi
}

function pdfs {
  echo -n "pdfs "
  SECONDS=0
  local item
  for item in "${gWebs[@]}" "${gMenus[@]}"; do
    local lang
    for lang in "${gLangs[@]}"; do
      texToPdf "$gWebDir/$(itemSub "$item")" "$item-$lang.tex" 1
    done
  done
  local art
  for art in "${gArts[@]}"; do
    # (tagged pdf would need 3 very slow runs...)
    texToPdf "$gWebDir/$gArtDir/${art%/*}" "${art#*/}.tex" 1
  done
  echo " $SECONDS secs"
}

function texToPdf {
  local dir="$1"
  local file="$2"
  local nRuns="${3:-1}"
  local showProgress="${4:-1}"

  cd "$dir"
  if [ ! -f "$file" ]; then
    fail "no file '$file'"
  fi
  local filename="${file%.*}"
  local fileExt="${file##*.}"
  if [ "$fileExt" != "tex" ]; then
    fail "not a *.tex file '$file'"
  fi
  local texProg; texProg=$(getTexProg "$file")
  #echo "$dir - $texProg $file"

  # remove generated files esp. because of tagged lualatex
  local ext
  for ext in "${gTempExts[@]}" ".pdf"; do
    rm -f "$filename$ext"
  done

  # build in as many runs as desired
  if [ "$nRuns" -gt 1 ] && [ "$showProgress" -eq 1 ]; then
    echo -n "*"
  fi
  for _ in $(seq 1 "$nRuns"); do
    if [ "$showProgress" -eq 1 ]; then
      echo -n "."
    fi
    if [ $gTexLog -eq 0 ]; then
      $texProg -interaction=batchmode "$file" >/dev/null
    else
      $texProg "$file" >"$gTexLogDir/$file.log"
    fi
  done
}

function getTexProg {
  local file="$1"
  local texProgLine="% !TEX TS-program = "
  local prog
  prog=$(head -n 1 "$file" | grep "$texProgLine" | cut -d " " -f 5)
  if  [ "$prog" == "" ]; then
    fail "no '$texProgLine' in '$file'"
  fi
  echo "$prog"
}

function imgs {
  echo -n "imgs "
  SECONDS=0
  local item
  for item in "${gWebs[@]}" "${gMenus[@]}"; do
    local lang
    for lang in "${gLangs[@]}"; do
      echo -n "."
      img "$item" "$lang"
    done
  done
  echo " $SECONDS secs"
}

function imgOneLangOrAll {
  local item="$1"
  if [ "${item:(-3):1}" == "-" ]; then
    img "$item" ""
  else
    local lang
    for lang in "${gLangs[@]}"; do
      img "$item-$lang" ""
    done
  fi
}

function img {
  local item="$1"
  local lang="$2"
  if [ "$lang" == "" ]; then
    local itemLang="$1"
    item=${itemLang%-*}
    lang=${itemLang#*-}
  fi
  local ext; ext=$(getImgExt "$item")
  local dir; dir="$gWebDir/$(itemSub "$item")"
  #echo "$dir/$item-$lang.$ext"
  # directory exists?
  if [ ! -d "$dir" ]; then
    fail "no directory $dir"
  fi
  cd "$dir"
  # pdf exists?
  if [ ! -f "$item-$lang.pdf" ]; then
    texToPdf "$dir" "$item-$lang.tex" 1 0
  fi
  # remember old height if contents/mobile
  if isMenu "$item"; then
    local oldHeight
    if [ -e "$item-$lang.jpg" ]; then
      oldHeight=$(getImageDimension "$item-$lang.jpg" "%h")
    else
      oldHeight="(no file)"
    fi
  fi
  # remove image
  rm -f "$item-$lang.$ext"
  jpgQuality="50%"
  pdfToTrimmedImg "$item" "$lang" "$ext" "$jpgQuality"
  # verify that image was created
  if [ ! -f "$item-$lang.$ext" ]; then
    fail "no resulting $item-$lang.$ext"
  fi
  # add border if contents/mobile, and notify if height changed
  if isMenu "$item"; then
    if [ "$item" == "contents" ]; then
      addMenuImageBorders "$item" "$lang" 734 40 "$jpgQuality"
    elif [ "$item" == "mobile" ]; then
      addMenuImageBorders "$item" "$lang" 1010 0 "$jpgQuality"
    fi
    ext="jpg"
    local height; height=$(getImageDimension "$item-$lang.jpg" "%h")
    if [ "$height" != "$oldHeight" ]; then
      echo "$item-$lang height $oldHeight => $height"
    fi
  fi
}

function getImgExt {
  local item="$1"
  if isMenu "$item"; then
    echo "png"
  elif [ "$item" == "artemis" ] || [ "$item" == "series" ]; then
    echo "png"
  else
    echo "jpg"
  fi
}

function pdfToTrimmedImg {
  local item="$1"
  local lang="$2"
  local ext="$3"
  local jpgQuality="$4"
  local -a target
  if [ "$ext" == "jpg" ]; then
    target=(-strip -quality "$jpgQuality" "$item-$lang.jpg")
  else
    target=(-define png:include-chunk=none "PNG24:$item-$lang.png")
  fi
  local ppi=600
  local resize="50%"
  local blur=3 # discrete steps, interval (2,3] => 3
  gm convert -density "$ppi" "$item-$lang.pdf" \
    -flatten -trim -blur "$blur" -resize "$resize" +repage -density 72 \
    "${target[@]}"
}

function getImageDimension {
  local file="$1"
  local format="$2"
  local dim; dim=$(gm identify -format "$format" "$file" 2>"$gWebTmp/magick-err.txt")
  local err; err=$(cat "$gWebTmp/magick-err.txt")
  if [ "$err" != "" ]; then
    fail "$file: $err"
  fi
  echo "$dim"
}

function getImageHalfWidth {
 local file="$1"
 local width; width=$(getImageDimension "$file" "%w")
 width=$(((width + 1) / 2))
 echo "$width"
}

function addMenuImageBorders {
  local menu="$1"
  local lang="$2"
  local width="$3"
  local border="$4"
  local jpgQuality="$5"
  local height; height=$(getImageDimension "$menu-$lang.png" "%h")
  height=$((height + 2 * border))
  gm convert "$menu-$lang.png" -bordercolor white -border "$border" \
    -gravity west -extent "${width}x${height}" \
    -strip -quality "$jpgQuality" "$menu-$lang.jpg"
  rm "$menu-$lang.png"
}

function web {
  webClean
  webPages
  webArts
  webSeries
  webGeneral
  webWidthsCss
  webSitemap
  webSink
  webValidateLocal
}

function webClean {
  cd "$gWebDir"
  mkdir -p sink
  rm -rf sink/*
}

function webPages {
  #echo -n "webs "
  #SECONDS=0
  cd "$gWebDir"
  checkNoLatexInHtml
  local mid
  for mid in mid1 mid2; do
    setSvgSizes source "$mid.html" "$gWebTmp/$mid-svg.html"
  done
  local web
  for web in "${gWebs[@]}"; do
    setSvgSizes "$web" "$web-visual.html" "$gWebTmp/visual.html"
    local lang
    for lang in "${gLangs[@]}"; do
      #echo -n "."
      #echo "$(webTarget "$web" "$lang")".html
      local otherLang; otherLang=$(otherLang "$lang")

      for mid in mid1 mid2; do
        sed -e "s|##$otherLang##|$(webTarget "$web" "$otherLang")|g" \
            -e "s|##canonurl##|$(webUrl "$web" "$lang")|g" \
            -e "s|##enurl##|$(webUrl "$web" en)|g" \
            -e "s|##deurl##|$(webUrl "$web" de)|g" \
            "$gWebTmp/$mid-svg.html" >"$gWebTmp/$mid.html"
      done
      cat \
        "source/top.html" \
        "$web/$web-title.html" \
        "$gWebTmp/mid1.html" \
        "$gWebTmp/visual.html" \
        "$gWebTmp/mid2.html" \
        "$web/$web-text.html" \
        source/bot.html \
        >"$gWebTmp/page.html"
      htmlMultiToSingleLanguage "$gWebTmp/page.html" sink/"$(webTarget "$web" "$lang")".html "$lang"

      local ext
      for ext in "${gTempExts[@]}"; do
        rm -f "$web/$web-$lang$ext"
      done
      rm -f "$web/$web.log"
    done
    local file
    for file in "$web/$web"*.jpg; do
      ln -s "../$file" sink
    done
  done
  local log
  for log in def def-lib contents mobile; do
    rm -f "source/$log.log"
  done
  # cleanup temporary files
  for mid in mid1 mid2; do
    rm "$gWebTmp/$mid-svg.html"
    rm "$gWebTmp/$mid.html"
  done
  rm "$gWebTmp/visual.html"
  rm "$gWebTmp/page.html"
  #echo " $SECONDS secs"
}

function webUrl {
  local web="$1"
  local lang="$2"
  if isIndex "$web" "$lang"; then
    echo "$gWebUrl"
  elif [ "$web" == "patafont" ] && [ "$lang" == "en" ]; then
    echo "${gWebUrl}patafont"
  else
    echo "$gWebUrl$(webTarget "$web" "$lang").html"
  fi
}

function checkNoLatexInHtml {
  local failed=0
  local regex="[\\\`~{}]"
  local web
  for web in "${gWebs[@]}"; do
    if grep -q "$regex" "$web/$web-text.html"; then
      echo -e "$web/$web-text.html:"
      grep "$regex" "$web/$web-text.html"
      failed=1
    fi
  done
  if [ $failed -eq 1 ]; then
    exit 1
  fi
}

function htmlMultiToSingleLanguage {
  local inFile="$1"
  local outFile="$2"
  local lang="$3"
  local otherLang; otherLang=$(otherLang "$lang")
  local skip=0
  local line
  while IFS='' read -r line || [[ -n "$line" ]]; do
    local isTag=0
    if [ "$line" == "-----" ]; then
      continue
    elif [ "$line" == "<$lang>" ]; then
      isTag=1
      skip=0
    elif [ "$line" == "<$otherLang>" ]; then
      isTag=1
      skip=1
    elif [ "$line" == "</$lang>" ] || [ "$line" == "</$otherLang>" ]; then
      isTag=1
      skip=0
    fi
    if [ $skip -eq 0 ] && [ $isTag -eq 0 ]; then
      printf '%s\n' "$line"
    fi
  done <"$inFile" >"$outFile"
}

function setSvgSizes {
  local dir="$1"
  local inFile="$2"
  local outFile="$3"
  cd "$gWebDir"
  local line
  while IFS="" read -r line || [ -n "$line" ]; do
    if [[ $line == *"AUTOSVG"* ]]; then
      local class; class=$(expr "$line" : '.* class="\([^"]*\)".*')
      local imgFile; imgFile=$(expr "$line" : '.* image="\([^"]*\)".*')
      local wh; wh=$(getImageDimension "$dir/$imgFile" "%w %h")
      local width="${wh% *}"
      local height="${wh#* }"
      echo "<svg class=\"$class\" viewBox=\"0 0 $width $height\" >"
      echo "  <image width=\"$width\" height=\"$height\" xlink:href=\"$imgFile\"></image>"
    else
      printf '%s\n' "$line"
    fi
  done <"$dir/$inFile" >"$outFile"
}

function webArts {
  cd "$gWebDir"
  local art
  for art in "${gArts[@]}"; do
    ln -s "../$gArtDir/$art.pdf" sink
    local ext
    for ext in "${gTempExts[@]}"; do
      rm -f "$gArtDir/$art$ext"
    done
  done
}

function webSeries {
  cd "$gWebDir"
  local filename
  for filename in "${gSeries[@]}"; do
    local volume; volume="$(getSeriesVolume "$filename")"
    ln -s "../$gSeriesDir/v$volume/$filename.pdf" sink
    local ext
    for ext in "${gTempExts[@]}"; do
      rm -f "$gSeriesDir/v$volume/$filename$ext"
    done
  done
}

function webGeneral {
  cd "$gWebDir"
  # menus (and cleanup latex generated files)
  local menu
  for menu in "${gMenus[@]}"; do
    local lang
    for lang in "${gLangs[@]}"; do
      ln -s "../source/$menu-$lang.jpg" sink
      local ext
      for ext in "${gTempExts[@]}"; do
        rm -f "source/$menu-$lang$ext"
      done
    done
  done
  # various files
  local file
  for file in title.jpg white.jpg style.css robots.txt noindex; do
    ln -s ../source/$file sink
  done
  local dir
  for dir in source/favicons source/cmgraded source/perma source/temp art/perma; do
    for file in "$dir"/*; do
      ln -s "../$file" sink
    done
  done
  # cleanup
  local dsStoreFiles; dsStoreFiles="$(find -L sink -type f -name '.DS_Store')"
  for file in $dsStoreFiles; do
    rm "$file"
  done
}

function webWidthsCss {
  cd "$gWebDir"
  local menu
  local lang
  for menu in "${gMenus[@]}"; do
    for lang in "${gLangs[@]}"; do
      webWidthCssNonWeb "$menu" "$menu-$lang"
    done
  done
  local name
  for name in title white; do
    webWidthCssNonWeb "$name" "$name"
  done
  echo >> sink/widths.css
  local web
  for web in "${gWebs[@]}"; do
    if [ "$web" == "artemis" ] || [ "$web" == "series" ]; then
      local path
      for path in "$web/$web"-*.jpg; do
        local filename="${path##*/}"ok
        name="${filename%.*}"
        local width; width=$(getImageHalfWidth "$path")
        echo "svg.$name {max-width: ${width}px}" >> sink/widths.css
      done
    else
      for lang in "${gLangs[@]}"; do
        local width; width=$(getImageHalfWidth "$web/$web-$lang.jpg")
        echo "svg.$web-$lang {max-width: ${width}px}" >> sink/widths.css
      done
    fi
  done
}

function webWidthCssNonWeb {
  local item="$1"
  local itemLang="$2"
  local width; width=$(getImageHalfWidth "source/$itemLang.jpg")
  local maxOrNot
  if [ "$item" == "contents" ]; then
    maxOrNot="width"
  else
    maxOrNot="max-width"
  fi
  echo "svg.$itemLang {$maxOrNot: ${width}px}" >> sink/widths.css
}

function webSitemap {
  cd "$gWebDir/sink"
  {
    echo "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
    echo "<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">"
    local lang
    for lang in "${gLangs[@]}"; do
      echo
      echo "  <!-- core web ($lang) -->"
      echo
      local web
      for web in "${gWebs[@]}"; do
        if [ "$web" != "noindex" ]; then
          echo -n "  <url><loc>$(webUrl "$web" "$lang")</loc>"
          echo "<lastmod>$(webDate "$web")</lastmod></url>"
        fi
      done
    done
    echo
    echo "  <!-- artemis articles (multiple languages) -->"
    echo
    local art
    for art in "${gArts[@]}"; do
      echo -n "  <url><loc>$gWebUrl${art#*/}.pdf</loc>"
      echo "<lastmod>$(artDate "$art")</lastmod></url>"
    done
    echo
    echo "</urlset>"
  } >sitemap.xml
}

function webDate {
  local web="$1"
  commitDateOrToday "$gWebDir/$web"
}

function artDate {
  local art="$1"
  commitDateOrToday "$gWebDir/$gArtDir/${art%/*}"
}

function commitDateOrToday {
  if [ -n "$(git status --porcelain -- "$@")" ]; then
    # today for uncommitted changes
    date +%Y-%m-%d
  else
    git log -1 --format=%cs -- "$@"
  fi
}

function webSink {
  cd "$gWebDir"
  rm -f sink/.DS_Store
  rm -rf "$gWebSink"
  # -p preserves modification times (and more),
  # combined with -t for rsync speeds up publication
  cp -LRp sink/ "$gWebSink/"
}

function webValidateLocal {
  local htmlFilesToValidateExpr="find -L -- * -type f -name '*.html'"
  webValidator_validateHtmlFiles "$gWebSink" "$htmlFilesToValidateExpr" /dev/null
}

function publish {
  local sshTargetId="xphi"
  local sshConfigDir=~/tech/sym/"$sshTargetId"
  local sshSourceDir="$gWebSink"
  sshPublisher_publish "$sshConfigDir" "$sshSourceDir" "$sshTargetId"
}

function validate {
  webValidateRemote
}

function webValidateRemote {
  # not excluding other forums, yet, because might more likely still change there
  local -a dirsToSkip=(noindex/odyssey/astro/img)
  #local -a dirsToSkip=()
  webValidator_validateFileSizes "$gWebSink" "$gWebDomain" "${dirsToSkip[@]}"
}

function odyssey {
  validateImageLinks
}

function validateImageLinks {
  cd "$gWebDir/source/noindex/odyssey"
  local nUnlinked=0
  local forum
  for forum in usenet astro yijing babylon; do
    local files="$forum"
    if [ "$forum" == "astro" ];  then
      files="astro astro2"
    fi
    local file
    local -A nLinked=()
    for file in $files; do
      nLinked[$file]=0
    done
    local img
    for img in "$forum"/img/*; do
      #echo "$img"
      local nTotal=0
      for file in $files; do
        local n; n=$(grep -c "$img" "$file.html" 2>/dev/null || true)
        if [ "$n" -ge 1 ]; then
          (( nLinked[$file] += 1 ))
          (( nTotal += n ))
        fi
      done
      if [ $nTotal -eq 0 ]; then
        ((nUnlinked += 1))
        echo "$img"
      fi
    done
    for file in $files; do
      echo "$file ${nLinked[$file]} linked images"
    done
  done
  [ $nUnlinked -eq 0 ]
}

function series {
  local -x XPHI_SERIES_BUILD=snapshot # snapshot or release
  local -x XPHI_SERIES_MEDIUM=screen # screen or paper
  # volume 1 contains the core web as appendix
  "$gWebDir/$gSeriesDir"/v1/web.sh
  echo -n "series "
  SECONDS=0
  local filename
  for filename in "${gSeries[@]}"; do
    local volume; volume="$(getSeriesVolume "$filename")"
    # needs 2 runs for untagged pdf with toc
    (cd "$gWebDir/$gSeriesDir/v$volume" \
      && texToPdf . "$filename.tex" 2)
  done
  echo " $SECONDS secs"
}

function initTexLog {
  mkdir -p $gTexLogDir
  rm -rf ${gTexLogDir:?}/*
  gTexLog=1
}

function fontlist {
  local fontsWithFiles=~/Desktop/fonts-with-files.txt
  local fontsUniqueSorted=~/Desktop/fonts-unique-sorted.txt
  local fontsTemp="$gWebTmp/fonts-temp.txt"
  if [ -f "$fontsWithFiles" ]; then rm "$fontsWithFiles"; fi
  if [ -f "$fontsTemp" ]; then rm "$fontsTemp"; fi

  cd $gTexLogDir
  local file
  for file in *.log; do
    local text=""
    local endSeen=0
    local line
    while IFS="" read -r line || [ -n "$line" ]; do
      if [ "$line" == "" ] && [ $endSeen -eq 0 ]; then
        text=""
      elif [[ "$line" == "Output written on"* ]] || [[ "$line" == "Transcript written on"* ]]; then
        endSeen=1
        text="$text "
      else
        text="$text$line"
      fi
    done < "$file"
    for line in $(echo "$text" | tr "<" "\n" | tr ">" "\n"); do
      if [[ "$line" == "/Users/"* ]] || [[ "$line" == "/usr/local/texlive/"* ]]; then
        echo "$file $line" >> "$fontsWithFiles"
        echo "$line" >> "$fontsTemp"
      fi
    done
  done
  sort -u "$fontsTemp" >"$fontsUniqueSorted"
  #cat "$fontsUniqueSorted"
  rm -rf "$fontsTemp"
}

function fail {
  echo "$(tput bold)$1$(tput sgr 0)" >&2
  exit 1
}

function success {
  rm -rf "$gWebTmp"
  trap - EXIT
}

main "$@"
