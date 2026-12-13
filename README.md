# Mây OS 1

Mây OS là hệ thống tệp amd64 dựa trên [Ubuntu Base 24.04.4 LTS](https://cdimage.ubuntu.com/ubuntu-base/releases/24.04/release/). `make` tạo **`build/may.ext4`**. [SF Kernel](https://github.com/assnssters/sf-kernel) cung cấp đĩa khởi động riêng và gắn bản sao của ảnh này vào `/` qua virtio-blk trong QEMU. Có thể thay kernel và giữ nguyên các gói đã cài.

## Chạy từ bản phát hành

Trên Linux có Python 3 và QEMU x86-64, tải `may-os-v1.0.0-amd64.ext4.gz` từ [Mây OS v1.0.0](https://github.com/assnssters/may-os/releases/tag/v1.0.0) và `sf-kernel-v0.3.0-x86_64.tar.gz` từ [SF Kernel v0.3.0](https://github.com/assnssters/sf-kernel/releases/tag/v0.3.0). Mỗi bản có `SHA256SUMS` để kiểm tra trong từng thư mục tải xuống bằng `sha256sum -c SHA256SUMS`.

Nếu đặt hai gói cạnh nhau, chạy các lệnh sau.

```sh
tar -xzf sf-kernel-v0.3.0-x86_64.tar.gz
cd sf-kernel-v0.3.0-x86_64
./run.sh may ../may-os-v1.0.0-amd64.ext4.gz
```

Lệnh đầu tiên khởi động Mây OS sẽ giải nén ảnh vào `state/may/rootfs.ext4`. Dùng `exit` ở dấu nhắc `may#` để ghi dữ liệu và tắt máy. Lần sau, chỉ cần `./run.sh may`. Dùng `MAY_DIR=/đường/dẫn/tới/thư-mục` để chọn nơi lưu khác, kể cả khi đổi phiên bản kernel. `/tmp` nằm trong RAM.

## Dựng từ mã nguồn

Đặt `may-os/` và `sf-kernel/` cạnh nhau. Trong `may-os/`, cài các công cụ dựng filesystem trên Debian hoặc Ubuntu và chạy `make` với tài khoản thường.

```sh
sudo apt-get install make bash curl ca-certificates coreutils findutils tar gzip fakeroot e2fsprogs
make
```

[Makefile](Makefile) tải Ubuntu Base. [filesystem.sh](filesystem.sh) kiểm tra SHA256, giải nén với UID/GID gốc, áp dụng [`overlay/`](overlay/), dựng ext4 bằng `mke2fs -d` rồi chạy `e2fsck -fn`. Quá trình này dùng `fakeroot` khi chạy với tài khoản thường và không cần mount. Ảnh gốc có nhãn `may-root`, block 4 KiB và kích thước mặc định 1 GiB. Dung lượng trên máy chủ tăng dần theo lượng dữ liệu ghi vào ảnh.

- Dùng `make BASE=/path/to/ubuntu-base-24.04.4-base-amd64.tar.gz` để dùng tệp đã tải. SHA256 của nguồn là `c1e67ef7b17a6300e136118bd1dc04725009cb376c1aad10abcf8cd453628d58`.
- Dùng `make SIZE=2G` khi dựng mới để đổi dung lượng. Nếu đã có ảnh, xóa riêng `build/may.ext4` trước khi dựng lại. `make clean` xóa cả thư mục `build/` của Mây OS.
- Các gói Ubuntu giữ thông tin bản quyền trong `/usr/share/doc/*/copyright`. Danh sách phiên bản nằm trong `/var/lib/dpkg/status`.

Sau khi cài [công cụ dựng SF Kernel](https://github.com/assnssters/sf-kernel#biên-dịch-và-chạy-thử), chạy từ thư mục `may-os/`.

```sh
make -C ../sf-kernel -j8 may-image
make -C ../sf-kernel may
```

SF tạo `state/may/boot.img` từ `build/boot.bin` và `build/kernel.bin` của dự án kernel. SF chỉ sao chép `build/may.ext4` khi thư mục trạng thái chưa có `rootfs.ext4`. Để thử một ảnh mới mà vẫn giữ hệ thống cũ, chạy `make -C ../sf-kernel may MAY_DIR=state/may-thu`.

## Cài gói trong máy ảo

[`/sbin/may-init`](overlay/usr/sbin/may-init) mở `/bin/sh` với quyền root. Tại dấu nhắc `may#`, dùng APT và dpkg có sẵn trong Ubuntu Base.

```sh
apt update
apt install -y hello bc file
hello
echo '6*7' | bc
file /usr/bin/hello
dpkg -s hello
dpkg --audit
exit
```

Sau khi khởi động lại, `hello` in `Hello, world!` và `bc` vẫn dùng được. Để kiểm tra tự động trên một bản sao tạm, chạy `make -C ../sf-kernel test-apt`. Bài thử cần kết nối Internet qua IPv4. Xem [log trong QEMU](https://github.com/assnssters/sf-kernel/blob/v0.3.0/docs/apt.log) và [ảnh console](https://github.com/assnssters/sf-kernel/blob/v0.3.0/docs/may.png).

### Phạm vi hỗ trợ

- [Nguồn APT](overlay/etc/apt/sources.list.d/ubuntu.sources) bật `main` của `noble`, `noble-updates` và `noble-security`. APT kiểm tra chữ ký `InRelease` bằng Ubuntu archive keyring và mã băm của gói tải về. QEMU cấp mạng qua DHCP. Đồng hồ RTC của QEMU cần đúng giờ UTC để kiểm tra hạn của chỉ mục.
- [Cấu hình APT](overlay/etc/apt/apt.conf.d/99may) dùng IPv4, tắt PTY, bản dịch và cài tự động các gói `Recommends`. Các gói bắt buộc vẫn được cài. Trong môi trường một người dùng này, tiến trình tải gói cũng chạy với quyền root.
- Đã thử các tiện ích dòng lệnh trên SF Kernel với 896 MiB RAM và một CPU. Cài gói yêu cầu `systemd`, chạy dịch vụ nền và nâng cấp toàn bộ hệ thống chưa được kiểm chứng. Một số ứng dụng toàn màn hình cần terminal hỗ trợ nhiều tính năng hơn VGA của SF.
