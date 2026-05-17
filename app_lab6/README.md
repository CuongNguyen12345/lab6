# Lab 6 - Flutter User API

Flutter app tham khảo nội dung video lab: tạo màn hình quản lý user gọi ASP.NET
Core Web API với các chức năng CRUD cơ bản.

## Chức năng

- Hiển thị danh sách user từ `GET /api/users`
- Tìm user theo ID bằng `GET /api/users/{id}`
- Thêm user bằng `POST /api/users`
- Cập nhật user bằng `PUT /api/users/{id}`
- Xóa user bằng `DELETE /api/users/{id}`
- Form gồm name, email, password và role

## Cách chạy

```bash
flutter pub get
flutter run
```

Mặc định app dùng `http://127.0.0.1:7154`. Nếu chạy trên điện thoại Android thật
qua USB, bật port reverse trước:

```bash
adb reverse tcp:7154 tcp:7154
```

Nếu chạy trên Android emulator không dùng `adb reverse`, đổi URL trong app thành
`http://10.0.2.2:7154`. Nếu chạy qua Wi-Fi, đổi URL thành địa chỉ IP LAN của máy
tính, ví dụ `http://192.168.1.10:7154`.

## Backend

Source ASP.NET Core Web API nằm ở thư mục `../api_lab6`.

```bash
cd ../api_lab6
dotnet run --launch-profile http
```

Nếu máy chưa cài .NET SDK, có thể dùng mock API Dart để test frontend:

```bash
cd ../mock_api
dart run bin/server.dart
```
