# Kế Hoạch Tùy Biến Hệ Thống Backtest Bến Thành Cho Chứng Khoán

## 1. Mục tiêu tổng thể

Xây dựng lại hệ thống backtest hiện tại theo hướng chuyên nghiệp, chính xác, dễ kiểm chứng, và phù hợp để trình bày với nhà đầu tư.

Hệ thống mới sẽ phục vụ 2 đầu ra chính:

### Đầu ra 1: Tìm ra những sản phẩm có xác suất thắng cao nhất
- Áp dụng **đúng phương pháp đầu vào Bến Thành**.
- Không làm méo logic chiến lược.
- Mục tiêu là trả lời câu hỏi:
  - Trong toàn bộ universe cổ phiếu từ `data_exports`, mã nào phù hợp nhất với phương pháp Bến Thành?
  - Mã nào có xác suất thắng cao nhất khi chạy đúng logic gốc?

### Đầu ra 2: Tối ưu tham số cho một mã cổ phiếu người dùng nhập vào
- Sau khi xác định được các mã phù hợp nhất với phương pháp gốc, hệ thống sẽ cho phép:
  - nhập một mã cổ phiếu cụ thể,
  - tối ưu các tham số cho chính mã đó,
  - tìm bộ thông số cho xác suất thắng cao hơn,
  - nhưng vẫn phải giữ nguyên "họ chiến lược" Bến Thành, không biến thành một phương pháp khác.

## 2. Phạm vi chiến lược đầu vào

### 2.1. Những gì đã đọc từ `benthanh.txt`

Chiến lược hiện tại có lõi chính là:
- `Supertrend flip`
- Mua khi `trend` đổi từ `-1` sang `1`
- Bán khi `trend` đổi từ `1` sang `-1`
- Có dùng Bollinger Bands để hiển thị vùng giá
- Có hiển thị:
  - điểm mua/bán,
  - hỗ trợ/kháng cự,
  - mục tiêu,
  - trạng thái lãi/lỗ hiện tại

### 2.2. Nguyên tắc triển khai

Để bảo toàn phương pháp đầu vào, hệ thống mới sẽ chia thành 2 lớp:

#### Lớp A: Bản gốc trung thành
- Giữ nguyên logic tín hiệu của Bến Thành.
- Không thêm điều kiện mới vào tín hiệu.
- Không để optimizer thay đổi cấu trúc chiến lược.
- Dùng để tạo ra bảng xếp hạng "mã nào hợp phương pháp nhất".

#### Lớp B: Bản tối ưu tham số
- Chỉ tối ưu những tham số được phép thay đổi.
- Không thay đổi bản chất logic của phương pháp.
- Dùng để cá nhân hóa cho từng mã cổ phiếu người dùng chọn.

## 3. Hai luồng phân tích bắt buộc của hệ thống mới

## 3.1. Luồng 1: Universe Scan theo phương pháp gốc

Đây là luồng dùng để trả lời câu hỏi:
"Theo đúng phương pháp Bến Thành ban đầu, mã nào có xác suất thắng cao nhất?"

### Cách làm
- Dùng cùng một bộ tham số mặc định của chiến lược gốc cho toàn bộ universe.
- Chạy lần lượt trên tất cả mã cổ phiếu hợp lệ trong `data_exports`.
- Tính các chỉ số cho từng mã.
- Xếp hạng các mã theo xác suất thắng và độ tin cậy thống kê.

### Đầu ra mong muốn
- Top mã cổ phiếu có xác suất thắng cao nhất theo phương pháp gốc.
- Top mã có độ ổn định cao nhất.
- Top mã có tỷ lệ thắng cao nhưng không bị thiếu mẫu.
- Danh sách các mã không đủ dữ liệu hoặc không phù hợp với phương pháp.

### Ý nghĩa
Luồng này rất quan trọng vì nó cho nhà đầu tư thấy:
- phương pháp có hợp với thị trường nào,
- hợp với nhóm cổ phiếu nào,
- không phải chiến lược nào cũng chạy như nhau trên mọi mã.

## 3.2. Luồng 2: Symbol Optimization cho mã người dùng nhập vào

Đây là luồng dùng để trả lời câu hỏi:
"Nếu tôi chọn riêng một mã cổ phiếu, bộ thông số nào giúp phương pháp Bến Thành có xác suất thắng cao hơn?"

### Cách làm
- Người dùng nhập một mã cổ phiếu cụ thể.
- Hệ thống lấy đúng dữ liệu của mã đó.
- Tối ưu các tham số được phép thay đổi.
- So sánh:
  - kết quả mặc định của phương pháp gốc,
  - kết quả sau tối ưu tham số,
  - độ bền của bộ tham số mới trên dữ liệu out-of-sample.

### Đầu ra mong muốn
- Bộ tham số đề xuất tốt nhất cho mã được nhập.
- Xác suất thắng trước tối ưu và sau tối ưu.
- So sánh số lệnh, drawdown, expectancy, hiệu suất theo năm.
- Vùng tham số ổn định, không chỉ một điểm tối ưu mong manh.

### Ý nghĩa
Luồng này phục vụ mục tiêu:
- sau khi tìm thấy mã phù hợp,
- tiếp tục nâng xác suất thắng cho từng mã,
- nhưng vẫn dựa trên phương pháp gốc của anh.

## 4. Định nghĩa lại "xác suất thắng" cho đúng chuẩn

Hệ thống cũ đang dùng các khái niệm như `win_rate`, `quality_score`, `confidence` theo kiểu Forex. Điều này không đủ chặt để dùng cho báo cáo nhà đầu tư.

Hệ thống mới sẽ tách rõ các khái niệm sau:

### 4.1. Trade Win Rate
- Số lệnh thắng / tổng số lệnh đã đóng.
- Đây là tỷ lệ thắng thô.
- Dùng để mô tả trực quan.

### 4.2. Product Win Probability
- Xác suất thắng của từng mã cổ phiếu.
- Không dùng raw win rate đơn thuần.
- Sẽ dùng một trong các cách chuẩn hơn:
  - Bayesian posterior mean, hoặc
  - Wilson lower bound.

### 4.3. Strategy Confidence
- Độ tin cậy rằng kết quả đó là bền vững.
- Dựa trên:
  - số lượng lệnh,
  - độ ổn định qua các giai đoạn,
  - sự nhất quán qua các năm,
  - chênh lệch giữa in-sample và out-of-sample.

### 4.4. Product Ranking Score
- Điểm xếp hạng tổng hợp của từng mã.
- Không chỉ dựa trên xác suất thắng.
- Dự kiến kết hợp:
  - Product Win Probability,
  - số lượng lệnh,
  - expectancy,
  - max drawdown,
  - stability score.

## 5. Quy tắc để giữ "đúng phương pháp đầu vào"

Đây là phần cốt lõi cần khóa chặt để tránh tối ưu quá đà.

### 5.1. Những gì phải giữ nguyên
- Cấu trúc tín hiệu vào/ra lệnh của Bến Thành.
- Logic đổi xu hướng của Supertrend.
- Tinh thần của chiến lược:
  - mua khi đảo chiều sang tăng,
  - thoát hoặc tránh giảm khi đảo chiều sang giảm.

### 5.2. Những gì được tối ưu

Giai đoạn đầu chỉ cho phép tối ưu các tham số "an toàn", tức là các tham số đã tồn tại sẵn trong phương pháp:
- `Periods`
- `Multiplier`
- `changeATR`

Giai đoạn sau, nếu anh duyệt, có thể mở rộng tối ưu sang nhóm quản trị lệnh:
- tỷ lệ mục tiêu chốt lời,
- trailing stop,
- max holding bars,
- ngưỡng thanh khoản tối thiểu.

### 5.3. Những gì không được làm
- Không thêm indicator mới vào logic gốc ở phiên bản baseline.
- Không để AI tự sinh ra chiến lược khác.
- Không optimize trên toàn bộ dữ liệu rồi đem chính dữ liệu đó đi báo cáo như thành tích thật.

## 6. Thiết kế dữ liệu và universe chứng khoán

## 6.1. Dữ liệu hiện có

Thư mục `data_exports` hiện chứa:
- khoảng 415 file JSON,
- mỗi file là một mã cổ phiếu,
- có các timeframe:
  - `data_1D`
  - `data_1H`
  - `data_4H`
- mỗi record có:
  - `time`
  - `open`
  - `high`
  - `low`
  - `close`
  - `volume`

## 6.2. Kết luận dữ liệu hiện tại

Qua kiểm tra ban đầu:
- `1D` có lịch sử dài khoảng 5 năm, đủ tốt để làm core backtest.
- `1H` và `4H` ở nhiều mã chỉ bắt đầu từ cuối năm 2025, chưa đủ mạnh để làm lớp kết luận chính.

## 6.3. Nguyên tắc dùng dữ liệu

### Phase đầu
- Dùng `1D` làm universe lõi.
- Dùng `1H/4H` như lớp mở rộng hoặc phụ lục.

### Lý do
- Kết quả investor-facing cần ưu tiên độ tin cậy trước.
- Nếu dùng intraday có mẫu ngắn và không đồng đều, xác suất thắng sẽ dễ bị hiểu sai.

## 7. Kiến trúc hệ thống mới

Khuyến nghị không sửa thẳng logic Forex cũ theo kiểu chắp vá.

Thay vào đó, nên tạo một luồng stock-specific mới trong cùng workspace để:
- tận dụng phần app/job/report/export có thể tái sử dụng,
- nhưng tách riêng toàn bộ engine logic cho chứng khoán.

### 7.1. Kiến trúc đề xuất

```text
BACKTEST CHỨNG KHOÁN/
├─ data_exports/
├─ benthanh.txt
├─ AI_FOREX/                  # giữ lại phần cũ để tham chiếu
├─ AI_STOCK_BENTHANH/
│  ├─ app.py
│  ├─ core/
│  │  ├─ data_loader.py
│  │  ├─ strategy_benthanh.py
│  │  ├─ backtest_engine.py
│  │  ├─ metrics.py
│  │  ├─ probability_model.py
│  │  ├─ optimizer.py
│  │  ├─ validation.py
│  │  └─ ranking.py
│  ├─ reporting/
│  │  ├─ report_builder.py
│  │  ├─ investor_pack.py
│  │  └─ templates/
│  └─ exports/
└─ docs/
```

## 7.2. Các module chính

### `data_loader.py`
- Đọc JSON nhiều mã.
- Chuẩn hóa dữ liệu.
- Kiểm tra dữ liệu lỗi.
- Gắn nhãn universe hợp lệ.

### `strategy_benthanh.py`
- Mã hóa chính xác logic chiến lược Bến Thành.
- Tách rõ:
  - signal generation,
  - trade management,
  - default parameters.

### `backtest_engine.py`
- Engine khớp lệnh cho chứng khoán.
- Hỗ trợ:
  - long-only,
  - commission,
  - slippage,
  - position sizing,
  - capital tracking,
  - no short selling.

### `metrics.py`
- Tính:
  - win rate,
  - expectancy,
  - max drawdown,
  - profit factor,
  - annualized return,
  - trade duration,
  - hit ratio theo năm.

### `probability_model.py`
- Chuyển raw win rate sang xác suất thắng đáng tin cậy hơn.
- Tạo confidence interval cho từng mã.

### `optimizer.py`
- Tối ưu tham số cho 1 mã người dùng nhập vào.
- Tối ưu có ràng buộc và có validation.

### `validation.py`
- Walk-forward test.
- Train/validation/test split.
- Regime split.
- Kiểm tra overfitting.

### `ranking.py`
- Tạo bảng xếp hạng mã.
- Hỗ trợ lọc theo:
  - xác suất thắng,
  - số lệnh tối thiểu,
  - drawdown tối đa,
  - độ ổn định.

### `report_builder.py` và `investor_pack.py`
- Xây báo cáo đẹp, logic, dễ đọc.
- Xuất ra HTML + Excel + Markdown/PDF-ready.

## 8. Thiết kế backtest chuẩn cho chứng khoán

## 8.1. Logic tín hiệu

Phiên bản baseline sẽ dùng đúng logic Bến Thành:
- Buy signal khi Supertrend đổi từ giảm sang tăng.
- Sell signal khi Supertrend đổi từ tăng sang giảm.

## 8.2. Logic khớp lệnh

Để vừa trung thành vừa thực tế, cần tách:

### Tín hiệu
- Tín hiệu được phát sinh đúng trên bar tín hiệu.

### Khớp lệnh thực tế
- Mặc định nên vào lệnh ở `open` nến kế tiếp.
- Đây là cách tránh lookahead và phù hợp để báo cáo chuyên nghiệp.
- Bổ sung ràng buộc thực chiến:
  - vị thế phải được giữ tối thiểu `3 phiên` trước khi được phép thoát,
  - đây là lớp bảo thủ để tránh backtest sinh ra các giao dịch không thể thực thi ngoài thực tế.

## 8.3. Logic thoát lệnh

Thứ tự ưu tiên thoát lệnh dự kiến:
1. Stop Loss
2. Take Profit
3. Sell signal
4. Optional max holding days

Lưu ý triển khai:
- Trong phiên bản baseline investor-facing, mọi điều kiện thoát đều phải tôn trọng `minimum holding = 3 phiên`.
- Nếu stop loss hoặc sell signal xuất hiện trước mốc này, hệ thống sẽ ghi nhận nhưng chỉ cho phép thực thi từ phiên hợp lệ đầu tiên.

## 8.4. Chi phí giao dịch

Backtest phải có các tham số cấu hình được:
- phí giao dịch,
- thuế,
- slippage,
- giới hạn thanh khoản tối thiểu.

## 8.4.a. Bộ lọc thanh khoản bắt buộc

Để loại bỏ các mã nhiễu hoặc thanh khoản quá thấp, hệ thống phải có tiêu chí:

- `Giá trị giao dịch trung bình 20 phiên = rolling mean(close * volume, 20)`
- chỉ cho phép mã hoặc tín hiệu được tham gia xếp hạng nếu vượt ngưỡng thanh khoản tối thiểu.

Ngưỡng mặc định giai đoạn đầu:
- `>= 1 tỷ VNĐ`

Ngưỡng có thể chỉnh trong cấu hình:
- `1 tỷ VNĐ`
- `1.5 tỷ VNĐ`
- `2 tỷ VNĐ`

Mục tiêu:
- loại bỏ "mã rác",
- tránh làm nhiễu bảng xếp hạng xác suất thắng,
- giúp báo cáo nhà đầu tư có tính thực chiến hơn.

## 8.5. Position sizing

Phase đầu:
- mặc định mỗi lệnh dùng tỷ trọng vốn cố định, ví dụ 1 vị thế = 100% vốn nếu backtest single-symbol.

Phase sau:
- cho phép:
  - tỷ trọng cố định,
  - risk-based sizing,
  - portfolio allocation.

## 9. Thiết kế luồng xếp hạng sản phẩm có xác suất thắng cao nhất

## 9.1. Mục tiêu

Trả lời:
"Theo đúng phương pháp Bến Thành gốc, cổ phiếu nào có xác suất thắng cao nhất?"

## 9.2. Quy trình

1. Chạy chiến lược gốc trên toàn bộ universe 1D.
2. Loại các mã không đủ dữ liệu, số lệnh quá ít, hoặc không đạt bộ lọc thanh khoản.
3. Tính:
   - raw win rate,
   - Bayesian/Wilson win probability,
   - expectancy,
   - drawdown,
   - số năm có lãi,
   - stability score.
4. Xếp hạng theo logic ưu tiên:
   - xác suất thắng đáng tin cậy,
   - số mẫu đủ lớn,
   - rủi ro chấp nhận được.

## 9.3. Đầu ra chuẩn của phần 1

- Bảng Top 20 mã phù hợp nhất với phương pháp gốc.
- Bảng Top 20 mã theo xác suất thắng cao nhất.
- Bảng Top 20 mã theo stability cao nhất.
- Bảng "watchlist ưu tiên".
- Bảng "không đủ điều kiện kết luận".

## 10. Thiết kế luồng tối ưu tham số cho một mã nhập vào

## 10.1. Mục tiêu

Trả lời:
"Nếu giữ nguyên phương pháp Bến Thành, tham số nào là tốt nhất cho mã cổ phiếu tôi nhập vào?"

## 10.2. Nguyên tắc tối ưu

- Không tối ưu theo toàn bộ dữ liệu rồi công bố kết quả đó là thật.
- Phải có phân tách:
  - train,
  - validation,
  - test.
- Mục tiêu tối ưu chính:
  - tăng xác suất thắng out-of-sample.

## 10.3. Hàm mục tiêu tối ưu

Phase đầu nên dùng objective có ràng buộc:

```text
Maximize:
  Out-of-sample win probability

Subject to:
  trades >= ngưỡng tối thiểu
  max drawdown <= ngưỡng tối đa
  expectancy > 0
  performance gap giữa train và test không quá lớn
```

## 10.4. Đầu ra chuẩn của phần 2

- Bộ tham số mặc định của Bến Thành.
- Bộ tham số tối ưu đề xuất.
- Bảng so sánh trước và sau tối ưu.
- Biểu đồ sensitivity cho vùng tham số tốt.
- Cảnh báo nếu bộ tham số tối ưu quá mong manh hoặc có dấu hiệu overfit.

## 11. Báo cáo đầu ra cho nhà đầu tư

Hệ thống mới phải sinh báo cáo có chất lượng đủ để:
- gửi cho nhà đầu tư,
- dễ hiểu,
- logic,
- không gây cảm giác "AI nói chung chung".

## 11.1. Cấu trúc báo cáo đề xuất

### Section 1: Executive Summary
- Mục tiêu phân tích
- Universe được test
- Timeframe được sử dụng
- Kết luận nổi bật

### Section 2: Strategy Definition
- Phương pháp Bến Thành là gì
- Tín hiệu mua/bán được định nghĩa thế nào
- Quy tắc khớp lệnh
- Quy tắc tính xác suất thắng

### Section 3: Data Scope & Quality
- Tổng số mã
- Số mã hợp lệ
- Giai đoạn dữ liệu
- Những hạn chế dữ liệu

### Section 4: Top Products by Original Method
- Top mã theo xác suất thắng
- Top mã theo độ ổn định
- Top mã theo risk-adjusted quality

### Section 5: User-Selected Symbol Optimization
- Mã được chọn
- Thông số gốc
- Thông số tối ưu
- Kết quả before/after

### Section 6: Risk Analysis
- Drawdown
- số lệnh
- độ nhạy tham số
- rủi ro overfitting

### Section 7: Final Recommendation
- Nhóm mã nên ưu tiên theo phương pháp gốc
- Mã nào nên tối ưu thêm
- Mã nào không phù hợp

## 11.2. Định dạng báo cáo

Hệ thống nên xuất tối thiểu:
- HTML dashboard để xem nhanh
- Excel workbook chi tiết
- Markdown report để dễ chỉnh sửa và xuất PDF

## 11.3. Dashboard chính cần có

- KPI card:
  - số mã đã test
  - số mã đủ điều kiện
  - mã có xác suất thắng cao nhất
  - xác suất thắng cao nhất
- bảng xếp hạng top mã
- biểu đồ xác suất thắng
- biểu đồ phân bố số lệnh
- biểu đồ drawdown vs win probability
- tab riêng cho mã được tối ưu

## 12. Chuẩn xác và kiểm định

Đây là phần quyết định báo cáo có đủ sức thuyết phục hay không.

## 12.1. Kiểm định bắt buộc

- Out-of-sample test
- Walk-forward validation
- Minimum sample threshold
- Confidence interval
- Overfitting warning
- Liquidity eligibility check
- Minimum holding period realism check

## 12.2. Nguyên tắc công bố kết quả

- Không chỉ công bố mã có win rate cao.
- Phải công bố cả:
  - số lệnh,
  - độ dài dữ liệu,
  - max drawdown,
  - độ ổn định theo năm.

## 12.3. Điều kiện để một mã được công nhận là "xác suất thắng cao"

Dự kiến một mã chỉ được đưa vào nhóm mạnh nếu:
- số lệnh >= ngưỡng tối thiểu,
- xác suất thắng lower bound vượt ngưỡng,
- drawdown không quá xấu,
- hiệu suất không tập trung vào một giai đoạn ngắn.

## 13. Lộ trình triển khai

## Phase 1: Chuẩn hóa chiến lược và dữ liệu
- Viết `data_loader`
- Viết `strategy_benthanh`
- Chạy baseline cho 1D
- Kiểm tra logic và tín hiệu

## Phase 2: Viết engine backtest chứng khoán
- Khớp lệnh chuẩn
- Tính phí
- Quản lý vị thế
- Tính metrics chuẩn

## Phase 3: Universe ranking
- Chạy toàn bộ universe
- Tính xác suất thắng
- Tạo top list

## Phase 4: Symbol optimization
- Nhận mã đầu vào
- Tối ưu tham số
- So sánh base vs optimized

## Phase 5: Investor-ready reporting
- Dashboard
- Excel
- Markdown/PDF pack

## 14. Tiêu chí hoàn thành

Hệ thống được xem là đạt yêu cầu khi:

### Với phần 1
- Có thể trả ra danh sách mã có xác suất thắng cao nhất theo phương pháp gốc.
- Có giải thích rõ tại sao mã đó đứng top.
- Có độ tin cậy thống kê tối thiểu.

### Với phần 2
- Có thể nhập một mã cổ phiếu bất kỳ.
- Hệ thống trả ra bộ thông số tối ưu.
- Có so sánh rõ ràng giữa mặc định và tối ưu.
- Có cảnh báo nếu tối ưu không bền.

### Với báo cáo
- Nhà đầu tư nhìn vào hiểu logic trong 3-5 phút đầu.
- Không nhầm giữa win rate và confidence.
- Có phân biệt rõ kết quả gốc và kết quả sau tối ưu.

## 15. Các quyết định đề xuất chốt ngay

Để triển khai nhanh và chắc, đề xuất chốt 5 điểm sau:

1. Phase đầu dùng `1D` làm chuẩn chính.
2. `Sell` của Bến Thành được hiểu là `thoát vị thế`, không phải short.
3. Universe scan dùng đúng tham số mặc định của chiến lược gốc.
4. Backtest mặc định khóa `minimum holding = 3 phiên`.
5. Universe ranking mặc định áp dụng `giá trị giao dịch trung bình 20 phiên >= 1 tỷ VNĐ`.
6. Symbol optimization chỉ tối ưu các tham số lõi trước.
7. Báo cáo phải luôn tách:
   - kết quả theo phương pháp gốc,
   - kết quả sau tối ưu.

## 16. Kết luận triển khai

Kế hoạch này đảm bảo hệ thống mới sẽ không chỉ là "bản sửa của AI_FOREX", mà là một nền tảng backtest chứng khoán đúng mục tiêu của anh:

- tìm mã phù hợp nhất với phương pháp Bến Thành,
- đo xác suất thắng một cách đáng tin hơn,
- tối ưu tham số cho từng mã cụ thể,
- và xuất báo cáo chuyên nghiệp đủ để trình bày với nhà đầu tư.

## 17. Bước tiếp theo sau khi duyệt kế hoạch

Ngay sau khi anh duyệt file kế hoạch này, bước triển khai đầu tiên sẽ là:

1. Tạo module `AI_STOCK_BENTHANH`
2. Viết `data_loader.py`
3. Viết `strategy_benthanh.py` theo đúng logic gốc
4. Viết `backtest_engine.py` cho chứng khoán
5. Chạy baseline universe scan trên `1D`
