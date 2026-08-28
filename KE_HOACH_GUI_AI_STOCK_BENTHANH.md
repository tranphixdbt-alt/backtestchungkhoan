# KẾ HOẠCH XÂY DỰNG GUI CHO AI_STOCK_BENTHANH

## 1. Mục tiêu

Xây dựng một giao diện GUI đẹp mắt, thân thiện và rất đơn giản để người dùng không cần thao tác dòng lệnh vẫn có thể:

1. Quét toàn bộ universe cổ phiếu để tìm ra những mã có xác suất thắng cao nhất theo đúng phương pháp Bến Thành đầu vào.
2. Tối ưu tham số cho một mã cổ phiếu cụ thể mà người dùng nhập vào, nhằm tăng xác suất thắng nhưng vẫn giữ nguyên họ logic của phương pháp.
3. Xem, so sánh, tải xuống và trình bày kết quả dưới dạng báo cáo chuyên nghiệp để gửi nhà đầu tư.

GUI này phải phục vụ 2 nhóm người dùng chính:

- Người vận hành hệ thống: cần thao tác nhanh, ít nhập tay, dễ chạy lại.
- Người xem kết quả hoặc nhà đầu tư: cần đọc báo cáo rõ ràng, logic, trực quan và đáng tin.


## 2. Nguyên tắc thiết kế UX/UI

### 2.1. Đơn giản hóa tối đa

Người dùng chỉ nên thấy 3 hành động chính ngay từ màn hình đầu:

1. Quét toàn thị trường
2. Tối ưu một mã
3. Xem báo cáo

Mọi cấu hình nâng cao phải được đặt trong khu vực thu gọn `Nâng cao`, không làm rối màn hình chính.

### 2.2. Dễ hiểu với người không chuyên kỹ thuật

- Dùng ngôn ngữ tiếng Việt rõ ràng.
- Hạn chế thuật ngữ kỹ thuật nếu không cần.
- Nếu bắt buộc dùng thuật ngữ như `ADV20`, `Wilson lower bound`, `out-of-sample`, phải có tooltip giải thích ngắn.

### 2.3. Tối ưu theo luồng công việc thật

GUI phải phản ánh đúng cách anh làm việc:

1. Chọn dữ liệu
2. Chạy quét universe
3. Xem top mã tốt nhất
4. Chọn một mã để tối ưu riêng
5. Xem báo cáo kết quả
6. Xuất báo cáo gửi nhà đầu tư

### 2.4. Nhìn chuyên nghiệp nhưng không phức tạp

Định hướng giao diện:

- Sạch, sáng, hiện đại
- Bố cục card rõ ràng
- Màu chủ đạo thiên xanh dương đậm, xanh ngọc, trắng ngà
- Nhấn mạnh các số liệu quan trọng bằng card KPI
- Ưu tiên biểu đồ đơn giản, dễ đọc hơn là quá nhiều hiệu ứng


## 3. Định hướng kỹ thuật

## 3.1. Nền tảng giao diện

Đề xuất xây GUI dạng web app nội bộ chạy local, thay vì desktop app native.

Lý do:

- Codebase hiện tại đã có nền Flask từ `AI_FOREX`
- Dễ tái sử dụng logic Python đã viết trong `AI_STOCK_BENTHANH`
- Dễ mở bằng trình duyệt, không cần cài phức tạp
- Sau này dễ nâng cấp thành dashboard nhiều người dùng

### 3.2. Kiến trúc đề xuất

Tạo một app mới theo hướng:

`AI_STOCK_BENTHANH/webapp`

Thành phần chính:

- `app.py`: Flask app cho GUI
- `templates/`: các màn hình HTML
- `static/css/`: CSS giao diện riêng
- `static/js/`: JS cho progress, form, preview, filter
- `services/`: lớp gọi universe scan, optimization, report builder
- `jobs/`: lưu trạng thái các lần chạy
- `exports/`: nơi lưu kết quả đã sinh

### 3.3. Không dùng lại kiến trúc cũ của AI_FOREX theo kiểu nguyên trạng

Không nên bê nguyên `AI_FOREX/app.py` vì:

- đang gắn với translator MQL4
- đang phụ thuộc MongoDB
- đang mang luồng xử lý ngoại hối
- giao diện upload cũ chưa phù hợp bài toán chứng khoán

Thay vào đó, chỉ nên tái sử dụng:

- Flask skeleton
- kinh nghiệm xử lý background job
- tư duy export report


## 4. Phạm vi GUI phiên bản đầu tiên

## 4.1. Module 1: Trang chủ điều khiển

Mục tiêu: cho người dùng thấy toàn bộ hệ thống trong một màn hình rất rõ ràng.

Nội dung:

- Card `Quét toàn thị trường`
- Card `Tối ưu một mã`
- Card `Báo cáo gần đây`
- Card `Thiết lập dữ liệu`

Thông tin nổi bật ở đầu trang:

- số mã trong dữ liệu
- timeframe mặc định đang dùng
- số báo cáo gần nhất
- lần chạy gần nhất

### 4.2. Module 2: Quét toàn thị trường

Mục tiêu: tìm các mã có xác suất thắng cao nhất theo đúng phương pháp Bến Thành gốc.

Form nhập tối giản:

- Thư mục dữ liệu: mặc định là `data_exports`
- Timeframe: mặc định `1D`
- Số mã top muốn hiển thị: mặc định `20`
- Ngưỡng thanh khoản `ADV20`: mặc định `1 tỷ`
- Số phiên nắm giữ tối thiểu: mặc định `3`

Khu nâng cao:

- vốn giả định
- commission
- tax
- slippage
- min bars

Kết quả hiển thị:

- bảng xếp hạng top mã
- card tóm tắt số lượng mã được test
- card số mã đủ điều kiện
- card số mã có lãi
- biểu đồ phân bố win rate
- biểu đồ top 10 mã theo `win probability lower bound`

Tương tác:

- bấm vào một mã để chuyển sang màn hình chi tiết
- bấm `Tối ưu mã này` ngay từ bảng xếp hạng

### 4.3. Module 3: Tối ưu một mã

Mục tiêu: người dùng nhập 1 mã cổ phiếu và hệ thống tự đề xuất bộ tham số tốt hơn.

Form nhập:

- mã cổ phiếu
- timeframe
- dữ liệu nguồn
- bộ tham số cho phép tối ưu

Khu mặc định thông minh:

- nếu người dùng chỉ nhập mã, hệ thống tự dùng dữ liệu mặc định và search space mặc định

Kết quả cần hiển thị rõ:

- baseline hiện tại
- tham số tối ưu đề xuất
- so sánh baseline và optimized
- train / validation / test
- cảnh báo overfit nếu có
- kết luận ngắn dễ hiểu

### 4.4. Module 4: Trung tâm báo cáo

Mục tiêu: xem và tải toàn bộ output một cách chuyên nghiệp.

Danh sách report gồm:

- báo cáo universe scan
- báo cáo tối ưu theo mã
- báo cáo investor-ready

Tính năng:

- xem trực tiếp HTML trong app
- mở file trong thư mục
- tải JSON / CSV / HTML / Markdown
- lọc theo ngày, mã, timeframe

### 4.5. Module 5: Màn hình chi tiết mã cổ phiếu

Mục tiêu: khi click vào một mã trong bảng xếp hạng, người dùng có màn hình đọc nhanh toàn bộ logic của mã đó.

Nội dung:

- xác suất thắng
- wilson lower bound
- bayesian win rate
- số lệnh
- lợi nhuận tổng
- max drawdown
- expectancy
- equity curve
- bảng từng trade gần nhất
- nút tối ưu riêng mã này


## 5. Sơ đồ luồng thao tác đề xuất

## 5.1. Luồng chính cho người vận hành

1. Mở ứng dụng
2. Chọn `Quét toàn thị trường`
3. Kiểm tra cấu hình nhanh
4. Bấm `Bắt đầu quét`
5. Xem bảng top mã có xác suất thắng cao nhất
6. Chọn một mã quan tâm
7. Bấm `Tối ưu mã`
8. Xem tham số đề xuất
9. Bấm `Xuất báo cáo`

## 5.2. Luồng chính cho nhà đầu tư hoặc người xem báo cáo

1. Mở `Trung tâm báo cáo`
2. Chọn báo cáo gần nhất
3. Xem phần `Tóm tắt điều hành`
4. Xem `Top mã tốt nhất`
5. Xem `Kết quả tối ưu mã cụ thể`
6. Tải file HTML hoặc PDF


## 6. Bố cục giao diện đề xuất

## 6.1. Sidebar trái

Menu rất ngắn:

- Tổng quan
- Quét toàn thị trường
- Tối ưu một mã
- Báo cáo
- Thiết lập

## 6.2. Thanh trên cùng

- tên hệ thống: `AI STOCK BENTHANH`
- nút quay lại dashboard
- trạng thái engine
- đường dẫn dữ liệu hiện tại

## 6.3. Khu nội dung chính

Mỗi màn hình chia 3 lớp:

- lớp 1: tiêu đề + mô tả ngắn
- lớp 2: form thao tác
- lớp 3: kết quả hoặc báo cáo

## 6.4. Nguyên tắc hiển thị thông tin

- KPI quan trọng dùng card lớn
- bảng dữ liệu có tìm kiếm và lọc
- biểu đồ ưu tiên ít nhưng đúng
- cảnh báo rủi ro dùng khối màu vàng / đỏ nhạt


## 7. Yêu cầu hiển thị chuyên nghiệp cho báo cáo

GUI không chỉ là nơi bấm chạy, mà còn phải là nơi trình bày kết quả đẹp.

Mỗi báo cáo investor-ready nên có:

- Executive Summary
- Universe Overview
- Top Winning Products
- Selected Symbol Optimization
- Risk Notes
- Methodology

Các thành phần trực quan nên có:

- card KPI
- bảng xếp hạng
- heatmap hiệu suất theo tháng
- equity curve
- phân tách in-sample / out-of-sample
- khối cảnh báo nếu test set yếu


## 8. Yêu cầu trải nghiệm chạy tác vụ

Do universe scan và optimization có thể mất thời gian, GUI cần có cơ chế job rõ ràng.

### 8.1. Khi chạy tác vụ

Hiển thị:

- trạng thái đang chạy
- progress message
- bước hiện tại
- thời gian bắt đầu
- nút quay về dashboard mà không mất job

### 8.2. Khi hoàn tất

Hiển thị:

- hoàn thành
- link mở nhanh kết quả
- nút xem báo cáo
- nút chạy tối ưu tiếp cho một mã

### 8.3. Khi lỗi

Hiển thị lỗi theo ngôn ngữ dễ hiểu:

- thiếu dữ liệu
- không tìm thấy mã
- dữ liệu không đủ số phiên
- không đủ thanh khoản
- lỗi ghi file export


## 9. Yêu cầu kỹ thuật chi tiết cho triển khai

## 9.1. Backend GUI

Đề xuất dùng Flask để dựng web app nội bộ.

Các route chính:

- `/`
- `/scan`
- `/optimize`
- `/reports`
- `/reports/<report_id>`
- `/symbols/<symbol>`
- `/api/jobs/<job_id>`

### 9.2. Job execution

Không chạy blocking trực tiếp trên request.

Đề xuất:

- tạo job id
- chạy bằng background thread hoặc subprocess
- lưu trạng thái job trong file JSON hoặc SQLite
- frontend polling trạng thái

### 9.3. Storage

Phiên bản đầu nên dùng local storage đơn giản:

- `jobs/` lưu metadata job
- `exports/` lưu kết quả
- `config/` lưu cấu hình mặc định

Không cần MongoDB ở giai đoạn đầu.

### 9.4. Frontend stack

Ưu tiên stack gọn:

- HTML + Jinja
- CSS tùy biến riêng
- một ít JavaScript thuần cho polling, filter, modal

Không cần framework frontend nặng ở phiên bản đầu.


## 10. Thiết lập mặc định để người dùng thao tác dễ nhất

Để người dùng gần như không phải cấu hình, GUI nên tự điền sẵn:

- data folder mặc định: `data_exports`
- timeframe mặc định: `1D`
- top N mặc định: `20`
- min ADV20 mặc định: `1 tỷ`
- min holding bars mặc định: `3`
- symbol optimization search space mặc định: bộ search space đã cài trong engine

Người dùng chỉ cần:

1. bấm quét
2. chọn mã
3. bấm tối ưu
4. xem báo cáo


## 11. Roadmap triển khai đề xuất

## Giai đoạn 1: GUI khung vận hành

Mục tiêu:

- có dashboard
- có trang quét universe
- có trang tối ưu một mã
- có danh sách jobs và trạng thái

Kết quả mong đợi:

- anh có thể thao tác mà không dùng terminal

## Giai đoạn 2: GUI báo cáo

Mục tiêu:

- có report center
- có viewer cho HTML report
- có trang chi tiết mã

Kết quả mong đợi:

- xem kết quả trực quan ngay trong app

## Giai đoạn 3: nâng cấp trải nghiệm đầu tư

Mục tiêu:

- đẹp hơn về mặt thị giác
- có biểu đồ tốt hơn
- có bản xuất PDF / Excel
- có bộ lọc và so sánh báo cáo

Kết quả mong đợi:

- báo cáo đủ đẹp để gửi nhà đầu tư

## Giai đoạn 4: production hardening

Mục tiêu:

- lưu lịch sử tốt hơn
- config bền vững hơn
- kiểm soát lỗi tốt hơn
- tối ưu tốc độ và độ ổn định


## 12. File và cấu trúc dự kiến khi bắt đầu code GUI

```text
AI_STOCK_BENTHANH/
  webapp/
    app.py
    services/
      scan_service.py
      optimize_service.py
      report_service.py
      job_store.py
    templates/
      base.html
      dashboard.html
      scan.html
      optimize.html
      reports.html
      report_detail.html
      symbol_detail.html
      partials/
        topbar.html
        sidebar.html
        job_status.html
        metric_cards.html
    static/
      css/
        app.css
      js/
        dashboard.js
        scan.js
        optimize.js
        reports.js
```


## 13. Tiêu chí nghiệm thu GUI

GUI được xem là đạt khi:

1. Người dùng không cần chạy lệnh Python bằng tay.
2. Chỉ với vài thao tác bấm là có thể quét toàn bộ universe.
3. Có thể tối ưu một mã từ chính bảng xếp hạng top mã.
4. Có thể mở báo cáo trực tiếp trong app.
5. Giao diện đủ gọn để người mới dùng vẫn hiểu ngay.
6. Kết quả trình bày đủ sạch và logic để dùng trong môi trường làm việc chuyên nghiệp.


## 14. Đề xuất triển khai ngay sau khi duyệt kế hoạch

Sau khi kế hoạch này được duyệt, thứ tự triển khai nên là:

1. Dựng khung Flask GUI mới cho `AI_STOCK_BENTHANH`
2. Tạo `dashboard + scan page + optimize page`
3. Kết nối GUI với engine scan và optimization hiện có
4. Tạo `report center`
5. Làm đẹp giao diện và chuẩn hóa trải nghiệm


## 15. Kết luận

Hướng phù hợp nhất là xây một GUI web nội bộ mới cho `AI_STOCK_BENTHANH`, không vá tiếp giao diện cũ của `AI_FOREX`.

Trọng tâm của GUI này là:

- ít thao tác
- ít trường nhập
- nhìn chuyên nghiệp
- bám đúng workflow thật của anh
- hỗ trợ trực tiếp 2 đầu ra quan trọng nhất:
  - tìm sản phẩm có xác suất thắng cao nhất
  - tối ưu thông số cho mã cổ phiếu được chọn

Nếu giữ đúng định hướng này, GUI sẽ vừa dễ dùng hàng ngày, vừa đủ đẹp và logic để làm lớp trình bày cho nhà đầu tư.
