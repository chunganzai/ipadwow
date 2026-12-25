#!/bin/bash
# Watch jklock/wolkaraforever for a new release; when one appears, add our zhTW patches,
# build the unsigned IPA on the fork's GitHub Actions, download it, delete the release
# (it carries public root certificates, so it is not left published), and notify.
# Installing stays manual: SideStore → My Apps → ＋ on the iPad.
#
#   autobuild.sh            check once (what the timer runs)
#   autobuild.sh --status   show the last built tag and recent log
#   autobuild.sh --force T  rebuild upstream tag T even if already built
set -uo pipefail

UPSTREAM=jklock/wolkaraforever
FORK_OWNER=$(gh api user --jq .login 2>/dev/null)
FORK=${FORK_OWNER:-unknown}/wolkaraforever
# Our patches, as files in patches/ (exported from v1.0.25 + our eight commits):
#   0001 offer Traditional Chinese (zhTW) as a download language (next to upstream zhCN)
#   0002 accept zhTW in the Battle.net browser login handoff
#   0003 Region Taiwan signs in through the KR Battle.net login
#   0004 download updates from the fastest Blizzard CDN host
#   0005 log CDN probes to Documents/tolkara-cdn.log; switch host when a download stalls
#   0006 Traditional Chinese (zh-Hant) app language: all launcher strings, 繁體中文 in App language
#   0007 Traditional Chinese for hard-coded English (TKZhHant + Phrases.strings + platform patch 0099)
#   0008 hardware keyboard Return opens the Chat Composer for typing (Zhuyin candidates; platform patch 0100)
#   0009 hardware keys reach the draft input method, Shift switches English, mouse wheel notches (platform patch 0100)
PATCH_DIR=$(cd "$(dirname "$0")" && pwd)/patches
# The gh token has no `workflow` scope, so nothing pushed may change .github/workflows.
# The build is pushed as one squashed commit on top of WF_BASE (a tag already on the fork),
# keeping WF_BASE's workflows (macos-26 release.yml).
WF_BASE=v1.0.21-zhtw3
STATE=$HOME/.local/state/ipadwow-autobuild
WORK=$HOME/.cache/ipadwow-autobuild
IPA_DIR=$HOME/ipadwow/ipa
LOG=$STATE/autobuild.log
mkdir -p "$STATE" "$WORK" "$IPA_DIR"
[ -f "$STATE/last-built" ] || echo v1.0.21 > "$STATE/last-built"

log()    { echo "$(date '+%F %T') $*" | tee -a "$LOG"; }
notify() { notify-send -a "iPad WoW" "${2:-iPad WoW 自動編譯}" "$1" 2>/dev/null || true; log "NOTIFY: $1"; }
fail()   { notify "失敗：$1（詳見 $LOG）" "iPad WoW 自動編譯失敗"; exit 1; }

if [ "${1-}" = --status ]; then
    echo "last built: $(cat "$STATE/last-built")"
    echo "upstream latest: $(gh api repos/$UPSTREAM/releases/latest --jq .tag_name 2>/dev/null)"
    tail -n 20 "$LOG" 2>/dev/null; exit 0
fi

# One build at a time: the timer once started a second run while a --force run was still
# waiting for a runner (2026-12-24), and both force-pushed the same tag.
exec 9>"$STATE/lock"
if ! flock -n 9; then log "another autobuild is still running; skipping"; exit 0; fi

if [ "${1-}" = --force ]; then
    TAG=${2:?usage: --force <upstream tag>}
else
    TAG=$(gh api repos/$UPSTREAM/releases/latest --jq .tag_name 2>/dev/null) || { log "cannot reach GitHub"; exit 0; }
    [ -n "$TAG" ] || exit 0
    if [ "$TAG" = "$(cat "$STATE/last-built")" ]; then log "no new release ($TAG)"; exit 0; fi
fi
OUR_TAG="$TAG-${SUFFIX:-zhtw}"   # SUFFIX=zhtw2 for a rebuild of the same upstream tag
log "== new upstream release $TAG → building $OUR_TAG"
notify "上游有新版 $TAG，開始自動編譯 $OUR_TAG"

# 1. Fresh clone of the fork, upstream tag + our patches.
rm -rf "$WORK/wf"
git clone -q "https://github.com/$FORK.git" "$WORK/wf" || fail "clone fork"
cd "$WORK/wf" || fail "cd"
git remote add upstream "https://github.com/$UPSTREAM.git"
git fetch -q upstream --tags || fail "fetch upstream"
git fetch -q origin --tags || fail "fetch fork tags"
git -c advice.detachedHead=false checkout -q -b "build-$OUR_TAG" "$TAG" || fail "checkout $TAG"
if ! grep -q 'export TOLKARA_SYSTEM_ROOTS=YES' wolkaraforever/tools/package_ipa.sh; then
    fail "$TAG 的 package_ipa.sh 不再預設含根憑證，需要手動處理"
fi
GITID=(-c "user.name=$FORK_OWNER" -c "user.email=$FORK_OWNER@users.noreply.github.com")
if ! git "${GITID[@]}" am -3 -q "$PATCH_DIR"/*.patch >>"$LOG" 2>&1; then
    git am --abort 2>/dev/null
    fail "我們的修改套不上 $TAG（程式改動有衝突），需要手動處理"
fi
for f in wolkaraforever/WoW/WoWViewController.m wolkaraforever/Shell/WolkaraForeverConfig.m \
         wolkaraforever/WoW/BattleNetSession.m wolkaraforever/Shell/en.lproj/Localizable.strings; do
    grep -q zhTW "$f" || fail "套用後 $f 沒有 zhTW"
done
grep -q 'TKFastestCDN(cdnInfo' wolkaraforever/WoW/Client.m || fail "套用後沒有最快伺服器修改"
grep -q 'TKCDNFailover(target' wolkaraforever/WoW/Client.m || fail "套用後沒有卡住換伺服器修改"
grep -q '_region=@"kr"' wolkaraforever/WoW/BattleNetBrowser.m || fail "套用後沒有 KR 登入修改"
[ -f wolkaraforever/Shell/zh-Hant.lproj/Localizable.strings ] || fail "套用後沒有繁體中文介面"
grep -q takeHardwareReturn wolkaraforever/Touch/TouchControls.m && [ -f wolkaraforever/patches/0100-hardware-return-opens-composer.patch ] || fail "套用後沒有外接鍵盤注音選字修改"
# Standing rule (until upstream ships official Chinese): translate first, build second.
# Untranslated strings-table keys or hard-coded English stop the build here.
python3 -I wolkaraforever/tools/check_localization.py >>"$LOG" 2>&1 \
    || fail "$TAG 有介面字串表的新字串還沒翻成中文，先翻譯再編譯"
python3 -I "$(dirname "$PATCH_DIR")/check_hardcoded.py" . >>"$LOG" 2>&1 \
    || fail "$TAG 有寫死在程式裡的新英文還沒翻成中文（Phrases.strings），先翻譯再編譯"
# The layer's platform patches (including 0099, the zh-Hant hard-coded text) must apply.
apply_tree=$(mktemp -d)
git archive HEAD:platform | tar -x -C "$apply_tree"
bash wolkaraforever/tools/apply.sh "$apply_tree" >>"$LOG" 2>&1 || { rm -rf "$apply_tree"; fail "$TAG 的平台 patch 套不上（可能是 0099 中文 patch），需要手動處理"; }
rm -rf "$apply_tree"
# Any new locale whitelist upstream added that still lacks zhTW: warn, do not guess.
missing=$(git grep -n '@"enUS",[ ]*@"frFR"' -- 'wolkaraforever/*.m' ':!*tests*' | grep -v zhTW || true)
[ -n "$missing" ] && log "WARNING locale lists without zhTW:"$'\n'"$missing"

# 2. Squash onto WF_BASE keeping its workflows, push our tag, build with that release.yml.
git branch -f "full-$OUR_TAG" HEAD
git rm -rq --cached .github/workflows && rm -rf .github/workflows
git checkout "$WF_BASE" -- .github/workflows || fail "restore workflows from $WF_BASE"
# The old release.yml passes TOLKARA_SYSTEM_ROOTS=NO, which package_ipa.sh now refuses.
sed -i 's/^if \[ "\${TOLKARA_SYSTEM_ROOTS:-YES}" = "NO" \]; then$/if false; then # personal build: old release.yml passes NO/' wolkaraforever/tools/package_ipa.sh
grep -q '^if false; then # personal build' wolkaraforever/tools/package_ipa.sh || fail "package_ipa.sh 的根憑證檢查改了，需要手動處理"
# Since v1.3, tolkara_pin.sh reads the engine pin from the git-subtree merge in the history,
# which the squash drops ("pinned upstream commit is unavailable"). Run the real check here
# on the full history, then replace it with one that still refuses a platform/ tree that is
# not the pinned engine's tree, and prints the pin.
if [ -f wolkaraforever/tools/tolkara_pin.sh ]; then
    pin=$(wolkaraforever/tools/tolkara_pin.sh 2>>"$LOG") || fail "$TAG 的 tolkara_pin.sh 檢查沒過（引擎版本來源不對），需要手動處理"
    pintree=$(git rev-parse "$pin^{tree}")
    cat > wolkaraforever/tools/tolkara_pin.sh <<EOF
#!/bin/bash
# Personal build (autobuild): the squashed tag has no subtree history. The real check ran on
# the full history before squashing; here platform/ must still be the pinned engine's tree.
set -euo pipefail
cd "\$(dirname "\$0")/../.."
[ "\$(git rev-parse HEAD:platform)" = "$pintree" ] || { echo "tolkara pin: platform tree changed after import" >&2; exit 2; }
printf '%s\n' "$pin"
EOF
    log "tolkara pin ${pin:0:7} checked on full history; squashed tag uses the recorded pin"
fi
git add -A
squash=$(git "${GITID[@]}" commit-tree "$(git write-tree)" -p "$WF_BASE" -m "$OUR_TAG: upstream $TAG + personal patches (squashed, workflows from $WF_BASE)") || fail "squash"
git reset -q --hard "$squash"
git tag -f "$OUR_TAG" >/dev/null
git push -q -f origin "refs/tags/$OUR_TAG" >>"$LOG" 2>&1 || fail "push $OUR_TAG"
[ "$(git ls-remote origin "refs/tags/$OUR_TAG" | cut -f1)" = "$(git rev-parse HEAD)" ] || fail "遠端標籤 SHA 不符"
log "pushed $OUR_TAG $(git rev-parse --short HEAD)"

before=$(gh run list -R "$FORK" -w release.yml -L 1 --json databaseId --jq '.[0].databaseId' 2>/dev/null)
gh workflow run release.yml -R "$FORK" --ref "$OUR_TAG" -f tag="$OUR_TAG" >>"$LOG" 2>&1 || fail "start workflow"
RUN=""
for _ in $(seq 30); do
    sleep 10
    RUN=$(gh run list -R "$FORK" -w release.yml -L 1 --json databaseId --jq '.[0].databaseId' 2>/dev/null)
    [ -n "$RUN" ] && [ "$RUN" != "$before" ] && break
    RUN=""
done
[ -n "$RUN" ] || fail "workflow run did not appear"
log "run https://github.com/$FORK/actions/runs/$RUN"
ok=no
for attempt in 1 2 3 4 5 6; do
    gh run watch "$RUN" -R "$FORK" --interval 60 >/dev/null 2>&1
    concl=$(gh run view "$RUN" -R "$FORK" --json conclusion --jq .conclusion)
    log "attempt $attempt: $concl"
    [ "$concl" = success ] && { ok=yes; break; }
    gh run rerun "$RUN" -R "$FORK" >>"$LOG" 2>&1 || break   # macos-26 runners often are not acquired
    sleep 30
done
[ $ok = yes ] || fail "雲端編譯沒有成功（run $RUN）"

# 3. Download, verify, delete the release.
OUT="$IPA_DIR/WolkaraForever-$OUR_TAG-unsigned.ipa"
rm -rf "$WORK/dl"; mkdir -p "$WORK/dl"
gh release download "$OUR_TAG" -R "$FORK" -p '*.ipa' -D "$WORK/dl" >>"$LOG" 2>&1 || fail "download IPA"
src=$(ls "$WORK/dl"/*.ipa | head -1)
# Whole listings, not `| grep -q`: with pipefail, grep stopping early SIGPIPEs unzip and fails the check.
unzip -l "$src" > "$WORK/dl/list.txt"; grep -q CompatibilityRootCertificates.plist "$WORK/dl/list.txt" || fail "IPA 沒有根憑證"
unzip -p "$src" 'Payload/*.app/en.lproj/Localizable.strings' > "$WORK/dl/en.strings"; grep -aq zhTW "$WORK/dl/en.strings" || fail "IPA 沒有 zhTW"
mv -f "$src" "$OUT"
gh release delete "$OUR_TAG" -R "$FORK" --yes >>"$LOG" 2>&1 || notify "注意：GitHub release $OUR_TAG 刪除失敗，請手動刪除"
gh release view "$OUR_TAG" -R "$FORK" >/dev/null 2>&1 && notify "注意：GitHub release $OUR_TAG 還在，請手動刪除"
echo "$TAG" > "$STATE/last-built"
log "built $OUT ($(stat -c %s "$OUT") bytes)"

# 4. If the iPad is plugged in, drop the IPA into SideStore's Documents.
where="電腦 $OUT"
if idevice_id -l 2>/dev/null | grep -q .; then
    ss=$(ideviceinstaller -l 2>/dev/null | grep -o 'com\.SideStore\.SideStore[^,]*' | head -1)
    mnt="$WORK/ss"; mkdir -p "$mnt"
    if [ -n "$ss" ] && ifuse --documents "$ss" "$mnt" 2>>"$LOG"; then
        cp -f "$OUT" "$mnt/Tolkara-$OUR_TAG.ipa" && sync && where="SideStore 的 Tolkara-$OUR_TAG.ipa"
        fusermount -u "$mnt"
    fi
fi
notify "$OUR_TAG 編譯完成，IPA 在$where。要安裝時告訴 Claude。" "iPad WoW：新版已編譯好"
