# ipadwow CHANGELOG

在 iPad mini 8（iPadOS 27.0）上，用免費 Apple ID 加 External JIT 跑《魔獸世界永恆》（WoW Forever），透過 WolkaraForever（Tolkara）。
時間為台灣時間（UTC+8）。
文中 `<TEAM_ID>`、`<IPAD_APPLE_ID>`、`<GITHUB_USER>` 等代號的實際值，記在本機的 `PRIVATE.local.md`（不上 git）。

---

## 2026-12-04

### 個人版 v1.0.24-zhtw：上游 v1.0.24 加上原本的五個修改（12:49 編譯，12:54 安裝，✅ 13:03 進入遊戲）

- **上游 v1.0.22～v1.0.24 的重點**（v1.0.21 之後）：
  - 瀏覽器登入可以「保持登入」（#169），也可以記住遊戲密碼（#131）。
  - 新增 China 地區和簡體中文 zhCN（#161）；改地區時會一起改 Config.wtf 的 portal（#140）。
  - 內建插件目錄（#166）、省電模式（#138）、通話後恢復聲音（#120）、下載網路診斷（#119）、短暫鎖定螢幕後不中斷遊戲（#156、#157）。
  - IPA 預設含根憑證。
- **自動編譯失敗：** 12/03 22:02 和 12/04 10:07 兩次，因為上游加了 zhCN，我們的 zhTW 修改在 `WoWViewController.m` 和三個語系檔衝突。
- **手動解衝突：** zhTW 加在上游 zhCN 旁邊（下載語言選單、預設語言、啟動時的檢查、`WolkaraForeverConfig.m`、語系名稱）。另外，裝置語言是繁體中文（zh-Hant／TW／HK／MO）時預設選 zhTW；上游原本一律選 zhCN。其餘四個修改直接套用，沒有衝突。
- **推送被拒：** gh token 沒有 `workflow` 權限，而上游在 v1.0.21 之後改了 `.github/workflows`（新增 ci.yml、validate.yml，release.yml 改用他們自己的 `xcode-27` runner），所以帶有這些提交的標籤推不上 fork。
  - 解法：把結果壓成一個提交，接在 fork 已有的 `v1.0.21-zhtw3` 後面，沿用舊的 `release.yml`（macos-26）。`package_ipa.sh` 現在拒絕 `TOLKARA_SYSTEM_ROOTS=NO`，舊 workflow 會傳 NO，所以讓它略過這個檢查（一律含根憑證）。
  - fork 標籤 `v1.0.24-zhtw` 就是這個壓縮提交；完整的五個修改提交留在本機 `~/.cache/ipadwow-autobuild/wf` 的 `full-v1.0.24-zhtw` 分支。
- **編譯：** 第一次就成功（macos-26）。IPA 確認含根憑證、zhTW，bundle 仍是 `local.tolkara.app`（覆蓋安裝會保留遊戲資料）。GitHub release 已刪除。
  - `ipa/WolkaraForever-v1.0.24-zhtw-unsigned.ipa`（10,231,376 bytes）
  - 已複製到 SideStore Documents：`Tolkara-v1.0.24-zhtw.ipa`
- **autobuild 改版：** 修改改存成 `autobuild/patches/*.patch`，用 `git am -3` 套用，再用同樣的壓縮方式推送，不需要 `workflow` 權限。`last-built` 設為 v1.0.24。
- **安裝方式：** iPad 上 SideStore → My Apps → ＋ → 選 `Tolkara-v1.0.24-zhtw.ipa`。裝好後**完全關掉 Tolkara**（往上滑掉）再從 StikDebug 開。
- **安裝後驗證（12:54–13:03）：**
  - 安裝路徑換成新的，12:54 是全新啟動（`launched`），不是舊程式回到前景。外部 JIT 正常：1GB arena 可執行。
  - 設定都保留：`WoWRegion=kr`、`WoWLocale=zhTW`；Config.wtf 是 `portal "KR"`、textLocale／audioLocale `zhTW`；遊戲資料 54GB 還在。
  - 新版第一次檢查會**重新驗證全部檔案**：51GB 花了約 2.5 分鐘（12:54:16–12:56:52），實際下載只有 14KB，結果 `state=3 error=none`。
  - `tolkara-cdn.log` 測速正常：level3 1.2、kr 0.9、us 0.5、eu 0.4 MB/s → 用 level3。
  - 13:01 按 Play 開啟官方登入網頁 → 13:03:33 `callback accepted` → `handoff written` → 13:03:43 `the game is running`，**✅ 進入遊戲**。
- **「保持登入」（#169）✅ 成功：**
  - 13:06 在 Battle.net Login 選單開啟「Stay signed in」（log `stay signed in on`），按 Play 用網頁登入一次，13:07 進入遊戲。
  - 13:09 重開 Tolkara 按 Play：先要求 Face ID（`unlocking the kept sign-in` → 3 秒後 `kept sign-in unlocked`），接著在背景向保存的登入要啟動憑證（`browser opened: official sign-in page (kept session, not shown)`），1.3 秒後 `callback accepted`，13:09:20 進入遊戲。**不用開登入網頁、不用輸入驗證碼。**
  - 保存的登入在 Battle.net 結束該 session 之前都有效；關閉「保持登入」、停用實驗登入或「Clear sign-in data」會移除它。

### 個人版 v1.0.24-zhtw2：Tolkara 介面全部繁體中文（13:12 編譯，13:14 安裝，✅）

- **新增第六個修改**（fork 本機分支 `full-v1.0.24-zhtw` 的 `Personal build: Traditional Chinese (zh-Hant) app language`）：
  - 新增 `wolkaraforever/Shell/zh-Hant.lproj/Localizable.strings`：英文字串表的 **872 個字串全部翻成繁體中文**（台灣用語，例如插件、手把、開始遊戲），格式參數（`%@`、`%lu`、`%1$@`…）和英文版一致。
  - `WKLocalization`：新增 App 語言「繁體中文」（設定值 `zh-Hant`）。「系統預設」遇到 zh-Hant／zh-TW／zh-HK／zh-MO 會選繁體中文；簡體中文沒有字串表，維持退回英文。遊戲內觸控按鈕那一側（`AKHostLocalization.m`）也同樣處理。
  - App 語言第一次切成中文時，會詢問要不要把遊戲語言也改成 zhTW（和德文、法文的做法一樣）。目前遊戲已經是 zhTW，所以不會出現。
  - `overlay.map` 加入新字串表；`check_localization.py` 也檢查 zh-Hant：872 個字串和格式參數都和英文一致。
- 範圍：Tolkara 自己畫的介面，包括主畫面、設定、插件管理、觸控按鈕、效能資訊、登入選單、錯誤訊息。不包括遊戲本身（已經是 zhTW）、Battle.net 官方登入網頁，以及程式裡少數寫死、沒有放進字串表的英文（例如部分診斷畫面）。
- 編譯：做法和 zhtw 一樣（壓縮提交、舊 release.yml），第一次就成功。IPA 含根憑證和 `zh-Hant.lproj`（872 個字串），bundle 不變。GitHub release 已刪除。
  - `ipa/WolkaraForever-v1.0.24-zhtw2-unsigned.ipa`（10,256,637 bytes），SideStore Documents：`Tolkara-v1.0.24-zhtw2.ipa`
- **安裝後驗證：** 13:14:21 全新啟動（新的安裝路徑）。log 寫 `drawing the page in zh-Hant (繁體中文 — 系統預設)`：iPad 系統語言是中文，所以**不用手動切換就自動顯示中文**。以前同樣是「系統預設」，因為沒有中文字串表才退回英文。log 沒有任何 `has no zh-Hant string`（缺翻譯）紀錄。13:14:32 檢查更新 `state=3 error=none`（不用再重新驗證 51GB）。設定都保留：Region kr、WoWLocale zhTW。
- **autobuild：** `patches/` 現在有六個 patch。套用後會執行 `check_localization.py`：上游新版如果加了還沒翻譯的介面字串，該字串會顯示英文，並跳出通知提醒補翻譯。

### 個人版 v1.0.24-zhtw3：寫死在程式裡的英文也翻成中文（13:27 編譯，13:29 安裝，✅）

- **第七個修改** `Personal build: Traditional Chinese for hard-coded English`：
  - 新增 `TKZhHant.h/.m` 和對照表 `zh-Hant.lproj/Phrases.strings`（244 條），**在顯示到畫面時**才把英文換成中文。App 語言不是繁中時完全不動，**log 檔一律維持英文**（檢查狀態要靠英文 log）。
  - 套用的地方：
    - **所有彈出視窗**：攔截 `UIAlertController`／`UIAlertAction` 的建立，所以遊戲更新、插件、語音約 150 種錯誤訊息，不管從哪裡跳出來都會翻譯。
    - 啟動頁的狀態文字（`TKZhHantLabel`）。
    - 插件瀏覽的錯誤訊息。
    - **診斷頁**和各項診斷報告：主機診斷、載入器檢查、著色器測試等。
    - 啟動進度，例如「目前：載入 App 執行檔 · 12 s」。
  - 診斷頁和啟動進度屬於上游平台程式碼，改法是新增平台 patch `wolkaraforever/patches/0099-zh-hant-hard-coded-text.patch`，最後一個套用。
  - 不翻譯的：只能用命令列參數觸發的開發者測試，以及程式內部的計數鍵。
- **新工具 `autobuild/check_hardcoded.py`：** 掃描程式裡會顯示在畫面上的英文，列出對照表還沒翻到的部分。目前 0 筆。
- **自動編譯改成「先翻譯、再編譯」**（使用者要求，直到上游推出官方中文版為止）：
  - 套用修改後，`check_localization.py` 或 `check_hardcoded.py` 有任何未翻譯 → **停止，不編譯**，並發通知。
  - 推送前先在本機用 `apply.sh` 試套平台 patch，套不上也會停止。
  - 已在乾淨的 v1.0.24 上模擬整個流程，結果和本機分支完全相同。
- **編譯：** 第一次就成功。IPA 含根憑證、872 個介面字串、244 條對照表，翻譯模組也有編進程式。GitHub release 已刪除。
- **安裝後驗證：** 13:29:59 全新啟動，畫面是繁體中文。外部 JIT 正常；檢查更新 `state=3 error=none`。
- **清理舊版 IPA**（使用者要求只留最新版）：
  - iPad 的 SideStore Documents 刪除 6 個舊 Tolkara IPA，留下 `Tolkara-v1.0.24-zhtw3.ipa` 和 `StikDebug-3.2.2.ipa`。
  - 電腦的 `ipa/` 刪除 8 個舊版，留下 `WolkaraForever-v1.0.24-zhtw3-unsigned.ipa` 和 `StikDebug-3.2.2.ipa`。
  - 舊版都可以從 fork 的標籤重新編譯。

---

## 2026-12-03

### 第一次用 v1.0.21-zhtw3 更新（anzai、路由器同一層，10:21–10:29）

- **更新內容：** 遊戲版本沒變（1.60.1.71139，BuildConfig 不變），只有 CDN 設定換了（CDNConfig `3749c752…`）。Tolkara 要重新下載兩個索引檔：encoding 約 141MB、download 約 49MB，共約 190MB。遊戲檔案都已經有了，`download 0/0`，實際下載 0 bytes。
- **`tolkara-cdn.log`：**

  | 時間 | 測速（各 2MB） | 使用 | 結果 |
  |---|---|---|---|
  | 10:22 | kr 0.3、eu 0.2、level3 0.0、us 0.0 MB/s | kr.cdn | manifests 花 4 分鐘（10:22:06–10:26:09，約 0.8 MB/s）；10:27 App 切到背景，暫停在 verify |
  | 10:27 重開 | level3 **2.8**、us 0.4、kr 0.3、eu 0.2 MB/s | level3 | encoding 已暫存，download 索引約 65 秒（約 0.75 MB/s）；10:29:37 `complete`、`state=3 error=none` |

- **沒有 `cdn switch`：** 連線一直有資料、速度高於 32 KB/s，沒觸發換伺服器。
- **判斷：**
  - 10:22 四台伺服器**同時**都在 0.3 MB/s 以下，瓶頸在 iPad 到網際網路之間（anzai 的 Wi-Fi 連線或當時的對外網路），不是某一台伺服器，換伺服器也解決不了。
  - 12/01 16:30 同一層樓時，檢查只要 1.9 秒（每台都快）；今天同一層樓卻慢。同一個位置有時快、有時慢。
- **下一步：**
  - 確認 iPad 的 anzai 設定：低數據模式有沒有開、連的是 2.4GHz 還是 5GHz（附近 2.4GHz 網路很多）。
  - 確認 anzai 路由器是一般家用，還是插 SIM 卡的 4G/5G 路由器。12/01 系統紀錄裡 iPadOS 把 anzai 當成「計量連線」，通常只有熱點或 SIM 路由器才會這樣。
  - 下次慢的時候，在同一個位置用 Safari 開 speed.cloudflare.com 測速，同時從電腦測，分辨是 iPad 的 Wi-Fi 還是對外網路的問題。

---

## 2026-12-01

### 遊戲更新（1.60.1.71139）在 Region Korea 時卡在 manifests（12:51–13:41，✅ 已更新完成）

- 12:51 起 Region 是 `kr`，檢查更新一直停在 `phase=manifests progress=0/0`：13:08 那次等了 21 分鐘沒有進展。
- 原因：Tolkara 只用 CDN 清單裡第一台 HTTPS 伺服器。`kr` 清單第一台是 `kr.cdn.blizzard.com`，在家裡 Wi-Fi 上很慢（見下方測速）；`tw` 清單第一台是 `level3`。
- 13:35 改接手機網路後順利完成，13:41 檢查結果 `state=3 error=none`。

### 個人版 v1.0.21-zhtw2：Region Taiwan 走 KR 登入、自動選最快的下載伺服器（13:48 編譯）

- fork 標籤 `v1.0.21-zhtw2` = `v1.0.21-zhtw` 再加兩個 commit：
  - `BattleNetBrowser.m`：Region 是 Taiwan 時，瀏覽器登入改用 KR（`kr.battle.net` → `KR.actual.battle.net`），不會再出現 BLZ51901016。**Region Taiwan 登入尚未實測**，目前 iPad 仍設 Korea。
  - `Client.m`（`TKFastestCDN`）：每次檢查更新前，從官方清單的 HTTPS 伺服器加上 level3／us／kr／eu 四台，同時各下載同一個封存檔的前 2MB，選最快的一台下載，10 分鐘內同一個 CDN 設定沿用結果。
- 這版的測速結果寫不進 Tolkara 的 log（用 `dlsym` 找 `WKLogLine`，正式版找不到），只能從 iPadOS 系統紀錄（`idevicesyslog`）看。

### 家裡 Wi-Fi 下載慢：iPad 測速與訊號（14:10–16:35，調查中）

- **SideStore 安裝後要完全關掉 Tolkara 再開。** 只是切回前景的話，跑的還是背景裡的舊程式（log 寫 `home: back in front`，沒有 `launched`）。另外，安裝路徑（`/var/containers/Bundle/Application/<UUID>`）換了，就代表新版已經裝上；新舊版的版本號都是 `0.1 (1)`，分不出來。
- **16:20 系統紀錄裡的測速**（anzai，iPad 在和路由器不同的樓層），每台下載 2MB：

  | 伺服器 | 結果 |
  |---|---|
  | kr.cdn.blizzard.com | 10 秒只下載到 1.36MB，逾時（約 0.13 MB/s） |
  | level3.ssl.blizzard.com | 9.7 秒（約 0.2 MB/s） |
  | us.cdn.blizzard.com | 1.4 秒 |
  | eu.cdn.blizzard.com | 1.5 秒 |

- **電腦（同一台路由器）測同樣的四台，三種 DNS（路由器、1.1.1.1、8.8.8.8）都是 6～8.5 MB/s。** kr／us／eu 解析出來是同一批 Blizzard 機器（137.221.64.x），所以 iPad 上的快慢差別不在伺服器，而是每條連線的狀況。
- **iPad 的 Wi-Fi 訊號：** 在不同樓層時 RSSI **-82 dBm**（-67 以上才算好），iPadOS 也判定訊號弱，一直重新掃描，Wi-Fi 輔助會借用行動網路（連線被標成「計量」）。
- **檢查更新花的時間**（包含 4 台各下載 2MB 的測速）：不同樓層 12～13 秒，**同樓層 1.9 秒**。代表同樓層時短時間下載沒有問題。
- **過去每次更新的下載速度**（從 log 算，舊版只用一台伺服器）：完整安裝 46GB 平均 3.5 MB/s；有一次 1GB 平均 **0.59 MB/s**，卡住超過 20 秒 **9 次**；其他小更新 4.6～8.5 MB/s。慢的時候大多是下載到一半某條連線卡住，不是一路都慢。
- **使用者回報：** 跟路由器同一層時，更新還是很慢。目前遊戲沒有新的更新，無法重現，要等下一次遊戲更新時看 `tolkara-cdn.log`。
- **建議：** 更新時盡量在路由器同一層；iPad mini 可以用 USB-C 有線網路轉接頭；大型更新也可以用手機網路。

### 個人版 v1.0.21-zhtw3：測速寫入檔案、下載卡住時自動換伺服器（17:36 編譯，19:54 安裝）

- fork 標籤 `v1.0.21-zhtw3` = `v1.0.21-zhtw2` 再加一個 commit（`Client.m`）：
  - 測速結果、伺服器排序、換伺服器的紀錄，都寫進 Tolkara Documents 裡的 **`tolkara-cdn.log`**（超過 1MB 自動清掉重寫）。
  - 依測速排序伺服器。下載中的連線如果 **20 秒沒有資料**（上游是 30 秒），或 **30 秒後還不到 32 KB/s**，就換成排序裡的下一台，之後所有下載都用新的那台，並寫一行 `cdn switch:`。
- 編譯：第一次 GitHub 沒分到 macOS 機器（capacity constraints），自動取消；重跑第二次成功。IPA 確認含根憑證、zhTW、新的程式；GitHub release 已刪除。
- `autobuild/` 改成套用 `v1.0.21-zhtw3` 的最後五個 commit。
- 19:54 第一次啟動（不同樓層），`tolkara-cdn.log`：

  ```
  cdn probe: kr.cdn=0.0MB/s level3.ssl=0.0MB/s us.cdn=1.2MB/s eu.cdn=0.0MB/s -> using https://us.cdn.blizzard.com/tpr/wow (advertised https://kr.cdn.blizzard.com/tpr/wow)
  cdn order: us.cdn > kr.cdn > level3.ssl > eu.cdn
  ```

  （0.0 表示 10 秒內沒下載完 2MB。）
- **待驗證：** 下次遊戲更新時，在路由器同一層更新，接電腦讀 `tolkara-cdn.log` 和 `wolkaraforever.log` 的下載進度，看有沒有卡住、有沒有換伺服器、速度多少。

---

## 2026-11-29

### 瀏覽器登入成功 → BLZ51901016 → 地區改 Korea 後進入遊戲（12:05–，✅ 已解決）

- 帳號和驗證器的問題已經處理好，登入時密碼和驗證碼都通過了。
- 12:06 用瀏覽器登入（`tw.battle.net`）成功，log 顯示 `callback accepted`、`handoff written`。但遊戲接著連到 **`TW.actual.battle.net:1119`**，馬上斷線，出現 `ERROR_NETWORK_MODULE_SOCKET_CLOSED (1016)`（BLZ51901016）。
  - 原因：瀏覽器登入會照 Tolkara 的地區設定交出登入資料（`REGION=TW`），遊戲就改用 TW 的登入伺服器，不照 Config.wtf 的 `portal "KR"`。台灣帳號要走 KR 的登入伺服器，11/18 portal 設 TW 時也是同樣的 1016。
- **修法：** Tolkara 主畫面把 Region 從 Taiwan 改成 **Korea**（`wolkaraforever-config.json` 的 `WoWRegion` 變成 `kr`）。瀏覽器登入會改開 `kr.battle.net`，登入資料變成 KR，遊戲連 `KR.actual.battle.net` → ✅ **進入遊戲**。
  - 遊戲資料、portal `KR`、zhTW 都沒變。v1.0.21 改地區只改 Tolkara 自己的設定（上游 #140 之後才會連 Config.wtf 的 portal 一起改，改成 kr 也一樣是 KR）。
- **目前的登入方式：** LocalDevVPN → StikDebug → Enable JIT → Tolkara（Region = Korea、Battle.net Login (Experimental) = On）→ Play → 在官方網頁輸入帳號、密碼加驗證碼。不能用密鑰。

### 上游狀態與自動編譯（11/29 11:40）

- 上游最新的正式版仍是 v1.0.21。主線在 v1.0.21 之後多了 28 個 commit（到 11/25 為止），包括：IPA 預設含根憑證、修好 IPA 輸出路徑（#118）、下載網路診斷（#119）、通話後恢復聲音（#120）、瀏覽器登入可以記住遊戲密碼（#131）、省電模式（#138）、修好地區設定不會保存（#140）。主線仍然沒有 zhTW。
- 新增 `autobuild/`：上游出新的正式版時，自動套上 zhTW 修改、雲端編譯、下載 IPA、刪除 release，並發出通知，不會自動安裝。每天 10:00、22:00 檢查，說明見 `autobuild/README.md`。
  - 已在上游主線上測試套用 zhTW 修改，沒有衝突。
  - 實際執行一次，結果為 `no new release (v1.0.21)`，排程裡也能正常使用 GitHub 帳號。

---

## 2026-11-28

### 家裡 Wi-Fi 下遊戲更新很慢，手機熱點正常（調查中，已先改 DNS）

> 後續：12/01 測到 iPad 在不同樓層時 Wi-Fi 訊號只有 -82 dBm，同一台伺服器有的連線快、有的卡住；改 DNS 沒有差別。已在 v1.0.21-zhtw3 加入測速和卡住自動換伺服器，見 2026-12-01。

- **症狀：** 用家裡 Wi-Fi 從 StikDebug 開 Tolkara，如果需要更新，下載很慢；接手機熱點就正常。同一個 Wi-Fi 下，其他 App 的網速都很快。
- **log 證據**（Tolkara 的 `wolkaraforever.log`，用 ifuse 讀取）：
  - 11/27 05:30 更新 182MB：「manifests → indices」這步花了 2 分半（正常約 9 秒），下載約 **0.02 MB/s**；05:40 重開 Tolkara 後 **28 秒下載完**（6.5 MB/s）。
  - 11/18 20:52 下載 zhTW：前段 5.9 MB/s，20:58 停住，重開後恢復。
  - log 沒有記錄當時用的網路和連到的下載伺服器，所以無法直接確認。
- **已排除：**
  - **家裡網路本身：** 電腦（有線、同一台路由器）直接下載 tw 地區的下載伺服器，40MB 測試：level3 IPv4 11.1 MB/s、IPv6 10.5 MB/s；us.cdn IPv4 10.7 MB/s、IPv6 7.2 MB/s；改用 Google DNS 解析到的 level3 也有 10.9 MB/s。
  - **StikDebug 一直掛著：** debugger 沒放開（`still attached`）的那幾次，有的下載照樣 4.6 MB/s，和速度沒有對應關係。
- **推測原因：** Tolkara 一開始挑到慢的下載伺服器，之後整次下載都不換。tw 地區的下載伺服器是 `level3.blizzard.com`（maxhosts=8）和 `us.cdn.blizzard.com`。在家時 DNS 是透過路由器問 ISP，`level3` 會解析到台灣固網（AS9924）的機房。剛推出的更新檔，機房可能還沒存好，第一次下載就會很慢；手機熱點的 DNS 會分到不同的伺服器。
- **處理：** iPad 設定 → Wi-Fi → 家裡網路 ⓘ → 設定 DNS 從「自動」改成**手動**，伺服器改用 `1.1.1.1`、`8.8.8.8`。只影響這個 Wi-Fi，改回「自動」就能還原。
  - 注意：手動 DNS 不經過路由器，只能用名稱找到的內部裝置會找不到；用 IP 連（例如 NAS）不受影響。
  - Google DNS 解析到的 level3 仍是台灣固網的另一批機器（60.199.191.x），所以改 DNS 不一定能解決。
- **待驗證（下次更新時）：**
  - 速度正常 → 是 DNS 分配伺服器的問題，維持手動 DNS。
  - 還是慢 → 不換網路，完全關掉 Tolkara 後從 StikDebug 重開。重開就變快的話，代表是「一開始挑到慢伺服器」的問題；之後接上電腦看 log 再查。

### 登入失敗 BLZ51914400（14400）→ 更新到 v1.0.21 → 確認是帳號／驗證器問題（17:22–，未解決）

- **症狀：** iPad 遊戲內登入，帳號密碼驗證通過（SRP `ERROR_OK`、`authenticatorRequired=true`），送出驗證碼後馬上被拒，出現 `Status has no name. (14400)`（BLZ51914400）。連續好幾次都一樣。17:30 那次連驗證碼都還沒問，帳密一送出就被拒。
- **網路上的回報：** 其他 WoW Forever 移植專案（Android 版的 wow-forever-android #57、DS-Forever #95/#237、WoWForeverywhere #13）也有同樣的錯誤。這些專案的作者判斷，是 Battle.net 拒絕「未確認過的裝置」用遊戲內帳密登入，解法都是改成用瀏覽器登入。WolkaraForever 的 GitHub issue 裡沒有相關回報。
- **更新到 v1.0.21（21:50–23:00）：** 上游 v1.0.21 新增「Experimental Battle.net Login」，改用瀏覽器登入。
  - fork 標籤 **`v1.0.21-zhtw`**：以上游 v1.0.21 為基礎，套上原本的 IPA 輸出路徑、根憑證（`TOLKARA_SYSTEM_ROOTS=YES`）、zhTW 三個修改，沒有衝突。
  - 另外加一個修改：`WoW/BattleNetSession.m` 的瀏覽器登入有兩處語言檢查，原本只允許 enUS/frFR/deDE/esES，加入 `zhTW`。不改的話，中文版登入完會被拒。
  - 雲端編譯一次成功 → `ipa/WolkaraForever-v1.0.21-zhtw-unsigned.ipa`（10,078,002 bytes，含 `CompatibilityRootCertificates.plist`）。下載後立刻刪除 GitHub release，標籤保留。
  - IPA 放到 SideStore Documents（`Tolkara-1.0.21-zhtw.ipa`），從 SideStore My Apps ＋ 覆蓋安裝。`increased-memory-limit`、`get-task-allow`、遊戲資料 54GB、portal `KR`、zhTW 都保留。
  - 啟用方式：Tolkara 主畫面 **Battle.net Login (Experimental)** → Enable experimental login → I understand — enable → 按 Play，會開啟 Battle.net 官方登入網頁。
  - 瀏覽器登入網址依 Tolkara 的地區設定，目前是 `https://tw.battle.net/login/en/?externalChallenge=login&app=WoW`。
- **瀏覽器登入的限制：**
  - 登入網頁是 App 內嵌的 `WKWebView`，不是 Safari。**密鑰（Passkey）不能用**，會出現「無法建立密鑰」，因為 App 內嵌網頁要用 battle.net 的密鑰，App 必須有 battle.net 的 Associated Domains 授權，自己簽名安裝的 App 拿不到。只能用帳號、密碼加驗證碼登入。
  - 內嵌瀏覽器用的是 `nonPersistentDataStore`，每次開啟都不保留 cookie，對 Battle.net 來說每次都像一台新裝置。
- **瀏覽器登入也失敗：** 官方網頁顯示「無法用該資訊驗證帳號」，錯誤代碼 **BLZBNTTAS00000002**。依 Blizzard 官方說明，意思是登入伺服器收到的資料不正確：email、密碼或驗證碼錯誤，或驗證器和伺服器不同步。
- **交叉測試：**
  - iPad Safari（一般和無痕視窗）登入 `tw.battle.net/login`：同樣的錯誤。
  - 電腦瀏覽器無痕視窗：**同樣失敗**。
  - 電腦上 Lutris 的永恆版今天能登入，但 log 顯示是用 Battle.net 桌面版 App 之前存下的登入憑證（`usedToken="true"`），**沒有輸入帳密和驗證碼**，所以不能證明帳密和驗證碼是對的。
- **結論：** 只要真的輸入帳密和驗證碼，不管哪台裝置都會失敗。問題在**帳號或驗證器**這一端，和 iPad、Tolkara、網路、服務區都無關。
- **之後要做：**
  1. 先停止所有登入嘗試，避免被鎖更久。電腦上的 Battle.net 桌面版**不要登出**，它是目前唯一還能登入的地方。
  2. 檢查帳號信箱有沒有 Blizzard 的安全通知（密碼被改、帳號鎖定、可疑登入）。
  3. 確認手機 Battle.net App 的驗證器，是綁在要登入的這個帳號上。
  4. 依 Blizzard 官方建議重設密碼；還是失敗的話，透過客服申請移除驗證器，再重新綁定。
  5. 第一次只在電腦無痕視窗試登入。成功後，再到 iPad 的 Tolkara 試登入（瀏覽器登入或遊戲內登入都可以）。
- 參考：[Blizzard Support: BLZBNTTAS00000002](https://us.support.blizzard.com/en/help/article/12074)、[wow-forever-android #57](https://github.com/jaredgei/wow-forever-android/issues/57)、[WoWForeverywhere #13](https://github.com/YoruDev-Ryland/WoWForeverywhere/issues/13)

---

## 2026-11-22

### SideStore 刷新失敗：Apple 登入 session 過期，重新登入 503（07:54–08:10，已修好）

- **症狀：** 從 11/21 08:21 起，SideStore 每次刷新都失敗（捷徑自動跑的也是），錯誤為 `Your session has expired. Please log in. (code: 1100)`。App 本身沒到期（原到期日 11/26 11:41），所以遊戲照常能玩。
- **原因：** 從 2026-11-20 起，Apple 會拒絕 `X-MMe-Client-Info` 裡含有 `macOS;` 的登入請求。SideStore 因此沒辦法自動續 session，登出後重新登入會得到 HTTP 503（[SideStore#1745](https://github.com/SideStore/SideStore/issues/1745)、[#1646](https://github.com/SideStore/SideStore/issues/1646)）。
- **修法（SideStore Settings）：**
  1. User Customizations → 關掉 **On-Device Anisette** → 重開 SideStore。
  2. Anisette Servers → 選 `https://mac-ani.jkcoxson.com`。
  3. User Customizations → **Anisette Client Configuration** → 最底下的 REMOTE SERVER SYNC → 按 **Fetch** → 按 **Save as Overrides**。
  4. 最上面的 **Client Info**：把 `10.12.6;16G29` 改成 `26.6;25F84`（`macOS;` 也要改成 `Mac OS X;`），結果應為 `<MacBookPro13,3> <Mac OS X;26.6;25F84> <com.apple.AuthKit/1 (com.apple.akd/1.0)>`。User Agent 不動。按 **Save Overrides**。
  5. 強制關閉 SideStore，重開後登入，輸入雙重驗證碼。
  - **不要按 Reset to Defaults**，按了會變回 `macOS;`，又會被擋成 503。
  - 登入失敗時不要一直重試。
- **結果：**
  - 08:09 登入成功，SideStore 沿用原本的簽章憑證，沒有撤銷、也沒有重裝。
  - 08:10 Refresh All 成功，StikDebug、Tolkara、SideStore 三個 App 的到期日都延到 **11/29 08:10**。
- **注意：** 捷徑自動刷新失敗時不會通知（SideStore 通知已關閉）。以後如果發現到期日沒有往後延，先看 SideStore 的 ConsoleLogs 有沒有 code 1100。

---

## 2026-11-19

### SideStore 接手重簽：連線測試（尚未撤銷憑證）
- 目標：讓 iPad 自己每 7 天重簽，不用接電腦。免費帳號的簽名仍然 7 天到期，這點無法改變
- 查 SideStore 原始碼（develop，2026-11-06）確認：
  - 安裝未簽 IPA 時 bundle ID 會變成 `<原 ID>.<TEAM_ID>`，和 iloader 一樣 → 覆蓋安裝 Tolkara 會保留 49GB 遊戲檔
  - App ID 上的 increased-memory-limit 已由 iloader 開啟，SideStore 只新增、不會關掉功能 → 應該會保留（撤銷後要實測）
- **配對檔沒載入的原因**：`PairingFile_Lockdown.plist`、`PairingFile_RemoteRP.plist` 都在，但 SideStore 沒有設定「偏好協定」，啟動時兩個都不載入（log：`pairing file not loaded`）
  - 兩個檔原本都同時含 Lockdown 和 RP 欄位，手動匯入時會出現 ambiguous 錯誤。已拆成各自只含一種欄位（原檔備份在本機 `private-backup/`，不上 git）
  - 設定方式：Settings → Advanced Settings → Pairing File Management → **長按**卡片標題 → Set as Preferred（點一下只會進入檔案內容頁）
- **Lockdown 在 iPadOS 27 不能用**：`no ipsec interface (required for lockdown on iOS 26.4+)`，LocalDevVPN 只提供 utun
- ✅ 改用 **Remote Pairing** 後連線成功：`tunnel_create_rppairing succeeded`、`connection test SUCCEEDED`
- Tolkara 和 StikDebug 的 IPA 已放到 SideStore 的 Documents（`Tolkara-zhtw.ipa`、`StikDebug-3.2.2.ipa`），撤銷憑證後可以直接從 SideStore 安裝
- 定期重簽：不用 SideStore 的到期通知（使用者決定），確認可行後改用捷徑自動化定期執行 SideStore 的 **Refresh All Apps** 動作（原始碼 `RefreshAllAppsIntent`）

### SideStore 接手完成（11:40–11:45）
- 電腦上的自動重簽停用：`systemctl --user disable --now ipad-resign.timer`。**之後不要再用 iloader 簽這台 iPad**，否則會撤銷 SideStore 的憑證
- SideStore → Settings 的 **Action Required**（Active signing certificate pending）→ 點下去 → **Revoke and Resign Now** → 擴充功能選 **Remove App Extensions** → SideStore 用新憑證重裝自己後自動關閉，重開後警示消失
  - 移除擴充功能的原因：免費帳號的上限是 3 個 App 加上擴充功能；捷徑用的 Refresh All Apps 在主程式裡，不受影響
- 在 SideStore 的 My Apps 按 ＋，安裝 `StikDebug-3.2.2.ipa` 和 `Tolkara-zhtw.ipa`
- 驗證結果：
  - 到期日：StikDebug、Tolkara 都是 11/26 11:42，由 SideStore 簽名
  - Tolkara 的 `increased-memory-limit`、`get-task-allow` 都在
  - 遊戲資料 53GB 保留，`portal "KR"`、`textLocale/audioLocale "zhTW"` 沒變
  - StikDebug 的 `pairingFile.plist`、scripts 都在
- ✅ 遊戲更新完成後，從 StikDebug 開遊戲可以進入
- ✅ SideStore → My Apps → **Refresh All** 成功：到期日從 11/26 11:42 更新成 11:54，**不用接電腦**
- 定期重簽改用捷徑自動化（特定時間，每週 2～3 次，立即執行）：
  1. 設定 VPN → LocalDevVPN → 連線（清單裡沒有的話改用「打開 App」→ LocalDevVPN）
  2. 等待 3 秒
  3. SideStore「Refresh All Apps」
  - Refresh 可能需要 SideStore 在前景，iPad 鎖定時可能跑不完，所以排在常用 iPad 的時段
  - 萬一過期：打開 SideStore 手動按 Refresh All 就能恢復
- ✅ 捷徑自動化設定完成，手動執行一次成功：到期日更新成 11/26 11:56

---

## 2026-11-18

### 目前狀態
- ✅ WolkaraForever v1.0.17 已裝到 iPad，名稱顯示為 **Tolkara**，bundle `local.tolkara.app.<TEAM_ID>`
- ✅ 簽名內含 `com.apple.developer.kernel.increased-memory-limit = true` 和 `get-task-allow = true`
- ✅ 從 StikDebug 啟動，JIT 成功。log 顯示 `arena was reserved at launch`，大小 1 GiB
- ✅ 設定：Game Edition = Forever（`wowf`）、Region = **Taiwan（`tw`）**、Language = English（enUS）
- ✅ 遊戲下載完成（16:18，iPad 上約 49GB，檢查 `error=none`）
- ✅ 按 Play 後遊戲能啟動到登入畫面；可用記憶體約 **11.7GB**（遊戲顯示 11.5 GB System Memory），記憶體權限有生效
- ✅ **Battle.net 登入成功**（約 20:00）：含根憑證的 IPA + `portal "KR"` + 手動輸入驗證器代碼
- 🎯 目標達成：iPad 上可以操作登入 Battle.net，已進到角色列表
- ✅ 自動重簽：見下方「自動重簽工具」
- ✅ **繁中介面**（21:22 確認）：zhTW 語言檔下載完成，介面和語音都是中文

### 測試 SideStore 每夜建置版自動重簽（21:27–21:36，暫停）
- 用 iloader「SideStore（每夜建置版）」安裝（版本號 0700），沿用舊的 App ID（可用 App ID 還有 6/10）。App 名額 3/3 用滿
- **進展**：On-device anisette 這次成功（之前是 -45063）；帳密和 Apple ID 兩步驟驗證都通過，有抓到團隊
  - 第 1 次 -22421：發生在輸入兩步驟驗證碼之後，推測是驗證碼過期或打錯；第 2 次就成功了
- **卡在憑證**：帳號上只有 1 張 iOS Development 憑證（iloader 的），SideStore 要求撤銷它、換成自己的
  - 撤銷的話，iloader 簽的 StikDebug、Tolkara 會失效，要改由 SideStore 重裝接管；之後不能再混用 iloader，否則會互相撤銷
  - 未知：SideStore 簽的 Tolkara 還有沒有 increased-memory-limit
  - **使用者選擇取消**，憑證和 2 個 App 都沒變（iloader 憑證管理頁確認）
- 配對檔：SideStore 會自己刪掉舊檔名 `ALTPairingFile.mobiledevicepairing`。從檔案選 `PairingFile_RemoteRP.plist` 匯入時被拒：`The pairing file format is ambiguous`（同時含 RP 和 Lockdown 資料），要另外做只含其中一種的檔案
- SideStore 目前留在 iPad 上，未登入。要繼續測的話：撤銷憑證 → 在 SideStore 重裝 StikDebug、Tolkara → 檢查記憶體權限；失敗就用 iloader 重簽救回

### 一鍵啟動捷徑（21:10，待測）
- 需求：從主畫面點一下就開遊戲，不用每次進 StikDebug
- 不需要 JIT 的方式不存在；Tolkara 自己開 JIT 的「Developer service」模式要 Network Extension 權限，只有付費帳號能用
- 免費帳號做法：StikDebug 3.2.2 有捷徑動作 `EnableJITIntent`（Enable JIT，參數 App），也支援網址 `stikjit://enable-jit?bundle-id=…&script-name=…`
- 捷徑檔要在 Mac 上簽名才能匯入，所以要在 iPad 上手動建立，步驟見 `SHORTCUT.md`
- zhTW 下載 20:58 卡住（網路沒有回應），重開後 21:07 從剩下的 3.03GB 接著下載

### 重開遊戲閃退 → 語言被同步成 zhTW（20:11）
- 現象：從 StikDebug 開、按 Play 後約 5 秒遊戲自己結束（`World of Warcraft Forever has closed`），JIT 和記憶體都正常，沒有當機紀錄
- 原因：第一次登入後 `Config.wtf` 的 `textLocale`、`audioLocale` 從 `enUS` 被改成 `zhTW`（推測是同步了帳號在電腦版的設定），但 iPad 只下載了 enUS 語言檔
- 處理：Tolkara 關閉後改回 `enUS`（portal `KR` 不動），原檔備份在 scratchpad

### 文字改繁體中文（20:15–20:18）
- 需求：文字用繁中、語音維持英文
- WolkaraForever 下載和遊戲本身支援 zhTW，但 UI 選單和 `wolkaraforever-config.json` 的驗證只允許 enUS/frFR/esES/deDE
- fork 修改（標籤 **`v1.0.17-zhtw`**，基於 `v1.0.17-roots`，同樣含根憑證）：
  - `WoW/WoWViewController.m`：選單、預設語言、語言名稱清單加入 `zhTW`
  - `Shell/WolkaraForeverConfig.m`：`WoWLocale` 允許 `zhTW`
  - `Shell/{en,fr,de}.lproj/Localizable.strings`：加 `locale.zhTW`
- 雲端編譯一次成功 → `ipa/WolkaraForever-v1.0.17-zhtw-unsigned.ipa`（10,013,229 bytes）；GitHub release 下載後已刪除
- 用 `resign/` 的 iloader 自動化覆蓋安裝，49GB 遊戲檔、portal KR 保留，到期 11/25 20:18
- `resign/apps.conf` 改用 zhtw 版 IPA
- 20:53 iPad 上開始下載 zhTW（驗證總量約 51GB）；`wolkaraforever-config.json` 已是 `WoWLocale: zhTW`
- **決定（20:58）：文字和語音都用中文**，`Config.wtf` 維持 `textLocale/audioLocale "zhTW"`，不改回英文語音
- 21:17 zhTW 下載完成（`error=none`，沿用 47GB、實際讀取約 1.3GB 驗證）
- ✅ 21:22 進遊戲確認介面是繁體中文

### 不透過電腦重簽的可能性（評估，20:10）
| 方式 | 可行性 | 說明 |
|------|--------|------|
| SideStore（iPad 上自己重簽） | ⚠️ 目前不行 | 唯一的「免費帳號 + 不用電腦」正規做法；但 0.7.0 在這台 iPad 登入失敗（-45063 / 401）。可試 iloader 的「SideStore（每夜建置版）」看是否已修好；SideStore 會佔第 3 個 App 名額（剛好 3 個） |
| LiveContainer | ❌ 不建議 | Tolkara 需要自己的記憶體權限和 JIT，49GB 資料也在自己的容器裡，放進 LiveContainer 不適用；而且 LiveContainer 本身仍要重簽 |
| 付費 Apple Developer（US$99/年） | ✅ 可行 | 簽一次可用 1 年，但簽名當下仍需電腦（iloader）；見 `APPLE-DEVELOPER-ENROLL.md` |
| 第三方簽名服務 / 企業憑證 | ❌ 不建議 | 常被撤銷、需交出 Apple ID 或 IPA，也不一定支援 increased-memory-limit |
- 結論：免費帳號下目前仍需電腦，靠 `resign/` 自動重簽 + 提醒；SideStore 修好後可再試

### 自動重簽工具（20:05）
- 新增 `resign/`：每小時（systemd user timer `ipad-resign.timer`）檢查 iPad 上 App 的簽名到期日
  - 剩 2 天內且 iPad 有接 → 自動操作 iloader 視窗匯入 IPA 重簽，並確認新到期日
  - iPad 沒接 → 桌面通知提醒；做不到（螢幕鎖定、iloader 沒登入）也會通知原因
- 實測 `resign.py --force`：StikDebug、Tolkara 都在 1 分鐘內重簽成功，到期日延到 11/25 20:06；配對檔、49GB 遊戲檔、portal KR、記憶體權限都保留
- 原本想用 iloader 底層的 `isideload` 寫指令列工具，但安裝 Rust 被自動模式擋下，先用操作視窗的方式
- 詳見 `resign/README.md`

### 下載完成後到登入（19:30–19:56）
- **第一次 Play 失敗的原因：** 當時的 Tolkara 是從主畫面直接開的，log 裡沒有 `arena was reserved at launch`，等於沒有 JIT
  - 一定要走 LocalDevVPN → StikDebug → Enable JIT → 點 Tolkara；LocalDevVPN 要保持連線
  - 從 StikDebug 開之後 JIT 正常，遊戲進到登入畫面
- **記憶體：** `external-jit-diagnostics.log` 這版沒有 `budget=` 行，改看 `memory checkpoint … available=11779356088`（約 11.7GB）和遊戲 `Logs/gx.log` 的 `11.5 GB System Memory`
- **登入錯誤 BLZ51901016**（`ERROR_NETWORK_MODULE_SOCKET_CLOSED (1016)`）：連上 `TW.actual.battle.net:1119` 後約 0.6 秒被斷線
  - 原因一（推測）：官方 workflow 用 `TOLKARA_SYSTEM_ROOTS=NO` 編，IPA 不含根憑證；上游 `docs/IPHONE.md` 寫 Forever 要用含根憑證的版本才能登入
    - 修法：fork 的 `wolkaraforever/tools/package_ipa.sh` 加 `export TOLKARA_SYSTEM_ROOTS=YES`，標籤 **`v1.0.17-roots`**，雲端編譯一次成功
    - 產物 `ipa/WolkaraForever-v1.0.17-roots-unsigned.ipa`（10,013,075 bytes，內含 `CompatibilityRootCertificates.plist`）
    - 下載後**立刻刪除 GitHub release**，因為這版含 runner 的公開根憑證，不適合公開散布（標籤留著）
    - 用 iloader「匯入 IPA」覆蓋安裝：同 bundle ID，**49GB 遊戲檔保留**，`increased-memory-limit` 仍在
    - 只換這個之後，同樣出現 1016 → 不是唯一原因
  - 原因二：portal 設錯。iPad 的 `_forever_/WTF/Config.wtf` 是 `SET portal "TW"`，但電腦上（Lutris）能登入的 Forever 是 **`SET portal "KR"`**（台灣帳號走 KR 登入伺服器）
    - 修法：Tolkara 完全關閉後，用 ifuse 把那一行改成 `"KR"`，其他設定不動；原檔備份在 scratchpad
    - 上游文件說 beta 用 `portal "test"`，但以本帳號實際可用的值為準
- **portal 改 KR 之後：** 帳號密碼驗證通過（`SRP … ERROR_OK`、`authenticatorRequired=true`）
  - 第 1 次：等手機核准約 1 分鐘逾時 → `Fatal login error (325)`
  - 第 2 次：輸入驗證碼被拒 → `(14400)`，推測代碼錯誤或過期
  - **遊戲登入時手機不會跳出核准通知**，要自己打開 Battle.net 驗證器，把畫面上的代碼（Battle.net 驗證器通常 8 碼）在代碼快更新前輸入 → 成功
- 下載語言只有 enUS，所以 iPad 維持 `textLocale/audioLocale "enUS"`（電腦上是 zhTW）

### 安裝方式（和原規劃不同）
- **SideStore 在 iPad 上無法登入 → 已刪除，改用電腦上的 iloader 安裝全部 App**
  - On-Device Anisette：`ADIProvisioningStart failed (Pending ADI session (-45063))`
  - 遠端 anisette（mac-ani.jkcoxson.com、ani.stikstore.app）：`Apple PTM/TK endpoint returned HTTP 401`
  - 同一個 Apple ID 在 iloader 能登入，所以判斷是 SideStore 0.7.0 的問題。2026-10 起 SideStore GitHub 有大量登入失敗回報（-80045、-80046 等）
  - 曾匯入自訂伺服器清單 `anisette-servers-ipad.json` 到 SideStore Documents，無效
- **iloader v2.4.1**：「匯入 IPA」會自動加上 increased-memory-limit，所以**不需要 GetMoreRam**
  - 舊版二進位備份在 `~/.local/bin/iloader.v2.3.9.bak`。實際上舊檔已自動更新成 2.4.1，兩個檔案內容相同
  - Anisette 伺服器：Jkcoxson；iPad 用 Apple ID：<IPAD_APPLE_ID>（Team `<TEAM_ID>`）

### iPad 上的 App（免費帳號 3 個名額，目前用 2 個）
| App | 來源 | Bundle |
|-----|------|--------|
| LocalDevVPN | App Store，不佔名額 | `com.jkcoxson.LocalDevVPN` |
| StikDebug 3.2.2 | iloader 匯入 IPA | `com.stik.stikdebug.<TEAM_ID>` |
| Tolkara（WolkaraForever v1.0.17） | iloader 匯入 IPA | `local.tolkara.app.<TEAM_ID>` |

### StikDebug 配對檔
- iloader「管理配對檔案 → 放入」後，StikDebug 的 Documents 仍是空的
- 改為手動：把 SideStore Documents 裡 iloader 產生的 `PairingFile_RemoteRP.plist`（同時含 lockdown 和 RP 欄位），用 `ifuse --documents` 複製成 StikDebug 的 `pairingFile.plist`
- 之後 StikDebug 開啟沒有錯誤

### WolkaraForever 使用要點
- 啟動流程：LocalDevVPN 連線 → StikDebug → Enable JIT → 長按 Tolkara 選 Assign Script → **universal.js** → 點 Tolkara 啟動。不要從主畫面直接開
- 下載語言選單只有 enUS、frFR、esES、deDE。程式碼支援 zhTW，但 UI 沒開放
- 地區有 Europe、Americas、Korea、Taiwan 四個
- 第一次的按鈕是 **Install**，下載完會變 **Play**

### 其他
- iPad 內容讀取方式：`ifuse --documents <bundle> <mount>`，App 列表和權限用 `ideviceinstaller -l -o list_user -o xml`
- 電腦螢幕鎖定時，iloader 的 GUI 自動操作會中斷，需要使用者解鎖

---

## 2026-11-17

### GitHub 雲端編譯 IPA
- 登入 `gh`（帳號 <GITHUB_USER>），fork `jklock/wolkaraforever` 到 https://github.com/<GITHUB_USER>/wolkaraforever ，並開啟 Actions
- 官方 workflow「Experimental IPA (manual)」（`release.yml`）有 bug：
  - `package_ipa.sh` 會 `cd build/platform`，IPA 產生在 `build/platform/Tolkara-unsigned.ipa`
  - 但 Publish 步驟在根目錄找 `Tolkara-unsigned.ipa` → `no matches found`
- 修法：不改 workflow，因為那需要 gh token 的 `workflow` scope，而 device-flow 授權逾時了
  - 在 v1.0.17 上加一個 commit，修改 `wolkaraforever/tools/package_ipa.sh`，編完把 IPA 複製回根目錄
  - 打上標籤 **`v1.0.17-ipa`** 並 push
  - 用 `gh workflow run release.yml -f tag=v1.0.17-ipa`
  - 失敗留下的空 release `v1.0.17` 已刪除
- `macos-26` runner 容量不足，好幾次出現 "job was not acquired by Runner … capacity constraints"
  - 用背景迴圈自動 rerun，第 5 次成功
  - 不改用 macos-15，因為編譯會檢查主機的 macOS 框架
- 產物：`Tolkara-unsigned.ipa`（9,894,277 bytes）
  - 本機存成 `ipa/WolkaraForever-v1.0.17-unsigned.ipa`，另外複製到 `~/下載/`
  - 編譯沿用官方 `TOLKARA_SYSTEM_ROOTS=NO`。如果之後登入出現憑證錯誤，改成 YES 重新編譯

### iPad 前置
- App Store 安裝 LocalDevVPN
- 先用 iloader 安裝 SideStore（後來刪除，見 11-18）
- 下載 StikDebug 3.2.2 IPA 到 `ipa/` 和 `~/下載/`

### 文件
- `IPAD-FREE-ROUTE.md`：免費 Apple ID 路線規劃，開頭加上「實作紀錄」
- `README.md`、`INSTALL-MAC.md`、`APPLE-DEVELOPER-ENROLL.md`：Mac 加付費帳號路線，目前用不到，當作備案

### PlayPort 與現有方法比較（2026-11-19 上網查證）

資料來源：[playportdev/playport](https://github.com/playportdev/playport)（README、`docs/DEVICE.md`）、[playport.dev](https://playport.dev/)、[v0.5.0 release](https://github.com/playportdev/playport/releases/tag/v0.5.0)、issue [#55](https://github.com/playportdev/playport/issues/55)、[#152](https://github.com/playportdev/playport/issues/152)

> ❗ **最大差異：PlayPort 不支援 WoW 永恆（Forever）。** v0.5.0 的 Battle.net 商店只列出正式版（Retail）、Classic、Classic Era、Classic Anniversary，所有頁面都沒有提到 Forever。目前玩的是永恆，所以 PlayPort **無法取代** Tolkara，只能拿來玩其他版本。

| 項目 | 現有方法（Tolkara） | PlayPort 0.5.0（2026-11-02） |
|------|-------------------|---------|
| 架構 | 原生載入 macOS arm64 版 WoW | Wine + FEX（x86→ARM 轉譯）+ Vulkan/DXMT，跑 **Windows 版** |
| 支援的 WoW 版本 | ✅ **永恆（Forever）** | 正式版、Classic、Classic Era、Classic Anniversary；❌ **沒有永恆** |
| 帳號需求 | 有永恆資格的帳號 | 正式版需要**有效訂閱**（遊戲登入時檢查） |
| 地區 | 選單有 Taiwan，但實際要改 `portal "KR"` 才能登入 | 有地區選單：US / Europe / Korea / **Taiwan**（預設跟手機地區）。台灣帳號能不能直接登入：未知 |
| 語言 | 要 fork 修改才有 zhTW（v1.0.17-zhtw） | 每個遊戲有語言選單，但官方沒列出有哪些語言；zhTW：未知 |
| 測試裝置 | ✅ iPad mini 8 實測可用 | 官方**只在一支手機上測過**（A19 Pro iPhone，iPhone18,4，12GB RAM）；**iPad 完全沒提到**。issue #152：iPad Pro M4 用 SideStore 裝 v0.5.0，JIT 檢查通過但遊戲無法啟動（記憶體權限沒開） |
| iPadOS 版本 | 27.0 ✅ | 已知可用：iOS 27.0；**27.2 不在已知可用清單**（StikDebug issue #471）。本機 iPadOS 27.0 ✅ |
| JIT 啟動 | 每次：LocalDevVPN → StikDebug → Enable JIT → 點 Tolkara | iOS 27：在「設定 › 隱私權與安全性 › 開發者模式」用配對碼**配對一次**，之後由 PlayPort 內建 JIT 幫手處理，LocalDevVPN 要連著；**每次不用開 StikDebug** ✅。issue #55 有人在 iOS 27.0.1 配對一直存不起來（逾時） |
| 簽名工具與記憶體權限 | iloader（自動加 increased-memory-limit）✅ | 官方表：AltStore Classic 2.2+ ✅、Impactor ✅、Xcode Personal Team ✅、SideStore 0.7.0 免費帳號 ❌（要配 GetMoreRam）。**iloader 不在表上**，但它會自動加權限，理論上可用 |
| 7 天重簽 | `resign/` 自動化 | 免費帳號一樣 7 天，要每週重簽（`resign/` 可沿用） |
| App 名額 | Tolkara 佔 1 個 | PlayPort 佔 1 個；內建 JIT 幫手不佔名額。和 StikDebug、Tolkara 一起用剛好 3/3 |
| 遊戲容量 | 永恆約 49GB（中文約 51GB），已在 iPad 上 | 正式版約需 **132GB** 可用空間、Classic 約 80GB、Classic Era 約 5GB；Battle.net 遊戲只能下載，**不能匯入現有檔案** |
| 效能 | 可用記憶體約 11.7GB | 官方測正式版：約 45 秒進登入畫面，野外 55–60 FPS；主城、團隊副本會更慢；發熱會降頻 |
| 封號風險 | Blizzard 不支援，風險自負 | 同樣不被 Blizzard 支援，第一次 Play 前要同意風險；不修改遊戲檔或記憶體中的程式碼 |
| 授權 | 上游授權見 repo | GPL-3.0-or-later |
| 費用 | 免費 | 免費 |

**決定（2026-11-19）：不支援永恆，先不用 PlayPort，繼續用 Tolkara。**

**結論：**
- 要玩**永恆**：繼續用 Tolkara，PlayPort 目前做不到
- PlayPort 唯一明顯的優勢是 iOS 27 上**不用每次開 StikDebug**。Tolkara 這邊可以用 `SHORTCUT.md` 的一鍵捷徑來補
- 如果之後想在 iPad 玩**正式版或 Classic**，可以試 PlayPort，但 iPad 不在官方測試範圍內，空間也要先清出來（正式版約 132GB）

**如果要測（玩其他版本時）：**
- 不要刪 Tolkara。PlayPort 會佔第 3 個 App 名額，SideStore 要先刪掉
- 用 iloader 裝 PlayPort，裝完檢查 increased-memory-limit 有沒有在簽名裡
- 測試重點：iPad mini 8 能不能配對、能不能啟動，地區選 Taiwan 能不能直接登入，有沒有 zhTW

### 實機照片（2026-11-19）
- `photos/login-screen.jpg`：iPad mini 8 上的 WoW Forever 登入畫面
- `photos/in-game-gadgetzan.jpg`：遊戲中（塔納利斯．加基森），角色名、聊天框、其他玩家名稱已打碼
