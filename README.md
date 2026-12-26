# IELTS Nghe & Đọc

Site tĩnh, không cần build. Mở `index.html` qua GitHub Pages là chạy.

## Đưa lên GitHub Pages
1. Tạo repo mới, tải toàn bộ file trong thư mục này lên (giữ nguyên thư mục con).
2. Settings > Pages > Deploy from a branch > main, thư mục `/ (root)`.

## Nối Supabase (đăng nhập, lưu điểm, nhật ký)
1. Tạo project mới. SQL Editor: dán toàn bộ `supabase/setup.sql`, bấm Run một lần.
2. Authentication > Sign In / Providers: tắt "Allow new users to sign up".
3. Authentication > Users > Add user > Create new user. Bật "Auto Confirm User".
   Học sinh: email `an@hocvien.ielts`, đăng nhập trên site bằng `an`. Giáo viên: dùng email thật.
4. SQL Editor, đổi tài khoản của bạn thành giáo viên:
   `update public.profiles set role='teacher', full_name='Cô Linh' where username='email-cua-ban@gmail.com';`
5. Dán Project URL và publishable key vào `js/config.js`. Không dán secret key hay service_role key.
Để trống `js/config.js` thì site chạy không cần đăng nhập, nhật ký chỉ lưu trên máy đang dùng.

## Đang mở dạng nào
`data/manifest.js` chỉ liệt kê các dạng đang mở. Dạng không có trong file này hiện "Sắp có".
Khi có bản cập nhật: tải các file mới lên, ghi đè file cũ, trừ `js/config.js` nếu bạn đã dán key Supabase.

## Cấu trúc
- `data/manifest.js`: danh sách bài. `data/lessonN.js`: nội dung từng dạng, chỉ tải khi mở.
- `audio/`: file nghe. `js/app.js`: phần Nghe. `js/read.js`: phần Đọc. `js/scenes.js`: tranh.
- Khi sửa file, tăng số `VER` trong `index.html` để máy học sinh tải bản mới.
