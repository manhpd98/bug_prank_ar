# Bug Prank AR — Dự án Troll Bạn Bè đỉnh cao 🕷️✨

Dự án này là sự kết hợp giữa **Flutter** (Giao diện & Logic app) và **Unity 6** (Xử lý AR Face Mesh & Hiệu ứng Bug).

## 🚀 Cách Chạy Dự Án

### 1. Chuẩn bị Thiết bị
*   **Bắt buộc dùng điện thoại thật** (Android có hỗ trợ ARCore). Emulator không hỗ trợ Face Mesh.
*   Bật **Developer Options** và **USB Debugging** trên điện thoại.

### 2. Chạy từ Flutter
Mở terminal tại thư mục gốc của dự án (`bug_prank_ar`):
```bash
flutter pub get
flutter run --release
```
*(Dùng `--release` để có hiệu năng Unity tốt nhất).*

---

## 🛠️ Cách Thêm Model Bug Mới (vào Unity)

Nếu bạn muốn thêm con Gián, Bọ hay bất kỳ con gì khác:

1.  **Import Model**: Copy file `.fbx` (kèm texture/anim) vào thư mục `bug_ar_unity/Assets/Models/Bugs/`.
2.  **Cấu hình Rig**: Click vào model -> Inspector -> **Rig** -> Animation Type chuyển thành `Generic` hoặc `Humanoid`.
3.  **Tạo Prefab**:
    *   Kéo model vào Hierarchy.
    *   Add component `BugBehavior` vào model đó.
    *   Kéo ngược từ Hierarchy xuống Project (thư mục Prefabs) để lưu thành file `.prefab`.
4.  **Liên kết vào Controller**:
    *   Trong Scene, chọn đối tượng **AR Camera**.
    *   Trong component `BugARController`, kéo Prefab bạn vừa tạo vào ô tương ứng (ví dụ: `Cockroach Prefab`).
5.  **Export lại Thư viện**:
    *   Menu **File** -> **Build Settings**.
    *   Đảm bảo chọn **Android** và check **Export Project**.
    *   Click **Export** và chọn đích là thư mục `android/unityLibrary` trong dự án Flutter.

---

## 🌪️ Luồng Hoạt Động (Project Flow)

1.  **Flutter (UI)**: Khi bạn chọn một con Bug (ví dụ: Nhện), Flutter gửi lệnh qua Bridge:
    `UnityBridge.send("SelectBug", "spider")`
2.  **Unity (Bridge)**: Script `BugARController.cs` nhận lệnh và xóa các con cũ, chuẩn bị Prefab nhện.
3.  **AR Tracking**: Khi camera nhận diện được khuôn mặt (Face Mesh), Unity sẽ tự động "đẻ" (Instantiate) con nhện lên các tọa độ trên mặt bạn.
4.  **Hành động**:
    *   Nút **Attack**: Gửi lệnh Swarm để spawn nhiều con cùng lúc.
    *   Nút **Record**: Gọi `ScreenRecorder.cs` trong Unity để quay phim màn hình HD.
5.  **Kết quả**: Sau khi quay xong, Unity gửi đường dẫn file video về Flutter để hiển thị ở màn hình **Result**.

---

## 📁 Cấu Trúc Thư Mục Quan Trọng

*   `/lib`: Code Flutter (Giao diện, State, Bridge).
*   `/bug_ar_unity`: Toàn bộ dự án Unity gốc.
*   `/android/unityLibrary`: Thư viện Unity đã build (Flutter sẽ link vào đây).
*   `unity_setup_guide.md`: Hướng dẫn cài đặt môi trường Unity cực chi tiết.

---
*Chúc bạn troll được thật nhiều người!* 🦟🔥
