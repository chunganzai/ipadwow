# autobuild：上游出新版就自動編譯 zhTW 版 IPA

systemd user timer `ipad-autobuild.timer`，每天 10:00、22:00 執行 `autobuild.sh`（電腦關機時錯過的，開機後會補跑）。

流程：
1. 查 `jklock/wolkaraforever` 最新的正式 release，和上次編譯的版本比對（記在 `~/.local/state/ipadwow-autobuild/last-built`）
2. 有新版：在上游標籤上 cherry-pick fork 標籤 `v1.0.21-zhtw3` 的最後五個 commit（zhTW 下載語言、瀏覽器登入接受 zhTW、Region Taiwan 走 KR 登入、自動選最快的下載伺服器、測速結果寫入 `tolkara-cdn.log` 並在下載卡住時換伺服器）。上游從 v1.0.21 之後的主線開始，IPA 預設含根憑證、輸出路徑也修好了，所以不用再套那兩個修改；萬一上游改掉根憑證的預設，就停下來通知
3. 推送 `<版本>-zhtw` 標籤到 fork，用**該標籤裡的** `release.yml` 雲端編譯；macos-26 runner 排不到時，自動 rerun 最多 6 次
4. 下載 IPA → 檢查有根憑證和 zhTW → **刪除 GitHub release**（標籤保留）→ 存成 `ipa/WolkaraForever-<版本>-zhtw-unsigned.ipa`
5. iPad 有接上電腦的話，順便複製到 SideStore 的 Documents
6. 桌面通知。**不會自動安裝**，要在 iPad 上 SideStore → My Apps → ＋ 安裝

指令：
- `autobuild.sh --status`：上次編譯的版本、上游最新版、最近的 log
- `autobuild.sh --force <上游標籤>`：強制重新編譯某個版本
- log：`~/.local/state/ipadwow-autobuild/autobuild.log`
- 停用：`systemctl --user disable --now ipad-autobuild.timer`

zhTW 修改套不上（衝突）、編譯失敗、檢查不通過時，會跳出失敗通知，需要手動處理。
