# Help My Back 1.0 • Windows x64

Help My Back nhắc bạn đứng dậy đi lại sau mỗi 30 phút. Ứng dụng chạy nền trên Windows, hỗ trợ tiếng Việt và tiếng Anh, cho phép chọn chuông riêng và tùy chỉnh màn hình nghỉ.

## Cài đặt

Kho mã nguồn này không chứa bộ cài. Bạn có thể tự biên dịch theo hướng dẫn bên dưới hoặc xem [GitHub Releases](https://github.com/nnguyen53/Save-My-Back/releases) khi có bản phát hành.

Chạy Help-My-Back-Setup.exe để cài cho tài khoản hiện tại, hoặc giải nén toàn bộ Help-My-Back-Portable.zip và chạy HelpMyBack.exe. Giữ các DLL và thư mục con bên cạnh EXE. Chỉ mở một bản tại một thời điểm.

## Dùng hằng ngày

- Mở ứng dụng để bắt đầu 30 phút. Nút ↻ bắt đầu lại. Trong Cài đặt, nhập từ 1 đến 240 phút và nhấn Enter. Thay chu kỳ sẽ bắt đầu lại bộ đếm.
- Đóng hoặc thu nhỏ cửa sổ để chạy nền. Bấm biểu tượng chiếc lá ở khay hệ thống để mở lại. Bấm phải để tạm dừng hoặc thoát hẳn. Khởi động cùng Windows mặc định tắt.
- Cài đặt có thông báo Windows (mặc định), cửa sổ giữa màn hình, toàn màn hình hoặc chỉ chuông. Thông báo phụ thuộc cài đặt Windows. Nếu cửa sổ ứng dụng khác đang hoạt động phủ kín màn hình, chỉ phát chuông. Đồng hồ dừng khi khóa hoặc ngủ máy.
- Thông báo và chỉ chuông tự bắt đầu chu kỳ kế tiếp. Với cửa sổ nghỉ, chọn Đã đứng dậy, bấm Esc hoặc chờ hết giờ để bắt đầu lại. Nhắc sau 5 phút sẽ tạo lần nhắc mới. Thống kê tính số lần nhắc, kể cả khi nhắc lại, không xác nhận chuyển động.
- Âm thanh cho phép chọn MP3, WAV, OGG hoặc FLAC. Mỗi lần phát tối đa 15 giây. Dùng nút ▶ để nghe thử. Nếu tệp lỗi, ứng dụng thử chuông mặc định.
- Màn hình nghỉ hỗ trợ JPG, PNG, WebP, GIF và MP4 không tiếng. Thời gian nghỉ từ 5 đến 3600 giây. Chọn ảnh từ danh sách hoặc bật ngẫu nhiên. Dùng Xem trước để kiểm tra màu, cỡ và vị trí chữ. Chọn vị trí khác nhau để tránh chồng chữ. Bản xem trước tạm ngưng đếm giờ. Hiệu ứng nhòe cần tăng tốc đồ họa.
- Các tệp cá nhân được tham chiếu theo đường dẫn gốc. Giữ tệp ở vị trí cũ. Cả hai bản dùng chung %LOCALAPPDATA%\Help My Back (prefs.ini, history.db). Gỡ cài đặt giữ lại dữ liệu. Tắt tự khởi động trước khi di chuyển bản Portable.
- Chuyển ngôn ngữ ở nút VI/EN. Kéo phần số của widget để di chuyển.

## Biên dịch lại

Cần Windows x64, Python 3, Qt 6.8.3 MinGW, MinGW 13.1, CMake, Ninja và Inno Setup 6. Chạy PowerShell tại thư mục mã nguồn. Nếu đã có Qt, sửa đường dẫn trong các script tương ứng.

```powershell
python -m pip install --target .build/tools aqtinstall cmake ninja
$env:PYTHONPATH="$pwd\.build\tools"
python -m aqt install-qt windows desktop 6.8.3 win64_mingw -m qtmultimedia -O .build/qt
python -m aqt install-tool windows desktop tools_mingw1310 qt.tools.win64_mingw1310 -O .build/qt
python -m aqt install-qt windows desktop 6.8.3 win64_mingw -m qtimageformats --noarchives -O .build/formats
./build.ps1
./deploy.ps1
./test.ps1 portable
./package.ps1
```

Đặt Inno Setup ở .build/Inno hoặc sửa đường dẫn ISCC trong package.ps1. assets.py chỉ cần Pillow nếu tạo lại chuông và biểu tượng. Ảnh zen.png và night.png tạo bằng ImageGen. Thử nghiệm --test sử dụng thư mục tạm, tắt tiếng và ghi ảnh các màn hình trong thư mục hiện hành. --test --idle chạy 12 giây để đo tài nguyên.

## Thư viện

Qt 6.8.3 (LGPLv3, https://download.qt.io/archive/qt/6.8/6.8.3/single/), FFmpeg 7.1 (LGPLv2.1+, https://ffmpeg.org/releases/ffmpeg-7.1.tar.xz), MinGW-w64 và GCC Runtime. Các DLL liên kết động có thể thay thế bằng bản tương thích. Xem licenses, gồm COPYING3.LIB và COPYING3 trong gcc. SQLite thuộc phạm vi công cộng.
