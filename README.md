# CachyOS KDE Plasma 6.8 Dotfiles (`Cool Graphite Glass`)

Bộ cấu hình tối giản tông lạnh **Cool Graphite / Nord** cho CachyOS + KDE Plasma 6.8 (Wayland), tập trung vào độ mượt, gọn mắt và hiệu suất làm việc.

## Có gì trong bộ dotfiles này?

### Giao diện & Panel
- **Color Scheme:** `CoolGraphiteDark` (`#121417` / `#16191d` / `#1b1f25`, accent xanh thép `#88a4bc`, chữ `#dce2ea`).
- **Plasma Style:** `CoolGraphiteGlass` — kính mờ không viền đen (ẩn 4 đường viền đậm của Breeze, tắt `ContrastEffect`, làm trong panel/dialog/tooltip và khung kéo snap/maximize).
- **Icon Theme (`scripts/build-icons.sh`):** lai từ `WhiteSur-icon-theme` (bản bold) — **chỉ lấy `status/` (Wi-Fi, Bluetooth, loa, pin…) và `places/` (folder xanh)**, kế thừa `breeze-dark,breeze,hicolor` để giữ 100% icon app gốc và **đã xóa toàn bộ logo Apple**.
- **Top Panel Polybar-style (`28px`, phẳng):**
  - Trái: logo Arch đơn sắc `#88a4bc` + Task Manager sạch (chỉ hiện app đang mở).
  - Giữa: ngày giờ tiếng Anh 1 dòng (`Tue, Dec 29 2026, 04:00 PM`, font `JetBrainsMono Nerd Font`).
  - Phải: widget QML riêng **`dev.workstation.polybarstats`** (`CPU % · RAM · Disk Free`) + System Tray.
- **Font:** UI `Open Sans` `11pt` (mượt tiếng Việt, giống Segoe UI), code/terminal `JetBrainsMono Nerd Font`. Đã bật `hintslight` + `rgb` + `lcddefault` trong `fontconfig`.

### Cửa sổ, Animation & Tiện ích KDE
- **Bo góc đồng nhất ~`5px`:** dùng decoration `Breeze` gốc của Plasma 6.8 (`BorderSize=None`, `OutlineOff`, `ShadowSmall`) — không nhảy px khi dùng `FocusFollowsMouse`, không lỗi bóng vuông.
- **Khoảng cách cửa sổ `5px`:** script KWin 6 `quicktile-gaps-3px` (cấu hình khe ngoài/trong **`5px`**).
- **Animation đồng bộ `300ms`:** `scale`, `slide`, `slideback`, `squash`, `fullscreen`, `fadingpopups` (cả vào lẫn ra đều `300ms`, giữ `WindowForceBlurRole` khi fade), và `kwin4_effect_geometry_change` (`OutQuart`, hỗ trợ kéo thanh tiêu đề lên đỉnh Maximize / kéo thụt xuống Unmaximize).
- **Blur mịn:** `[Effect-blur]` `BlurStrength=10`, `NoiseStrength=0`.
- **KRunner kiểu Spotlight (`Alt+Space`):** nổi giữa màn hình, tắt các plugin rác để tìm cực nhanh.
- **Spectacle:** kéo vùng chụp xong nhấn **`Enter`** là tự lưu file + tự copy vào clipboard + tự đóng (không bật popup).

### Terminal Workstation (Ghostty + Fish + FZF + Bat + Btop + Fastfetch)
- **Ghostty:** `Nord`, nền `#121417`, `opacity = 0.80` + blur, giữ thanh tiêu đề Breeze có đủ nút Minimize/Maximize/Close, copy khi bôi đen, scrollback `25000` dòng.
- **Fish Shell:** prompt 2 dòng kiểu Arch (`┌─ user at host in ~/path on branch ✓ 26-12-29 · 16:00:00` / `└─ ❯ `), tắt greeting (gõ `nf` để chạy `fastfetch`), bảng màu đồng bộ Cool Graphite.
- **FZF + Bat + Btop + Fastfetch:** preview file bằng `bat` (`Nord`), preview thư mục bằng `eza --tree`, `btop` nền trong suốt + phím vim, `fastfetch` tông cyan/white.

---

## Cách cài lại trên máy mới

```bash
git clone git@github.com:2vhoc/customize-cachyos-dotfiles.git
cd customize-cachyos-dotfiles
./install.sh
```

Sau khi `./install.sh` chạy xong:
1. Đăng xuất và đăng nhập lại 1 lần để `kwin_wayland` / `kglobalaccel` nhận đầy đủ phím tắt (`Ctrl+Alt+T`, `Alt+Space`) và `LC_TIME=en_US.UTF-8`.
2. *(Tùy chọn)* Gỡ Konsole nếu không dùng: `sudo pacman -Rns konsole`
3. *(Tùy chọn)* Ép blur cho app Qt thường (như Dolphin / System Settings): `yay -S kwin-effects-better-blur-dx`

---

## Lưu ý về 2 lớp Lock Screen trên CachyOS Plasma 6.8 (`glyph-sddm`)

Trên CachyOS Plasma 6.8 mặc định có **2 thành phần tách biệt**:
1. **Màn hình đăng nhập lúc bật máy:** **`plasma-login-manager`** (`plasmalogin.service`) — *không phải SDDM*.
2. **Màn hình khóa khi Sleep/Wake hoặc bấm `Meta+L`:** **`kscreenlocker`**.

Vì vậy:
- **Khuyên dùng (đồng nhất 100%, an toàn cho `steam-deckify`):** giữ nguyên `plasma-login-manager` rồi vào *System Settings → Login Screen → Apply Plasma Settings* để màn hình đăng nhập lẫn màn hình khóa sau khi sleep dùng chung 1 tông `CoolGraphiteDark`.
- **Tùy chọn nếu vẫn muốn dùng [`xCaptaiN09/glyph-sddm`](https://github.com/xCaptaiN09/glyph-sddm):** chạy script đi kèm:
  ```bash
  ./scripts/install-glyph-sddm.sh
  ```
  Script sẽ cài `sddm`, tải `glyph-sddm` vào `/usr/share/sddm/themes/glyph`, và chuyển `plasmalogin.service` sang `sddm.service`. Lưu ý: lúc **bật máy** sẽ là `glyph-sddm`, còn lúc **sleep rồi bật lại / `Meta+L`** vẫn là `kscreenlocker`.

---

## Phím tắt nhanh

### Hệ thống & KDE
| Phím tắt | Chức năng |
|---|---|
| `Ctrl+Alt+T` | Mở Ghostty |
| `Alt+Space` | Mở KRunner (Spotlight) |
| `Alt+Tab` | Cover Switch |
| `Shift + Kéo cửa sổ` / Kéo cạnh | Chia màn hình (tự cách `5px`) |
| `Enter` (trong Spectacle) | Lưu ảnh + copy clipboard + tự đóng |

### Ghostty
| Phím tắt | Chức năng |
|---|---|
| `Ctrl+Shift+D` / `Ctrl+Shift+E` | Chia dọc / chia ngang |
| `Alt+H/J/K/L` (hoặc mũi tên) | Di chuyển giữa các split |
| `Ctrl+Shift+Z` | Phóng to / thu lại split |
| `Ctrl+Shift+T` / `Alt+1..5` | Mở tab mới / chuyển tab 1–5 |
| `Ctrl+Shift+W` | Đóng split / tab |
| `Ctrl+Shift+K` | Xóa màn hình |
| `Ctrl+Shift+,` | Nạp lại config Ghostty |

### Fish Shell & Lệnh tiện ích
| Lệnh / Phím | Chức năng |
|---|---|
| `Ctrl+R` | Tìm lịch sử lệnh bằng `fzf` |
| `Ctrl+T` / `Alt+C` | Tìm file (preview `bat`) / nhảy thư mục (preview `eza`) |
| `nf` | Chạy `fastfetch` |
| `ff` | Tìm file bằng `fd + fzf` và mở trong `micro` |
| `fgrep [từ_khóa]` | Tìm nội dung bằng `rg + fzf`, highlight dòng bằng `bat` |
| `fkill` | Chọn tiến trình bằng `fzf` và `kill -9` |
| `ports` | Xem cổng TCP/UDP đang mở (`ss -tulpn`) |
| `mkcd <dir>` | Tạo thư mục và `cd` vào ngay |
| `extract <file>` | Giải nén `.tar.*`, `.zip`, `.7z`, `.gz`, `.bz2` |
| `sysinfo` | Tóm tắt nhanh máy, uptime, RAM, ổ đĩa |
