# CachyOS KDE Plasma 6.8 Dotfiles (`Cool Graphite Glass`)

Bộ cấu hình tối giản tông lạnh **Cool Graphite / Nord** cho CachyOS + KDE Plasma 6.8 (Wayland). Chạy `./install.sh` trên máy mới sẽ tự cài đầy đủ dependencies và tái tạo đúng toàn bộ giao diện, animation, font, panel, terminal và tiện ích như máy gốc.

## Dependencies tự động cài khi chạy `./install.sh`

- **Gói chính thức (`pacman -S --needed`):**
  `ghostty`, `fish`, `cachyos-fish-config` *(nếu có trong repo)*, `inter-font`, `ttf-jetbrains-mono-nerd`, `ttf-opensans`, `fzf`, `eza`, `bat`, `ripgrep`, `fd`, `btop`, `duf`, `micro`, `fastfetch`, `spectacle`, `qt6-tools`, `gtk-update-icon-cache`, `unzip`, `p7zip`, `zstd`, `iproute2`, `git`, `python3`, `curl`, `wl-clipboard`.
- **Gói AUR (tự cài nếu có `yay` hoặc `paru`):**
  `kwin-effects-better-blur-dx`.
- **Icon upstream (tự tải & build bởi `scripts/build-icons.sh`):**
  `vinceliuice/WhiteSur-icon-theme` (bản bold, chỉ giữ `status/` + `places/`, xóa sạch logo Apple, kế thừa `breeze-dark,breeze,hicolor`).

## Có gì trong bộ dotfiles này?

### Giao diện & Panel
- **Color Scheme:** `CoolGraphiteDark` (`#121417` / `#16191d` / `#1b1f25`, accent xanh thép `#88a4bc`, chữ `#dce2ea`).
- **Plasma Style:** `CoolGraphiteGlass` — kính mờ không viền đen (ẩn 4 đường viền đậm của Breeze, tắt `ContrastEffect`, làm trong panel/dialog/tooltip và khung kéo snap/maximize).
- **Top Panel Polybar-style (`28px`, phẳng):**
  - Trái: logo Arch đơn sắc `#88a4bc` + Task Manager sạch (chỉ hiện app đang mở).
  - Giữa: ngày giờ tiếng Anh 1 dòng (`Tue, Dec 29 2026, 04:00 PM`, font `JetBrainsMono Nerd Font`).
  - Phải: widget QML riêng **`dev.workstation.polybarstats`** (`CPU % · RAM · Disk Free`) + System Tray.
- **Font:** UI `Open Sans` `11pt` (mượt tiếng Việt, giống Segoe UI), code/terminal `JetBrainsMono Nerd Font`. Đã bật `hintslight` + `rgb` + `lcddefault` trong `fontconfig`.

### Toàn bộ cài đặt Animation & KWin (`scripts/apply-kwin-animations.sh`)
Chạy tự động sau khi áp theme để đảm bảo không bị ghi đè mất thông số:

| Hạng mục | Cấu hình |
|---|---|
| `AnimationDurationFactor` | `1.0` |
| Mở / tắt app (`scale`) | `300ms`, `InScale=0.92`, `OutScale=0.92` |
| Kéo Maximize / Restore / Snap (`kwin4_effect_geometry_change`) | `300ms`, `OutQuart`, `CrossFade=false`, hỗ trợ kéo lên đỉnh / kéo thụt xuống |
| Thu nhỏ xuống taskbar (`squash`) | `300ms` (override user-local) |
| Chuyển Fullscreen (`fullscreen`) | `300ms` (override user-local) |
| Popup / menu (`fadingpopups`) | `300ms` vào / `300ms` ra, giữ `WindowForceBlurRole` |
| Chuyển desktop (`slide`) | `300ms`, `HorizontalGap=30` |
| Chuyển cửa sổ chồng (`slideback`) | Bật (`true`) |
| Hiệu ứng đã tắt | `diminactive`, `maximize`, `magiclamp`, `glide` |
| Blur (`Effect-blur` & `better_blur_dx`) | `BlurStrength=10`, `NoiseStrength=0`, `CornerRadius=5` |
| Bo góc & viền cửa sổ | `Breeze` gốc Plasma 6.8, `BorderSize=None`, `OutlineOff`, `ShadowSmall` (`45`) |
| Khoảng cách chia cửa sổ | `5px` (`quicktile-gaps-3px` + `[Tiling] padding=5`) |
| Alt+Tab / Focus / Night Color | `coverswitch` (`HighlightWindows=true`), `FocusFollowsMouse` (`100ms`), `NightColor=4600K` |
| Spectacle | Kéo vùng chụp → `Enter` tự lưu + copy clipboard + tự đóng |
| KRunner (`Alt+Space`) | Nổi giữa màn hình, tắt các plugin thừa |

### Terminal Workstation (Ghostty + Fish + FZF + Bat + Btop + Fastfetch)
- **Ghostty:** `Nord`, nền `#121417`, `opacity = 0.80` + blur, giữ thanh tiêu đề Breeze có đủ nút Minimize/Maximize/Close, copy khi bôi đen, scrollback `25000` dòng.
- **Fish Shell:** tự đặt làm shell mặc định, prompt 2 dòng kiểu Arch (`┌─ user at host in ~/path on branch ✓ 26-12-29 · 16:00:00` / `└─ ❯ `), tắt greeting (gõ `nf` để chạy `fastfetch`), bảng màu đồng bộ Cool Graphite.
- **FZF + Bat + Btop + Fastfetch:** preview file bằng `bat` (`Nord`), preview thư mục bằng `eza --tree`, `btop` nền trong suốt + phím vim, `fastfetch` tông cyan/white.

---

## Cách cài lại trên máy mới

```bash
git clone git@github.com:2vhoc/customize-cachyos-dotfiles.git
cd customize-cachyos-dotfiles
./install.sh
```
*(Muốn tự gỡ `konsole` không cần hỏi: `./install.sh --remove-konsole`.)*

Sau khi cài xong:
- Đăng xuất và đăng nhập lại 1 lần để `kwin_wayland` / `kglobalaccel` nhận đầy đủ phím tắt (`Ctrl+Alt+T`, `Alt+Space`), shell `fish` và `LC_TIME=en_US.UTF-8`.
- *(Tùy chọn)* Cài `xCaptaiN09/glyph-sddm` cho SDDM: `./scripts/install-glyph-sddm.sh`

---

## Lưu ý về 2 lớp Lock Screen trên CachyOS Plasma 6.8 (`glyph-sddm`)

Trên CachyOS Plasma 6.8 mặc định có **2 thành phần tách biệt**:
1. **Màn hình đăng nhập lúc bật máy:** **`plasma-login-manager`** (`plasmalogin.service`) — *không phải SDDM*.
2. **Màn hình khóa khi Sleep/Wake hoặc bấm `Meta+L`:** **`kscreenlocker`**.

- **Khuyên dùng (đồng nhất 100%, an toàn cho `steam-deckify`):** giữ `plasma-login-manager` rồi vào *System Settings → Login Screen → Apply Plasma Settings*.
- **Tùy chọn nếu vẫn muốn dùng [`xCaptaiN09/glyph-sddm`](https://github.com/xCaptaiN09/glyph-sddm):** chạy `./scripts/install-glyph-sddm.sh` (lúc bật máy là `glyph-sddm`, còn sleep/wake vẫn là `kscreenlocker`).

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
