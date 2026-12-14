# SFOS 1.1

[English](README.md) · **Tiếng Việt** · [SF Kernel](https://github.com/assnssters/sf-kernel/blob/main/README.vi.md) · [SF Desktop](https://github.com/assnssters/sf-desktop/blob/main/README.vi.md)

SFOS cung cấp hệ thống tệp gốc amd64 dựa trên [Ubuntu Base 24.04.4 LTS](https://cdimage.ubuntu.com/ubuntu-base/releases/24.04/release/). Repo này tạo `build/sfos.ext4`. SF Kernel bổ sung trình khởi động, nhân hệ điều hành và tùy chọn đóng gói thành ổ raw có thể ghi qua USB hoặc IDE. Bạn chọn KDE Plasma và thư viện Windows khi biên dịch kernel.

## Biên dịch và khởi động

Đặt `sfos` và `sf-kernel` cạnh nhau. Cài [công cụ biên dịch kernel](https://github.com/assnssters/sf-kernel/blob/main/README.vi.md#biên-dịch-và-khởi-động) trên máy chủ. Trong thư mục `sfos`, chạy các lệnh sau bằng tài khoản thường.

```sh
sudo apt-get install make bash curl ca-certificates coreutils findutils tar gzip fakeroot e2fsprogs
make
make -C ../sf-kernel -j4 sfos DESKTOP=none WINDOWS=off
```

Tại `sfos#`, gõ `exit` trên tty1 để ghi dữ liệu và tắt máy. Lần chạy đầu tiên tạo bản sao trong `state/sfos/rootfs.ext4` của repo kernel. Các lần sau dùng lại ổ này, gồm cả gói đã cài và tệp của bạn. Đặt `SFOS_DIR` sang thư mục khác để tạo máy mới. `/tmp` nằm trong RAM.

Để dùng [ảnh phát hành sẵn](https://github.com/assnssters/sfos/releases/tag/v1.1.0), tải `sfos-v1.1.0-amd64.ext4.gz`, đối chiếu với `SHA256SUMS` rồi truyền đường dẫn tuyệt đối qua `SFOS_FS` trong lệnh biên dịch kernel. Công cụ có thể đọc trực tiếp tệp nén.

## Ảnh raw và tùy chọn desktop

Chạy trong thư mục `sfos` để dựng ảnh có desktop native, khởi động qua USB rồi chuyển sang IDE sau khi tắt máy.

```sh
make -C ../sf-kernel -j4 raw DESKTOP=native WINDOWS=win64
make -C ../sf-kernel raw-usb DESKTOP=native SF_GUI=1
make -C ../sf-kernel raw-run DESKTOP=native SF_GUI=1
```

Ổ nằm tại `../sf-kernel/state/raw/sfos-native.img`. Chọn đường dẫn `RAW_IMAGE` khác nếu cần tạo thêm ảnh. Ổ có ba phân vùng. SFOS nằm trên phân vùng thứ ba, có thể đọc ghi. [Cơ chế khởi động](https://github.com/assnssters/sf-kernel/blob/main/README.vi.md#ảnh-raw-cho-ổ-đĩa-và-usb) dùng BIOS EDD x86-64 kiểu cũ, đã chạy qua USB và IDE trên QEMU.

Để dùng KDE Plasma 6.6.7, cài [các gói Plasma](https://github.com/assnssters/sf-desktop/blob/main/docs/plasma.vi.md) trên Ubuntu 26.04 và chọn `DESKTOP=plasma` cho cả ba lệnh. Gõ `xstart` tại `sfos#`, mở Terminal từ panel và nhấn **Alt+Esc** để trở lại dòng lệnh. Khi dựng Plasma, công cụ tăng dung lượng bản sao mới của SFOS thêm 768 MiB.

`WINDOWS=off` bỏ các DLL Windows. `win64` cung cấp thư viện x64 với một số hàm từ mã nguồn Wine. `wow64` bổ sung ứng dụng dòng lệnh i386. Truyền ứng dụng của bạn qua `WIN_APPS` khi dựng ảnh rồi chạy từ `/Windows/Apps/`. Plasma dùng Qt và KDE cho các điều khiển Win32 x64 đã hỗ trợ.

## Gói phần mềm và lưu trữ

```sh
apt update
apt install -y file
file /bin/bash
dpkg --audit
exit
```

[Nguồn APT](overlay/etc/apt/sources.list.d/ubuntu.sources) bật kho `main` của `noble`, `noble-updates` và `noble-security`. APT kiểm tra chữ ký kho Ubuntu và mã băm của gói. [Cấu hình một người dùng](overlay/etc/apt/apt.conf.d/99sfos) dùng IPv4, tải gói với quyền root và tắt PTY hiển thị tiến độ, bản dịch cùng việc cài tự động gói khuyến nghị. Máy khách lấy địa chỉ qua DHCP. Các gói cần phiên systemd đầy đủ và việc nâng cấp cả bản phân phối chưa được xác minh.

[Script dựng ảnh](filesystem.sh) kiểm tra SHA-256 của Ubuntu Base, giữ chủ sở hữu, áp dụng [các tệp tùy chỉnh](overlay/), tạo hệ thống tệp bằng `mke2fs -d` và chạy `e2fsck -fn`. Script dùng `fakeroot` cho tài khoản thường và không cần mount. Ảnh ext4 mặc định có dung lượng 1 GiB, block 4 KiB, nhãn `sfos-root` và chỉ chiếm chỗ trên máy chủ khi ghi dữ liệu.

Dùng `make SIZE=2G` khi tạo ảnh mới để tăng dung lượng hoặc `make BASE=/path/to/ubuntu-base-24.04.4-base-amd64.tar.gz` nếu đã tải tệp nguồn. `make clean` xóa thư mục `build/` của SFOS, gồm cả ảnh gốc đã tạo. Danh sách phiên bản gói nằm trong `/var/lib/dpkg/status`, thông tin bản quyền nằm trong `/usr/share/doc/*/copyright`.
