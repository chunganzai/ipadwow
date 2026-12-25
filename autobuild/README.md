# autobuild：上游出新版就自動編譯 zhTW 版 IPA

systemd user timer `ipad-autobuild.timer`，每天 10:00、22:00 執行 `autobuild.sh`（電腦關機時錯過的，開機後會補跑）。

流程：
1. 查 `jklock/wolkaraforever` 最新的正式 release，和上次編譯的版本比對（記在 `~/.local/state/ipadwow-autobuild/last-built`）
2. 有新版：在上游標籤上用 `git am -3` 套用 `patches/` 裡的 13 個修改（zhTW 下載語言、瀏覽器登入接受 zhTW、Region Taiwan 走 KR 登入、自動選最快的下載伺服器、測速結果寫入 `tolkara-cdn.log` 並在下載卡住時換伺服器、Tolkara 介面繁體中文、寫死英文的中文對照表，以及 0008–0013 的外接鍵盤與滑鼠修正：Enter 開啟聊天輸入卡以便注音選字、Shift 切換中英、中文送進遊戲聊天、滑鼠滾輪、左鍵即時點擊）。**先翻譯、再編譯**：`check_localization.py`（字串表）或 `check_hardcoded.py`（寫死的英文）發現未翻譯，就停止並通知，不會編譯；推送前也會先在本機試套平台 patch。這些 patch 是從 v1.3 匯出的（2026-12-24，原本是 v1.0.25）；上游 v1.0.24 起已內建 zhCN，zhTW 排在旁邊。萬一上游改掉根憑證的預設，就停下來通知
3. GitHub 的 gh token 沒有 `workflow` 權限，推送的提交不能更動 `.github/workflows`。所以把整個結果**壓成一個提交**，接在 fork 已有的 `v1.0.21-zhtw3` 後面，沿用它的舊 `release.yml`（macos-26），並讓 `package_ipa.sh` 忽略舊 workflow 傳入的 `TOLKARA_SYSTEM_ROOTS=NO`。完整（未壓縮）的分支留在本機 `full-<版本>-zhtw`。推送 `<版本>-zhtw` 標籤後雲端編譯；macos-26 runner 排不到時，自動 rerun 最多 6 次
4. 下載 IPA → 檢查有根憑證和 zhTW → **刪除 GitHub release**（標籤保留）→ 存成 `ipa/WolkaraForever-<版本>-zhtw-unsigned.ipa`
5. iPad 有接上電腦的話，順便複製到 SideStore 的 Documents
6. 桌面通知。**不會自動安裝**，要在 iPad 上 SideStore → My Apps → ＋ 安裝

指令：
- `autobuild.sh --status`：上次編譯的版本、上游最新版、最近的 log
- `autobuild.sh --force <上游標籤>`：強制重新編譯某個版本
- log：`~/.local/state/ipadwow-autobuild/autobuild.log`
- 停用：`systemctl --user disable --now ipad-autobuild.timer`

若之後 gh token 加了 `workflow` 權限（`gh auth refresh -h github.com -s workflow`），就可以改回直接推送完整提交、使用上游新的 `release.yml`（上游用的 `xcode-27` runner 是他們自己的，fork 用不到，要改成 GitHub 的 macOS runner）。

修改套不上時：在上游新標籤上手動解衝突，再用 `git format-patch <上游標籤>..HEAD` 重新匯出到 `patches/`。

zhTW 修改套不上（衝突）、編譯失敗、檢查不通過時，會跳出失敗通知，需要手動處理。
