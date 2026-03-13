# 🚗 ParkVision – AI Smart Parking Platform

<div align="center">

![Java](https://img.shields.io/badge/Java_17-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring_Boot_3-6DB33F?style=for-the-badge&logo=spring&logoColor=white)
![React](https://img.shields.io/badge/React_19-20232A?style=for-the-badge&logo=react&logoColor=61DAFB)
![Flutter](https://img.shields.io/badge/Flutter_3.9-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL_8-00000F?style=for-the-badge&logo=mysql&logoColor=white)

**Hệ thống quản lý bãi đỗ xe thông minh tích hợp AI nhận diện khuôn mặt & OCR biển số**

*Full-stack · Cross-platform · Microservices · Computer Vision*

</div>

---

## 📋 Giới Thiệu

**ParkVision** là một nền tảng quản lý bãi đỗ xe thông minh toàn diện, được xây dựng theo kiến trúc microservices kết hợp trí tuệ nhân tạo (AI). Hệ thống tự động hóa toàn bộ quy trình quản lý xe ra vào bãi thông qua **nhận diện khuôn mặt real-time** và **quét biển số xe bằng OCR**, hỗ trợ đa nền tảng (Web, Mobile, API) với tích hợp thanh toán điện tử MoMo.

Dự án được phát triển như một sản phẩm hoàn chỉnh, sẵn sàng triển khai thực tế với **Docker Compose**, bao gồm 4 hệ thống độc lập giao tiếp với nhau qua REST API.

---

## 🏗️ Kiến Trúc Hệ Thống

```
┌─────────────────────┐     ┌──────────────────────┐
│    Mobile App        │     │    Frontend Web       │
│   Flutter / Dart     │     │   React 19 + Vite     │
│  (OCR + Face Cam)    │     │  (Admin Dashboard)    │
└──────────┬──────────┘     └───────────┬───────────┘
           │                            │
           │         REST API           │
           └────────────┬───────────────┘
                        │
           ┌────────────▼────────────┐
           │    Spring Boot API       │
           │     Java 17 · JWT        │
           │     Port: 8080           │
           └────────────┬────────────┘
                        │
          ┌─────────────┼──────────────┐
          │                            │
┌─────────▼────────┐      ┌───────────▼──────────┐
│   MySQL 8.0       │      │  Face Recognition AI  │
│  smartparking     │      │  FastAPI · Python      │
│  Port: 3306       │      │  YOLOv8 + ArcFace     │
└──────────────────┘      │  Port: 8000            │
                           └──────────────────────┘
```

---

## ✨ Tính Năng Nổi Bật

| # | Tính Năng | Công Nghệ |
|:-:|---|---|
| 🤖 | **Nhận diện khuôn mặt AI** – Xác minh danh tính khi vào/ra với độ chính xác cao | YOLOv8 + ArcFace 512D |
| 📷 | **OCR biển số xe real-time** – Quét và nhận dạng biển số Việt Nam tức thì | Google ML Kit |
| 🔐 | **Xác minh 2 chiều** – Đối chiếu khuôn mặt khi vào và khi ra để chống gian lận | Cosine Similarity |
| 🎫 | **Quản lý vé tháng thông minh** – Vòng đời đầy đủ với chuỗi gia hạn có thể truy vết | Spring Boot |
| 💳 | **Thanh toán MoMo tích hợp** – QR Code / Deep Link, xác nhận tự động qua IPN | MoMo Payment API |
| 📊 | **Dashboard real-time** – Thống kê doanh thu, tỷ lệ lấp đầy, số xe theo thời gian thực | React + REST |
| 👥 | **Phân quyền đa vai trò** – Admin / Bảo vệ / Người dùng với giao diện riêng biệt | JWT + Spring Security |
| 🌐 | **Đa nền tảng** – Hoạt động đồng bộ trên Web, Android và iOS | Cross-platform |
| 🐳 | **Sẵn sàng triển khai** – Docker Compose với Nginx reverse proxy | DevOps |

---

## 🛠️ Stack Công Nghệ

### Backend – `BE_SM_PARKING`
| Công Nghệ | Chi Tiết |
|---|---|
| **Java 17** + **Spring Boot 3.4** | Core framework, REST API |
| **Spring Security** + **JWT (HS512)** | Xác thực & phân quyền, token 100 ngày |
| **Spring Data JPA** + **Hibernate** | ORM, tự động update schema |
| **MySQL 8.0** | Cơ sở dữ liệu quan hệ |
| **Gradle (Kotlin DSL)** | Build tool |
| **WebClient** | Giao tiếp với AI microservice |
| **Thymeleaf** + **Spring Actuator** | Template engine & monitoring |

**Đặc điểm nổi bật:**
- Dual Authentication: phân biệt tự động tài khoản Staff (username) và User (email)
- 50+ REST API endpoints bao gồm CRUD, thống kê và tích hợp AI
- Extension Chain: theo dõi toàn bộ chuỗi gia hạn vé tháng
- Tính phí thông minh theo giờ với quy tắc làm tròn linh hoạt

---

### Frontend Web – `FE_SM_Parking`
| Công Nghệ | Chi Tiết |
|---|---|
| **React 19** + **Vite 7** | SPA framework, build tool tốc độ cao |
| **Tailwind CSS 3** | Utility-first CSS framework |
| **React Router DOM 7** | Client-side routing (HashRouter) |
| **Axios** | HTTP client với interceptor |
| **JavaScript ES2020+** (JSX) | Ngôn ngữ lập trình |

**Quy mô:**
- **23 trang** (pages) + **32 modal dialogs** + **14 shared components**
- **12 service files** quản lý toàn bộ API calls
- **6 trang** chuyên dụng cho Face Recognition (đăng ký, nhận diện, so sánh, demo)
- Hệ thống Toast notification tùy chỉnh với animation & auto-dismiss
- Mock Data Mode cho phát triển độc lập với backend

**Giao diện:**
- 🏢 **Admin Dashboard**: 8 thẻ thống kê, quản lý đầy đủ 12+ entities
- 🔒 **Bảo vệ**: Quản lý xe ra/vào, xử lý giao dịch, nhận diện khuôn mặt
- 👤 **User Dashboard**: Xem xe cá nhân, lịch sử vé tháng, yêu cầu gia hạn

---

### Mobile App – `NCKH`
| Công Nghệ | Chi Tiết |
|---|---|
| **Flutter / Dart 3.9** | Cross-platform (Android & iOS) |
| **Google ML Kit Text Recognition** | OCR nhận dạng biển số |
| **Camera Plugin** | Truy cập camera thiết bị |
| **Material Design 3** | UI design system |

**Tính năng cốt lõi:**
- Pipeline quét biển số 2 bước: OCR → Xác nhận → Chụp khuôn mặt
- Regex pattern nhận dạng biển số Việt Nam 2 lớp (chính + dự phòng)
- Chụp ảnh khuôn mặt dưới dạng Base64 → gửi lên server AI xử lý
- Hỗ trợ cả Android (CAMERA permission) và iOS (minimum 15.5)

---

### AI Face Recognition – `YOLOv8-ArcFace`
| Công Nghệ | Chi Tiết |
|---|---|
| **YOLOv8n-face** | Phát hiện khuôn mặt trong ảnh |
| **InsightFace / ArcFace** | Trích xuất vector đặc trưng 512 chiều |
| **ONNX Runtime** | Inference model hiệu năng cao |
| **FastAPI** | REST API server (port 8000) |
| **OpenCV** | Tiền xử lý ảnh |
| **PyMySQL** | Lưu trữ face embeddings vào MySQL |

**Quy trình nhận diện:**
1. Nhận ảnh (file hoặc base64) qua API
2. Phát hiện khuôn mặt bằng SCRFD detector (640×640)
3. Trích xuất ArcFace embedding 512D (chuẩn hóa L2)
4. Tính **Cosine Similarity** với toàn bộ embeddings trong database
5. Trả kết quả khớp tốt nhất nếu vượt ngưỡng (mặc định 0.6)

---

## 💳 Tích Hợp Thanh Toán MoMo

Hệ thống hỗ trợ thanh toán trực tuyến cho 3 luồng:

| Luồng | Mô Tả |
|---|---|
| **Xe vãng lai** | Tính phí theo giờ → tạo QR MoMo → IPN callback → mở cổng |
| **Đăng ký vé tháng** | Tính phí theo tháng × loại xe → thanh toán → kích hoạt ngay |
| **Gia hạn vé tháng** | Tự động tạo bản ghi gia hạn → cập nhật thời hạn sau IPN |

Xác thực chữ ký HMAC-SHA256 theo chuẩn MoMo đảm bảo bảo mật thanh toán.

---

## 📂 Cấu Trúc Dự Án

```
Full_Project/
├── BE_SM_PARKING-main/       # Spring Boot Backend API
├── FE_SM_Parking-main/       # React Web Frontend
├── NCKH-main/                # Flutter Mobile App
└── YOLOv8-Acrface-main/      # Python AI Microservice
```

---

## 🚀 Khởi Chạy Dự Án

### Yêu Cầu Hệ Thống

| Thành phần | Phiên bản |
|---|---|
| JDK | 17+ |
| Node.js | 18+ |
| Python | 3.8+ |
| Flutter SDK | 3.9+ |
| MySQL | 8.0 |
| RAM | Tối thiểu 8GB (cho AI models) |

### Các Bước Khởi Chạy

```bash
# 1. Tạo database
mysql -u root -p
CREATE DATABASE smartparking;

# 2. Backend API (Spring Boot)
cd BE_SM_PARKING-main
./gradlew bootRun
# → http://localhost:8080

# 3. AI Face Recognition (FastAPI)
cd YOLOv8-Acrface-main
pip install -r requirements_fastapi.txt
python face_fastapi_server.py
# → http://localhost:8000

# 4. Frontend Web (React + Vite)
cd FE_SM_Parking-main
npm install && npm run dev
# → http://localhost:5173

# 5. Mobile App (Flutter)
cd NCKH-main/du_an_nckh
flutter pub get && flutter run
```

### Hoặc Triển Khai Với Docker

```bash
docker-compose up -d
# Tự động khởi động: MySQL · FastAPI · Spring Boot · Redis · Nginx
```

---

## 🗄️ Thiết Kế Cơ Sở Dữ Liệu

Hệ thống sử dụng **9 bảng chính** với quan hệ rõ ràng:

```
accounts ──── staff ──── parking_transactions
    │                           │
  roles              parking_lots ── vehicle_types
                           │
users ──── Xe ──── dang_ky_thang ── prices
                         │
                       faces (AI embeddings)
```

**Vòng đời vé tháng:**
```
PENDING ──► ACTIVE ──► EXPIRED
   │           │          │
CANCELLED   Gia hạn    Gia hạn
           (chain)     (chain)
```

---

## 🔐 Bảo Mật

- **JWT HS512** với secret key Base64-encoded, token 100 ngày
- **BCrypt** password hashing cho tất cả tài khoản
- **Role-Based Access Control** (RBAC): ADMIN / BAO_VE / USER
- **CORS** được cấu hình chặt chẽ chỉ cho phép origin hợp lệ
- **HMAC-SHA256** xác thực chữ ký callback từ MoMo
- Face verification chống gian lận: đối chiếu khuôn mặt vào/ra

---

## 📊 Tổng Hợp Quy Mô Dự Án

| Chỉ Số | Con Số |
|---|---|
| Số component hệ thống | 4 (Backend, Frontend, Mobile, AI) |
| Số REST API endpoints | 50+ |
| Số trang web (pages) | 23 |
| Số modal dialogs | 32 |
| Số màn hình mobile | 8 |
| Số bảng database | 9+ |
| Chiều vector khuôn mặt | 512D |
| Số vai trò người dùng | 3 |
| Ngôn ngữ lập trình | 4 (Java, JavaScript, Dart, Python) |

---

## 🧩 Điểm Kỹ Thuật Nổi Bật

- **Dual Authentication Flow**: Một endpoint `/login` duy nhất tự động phân biệt Staff và User dựa trên định dạng credential
- **Extension Chain Pattern**: Mỗi lần gia hạn vé tháng tạo bản ghi độc lập liên kết qua `parent_id`, cho phép audit trail đầy đủ
- **2-Phase Camera UX**: Chuyển đổi liền mạch từ chế độ OCR biển số sang chụp khuôn mặt trong cùng một màn hình
- **Microservice AI Integration**: Spring Boot giao tiếp với FastAPI qua WebClient (reactive), xử lý ảnh base64 end-to-end
- **Smart Fee Calculation**: Tính phí theo giờ với logic làm tròn linh hoạt (>30 phút dư → tính thêm 1 giờ)
- **Real-time Parking Status**: API realtime cho trạng thái tất cả bãi đỗ, tỷ lệ lấp đầy và doanh thu

---

<div align="center">

**Được xây dựng với ❤️ bằng Java · React · Flutter · Python**

*Dự án thể hiện khả năng thiết kế và phát triển hệ thống full-stack quy mô lớn,*
*tích hợp AI/ML, kiến trúc microservices và trải nghiệm người dùng đa nền tảng.*

</div>
