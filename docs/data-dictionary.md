# Data dictionary: LOTUS_CORE

Từ điển dữ liệu cho hệ thống lõi (giả lập) của Lotus Assurance, viết từ khoảng năm 2008.
Tài liệu này mô tả ý nghĩa nghiệp vụ của từng bảng và cột, các mã trạng thái, và những điểm bất thường
mà MCP server phải xử lý trước khi trả dữ liệu cho agent.

Toàn bộ dữ liệu là giả. Script tạo schema và dữ liệu nằm ở [db/seed/](../db/seed/).

## Tổng quan

| Bảng | Nội dung | Số dòng (seed) |
|---|---|---|
| `TBL_CD_LKP` | Bảng mã dùng chung | 17 |
| `TBL_PRD_CD` | Sản phẩm bảo hiểm | 5 |
| `TBL_AGT_MST` | Đại lý | 8 |
| `TBL_CUST_MST` | Khách hàng | 204 |
| `TBL_PLCY_MST` | Hợp đồng (bảng trung tâm) | 305 |
| `TBL_CLM_HDR` | Yêu cầu bồi thường (claim) | 153 |

## Quan hệ giữa các bảng

```
                    TBL_CD_LKP (bảng mã dùng chung)
                    giải nghĩa: STS_CD, CLM_TYP, PAY_FREQ...
                              ┆ (tra mã, không có khóa ngoại)
                              ┆
TBL_CUST_MST ──1───n── TBL_PLCY_MST ──1───n── TBL_CLM_HDR
 (khách hàng)  CUST_ID   (hợp đồng)    POL_NO   (bồi thường)
                         │        │
                  PRD_CD │        │ AGT_CD
                   n───1 │        │ n───1
                         ▼        ▼
                  TBL_PRD_CD    TBL_AGT_MST
                  (sản phẩm)    (đại lý)
```

- Một khách hàng có nhiều hợp đồng. Một hợp đồng thuộc một sản phẩm và do một đại lý bán.
- Một hợp đồng có nhiều claim.
- **Không có khóa ngoại.** Các quan hệ trên chỉ là quy ước, DB không kiểm tra. Mọi phép join phải tự viết
  và phải chịu được trường hợp không tìm thấy bản ghi bên kia.

## 1. `TBL_CD_LKP`: bảng mã dùng chung

Mọi loại mã được gom vào một bảng, phân biệt bằng nhóm mã. Khóa chính: (`CD_GRP`, `CD_VAL`).

| Cột | Kiểu | Ý nghĩa |
|---|---|---|
| `CD_GRP` | varchar(10) | Nhóm mã: `PLCY_STS`, `CLM_STS`, `CLM_TYP`, `PAY_FREQ` |
| `CD_VAL` | varchar(2) | Giá trị mã |
| `CD_DESC` | nvarchar(100) | Nghĩa của mã |

### Bảng mã

| Nhóm | Mã | Nghĩa |
|---|---|---|
| `PLCY_STS` | `A1` | Chờ phát hành |
| | `A3` | Đang hiệu lực |
| | `A9` | **Tạm ngưng chờ khôi phục. Không có trong `TBL_CD_LKP`**, chỉ có trong dữ liệu |
| | `B2` | Mất hiệu lực, quá hạn đóng phí |
| | `C1` | Đã hủy |
| `CLM_STS` | `01` | Mới tiếp nhận |
| | `02` | Đang thẩm định |
| | `05` | Đã duyệt |
| | `07` | Từ chối |
| | `09` | Đã chi trả |
| `CLM_TYP` | `OP` | Điều trị ngoại trú |
| | `IP` | Điều trị nội trú |
| | `AC` | Tai nạn |
| | `DT` | Tử vong |
| `PAY_FREQ` | `M` | Hàng tháng |
| | `Q` | Hàng quý |
| | `S` | Nửa năm |
| | `Y` | Hàng năm |

## 2. `TBL_PRD_CD`: sản phẩm bảo hiểm

| Cột | Kiểu | Ý nghĩa |
|---|---|---|
| `PRD_CD` | char(4) | Mã sản phẩm (khóa chính) |
| `PRD_DESC` | nvarchar(200) | Tên sản phẩm |
| `ACT_FLG` | char(1) | `Y` = đang bán, `N` = ngừng bán |

| Mã | Tên | Đang bán |
|---|---|---|
| `LIF1` | An Tâm Trọn Đời | Có |
| `HLT1` | Sức Khỏe Cơ Bản (ngừng bán 2018) | Không |
| `HLT2` | Sức Khỏe Vàng | Có |
| `ACC1` | Tai Nạn 24/7 | Có |
| `EDU1` | Tương Lai Sáng | Có |

"Ngừng bán" không có nghĩa là hợp đồng hết hạn: `HLT1` vẫn còn hợp đồng đang hiệu lực.

## 3. `TBL_AGT_MST`: đại lý

| Cột | Kiểu | Ý nghĩa |
|---|---|---|
| `AGT_CD` | varchar(10) | Mã đại lý (khóa chính), ví dụ `AG001` |
| `AGT_NM` | nvarchar(100) | Tên đại lý |
| `BR_CD` | char(3) | Chi nhánh: `HCM`, `HAN`, `DAN`, `CTO` |
| `ACT_FLG` | char(1) | `Y` = còn làm việc, `N` = đã nghỉ |

Đại lý đã nghỉ (ví dụ `AG004`) vẫn có thể còn hợp đồng đang hiệu lực.

## 4. `TBL_CUST_MST`: khách hàng

| Cột | Kiểu | Ý nghĩa |
|---|---|---|
| `CUST_ID` | int | Mã khách hàng (khóa chính) |
| `CUST_NM` | nvarchar(150) | Họ tên |
| `ID_NO` | varchar(20) | Số CCCD/CMND. **PII, phải che** |
| `PHN_NO` | varchar(15) | Số điện thoại. **PII, phải che** |
| `BRTH_DT` | varchar(8) | Ngày sinh, **lưu dạng text** `'YYYYMMDD'` |
| `GNDR_CD` | char(1) | Giới tính `M`/`F`, có thể NULL |
| `ADDR_TXT` | nvarchar(300) | Địa chỉ |
| `CRT_DT` | datetime | Ngày tạo bản ghi |
| `UPD_USR` | varchar(20) | Người cập nhật cuối |
| `DEL_FLG` | char(1) | Xóa mềm: `Y` = đã xóa, không trả về cho người dùng |

Khách hàng 9003 và 9004 cùng tên, cùng số CCCD (nhập trùng). Bản 9004 đã bị xóa mềm.

## 5. `TBL_PLCY_MST`: hợp đồng

Bảng trung tâm. Index `IX_PLCY_CUST` trên `CUST_ID`.

| Cột | Kiểu | Ý nghĩa |
|---|---|---|
| `POL_NO` | varchar(20) | Số hợp đồng (khóa chính), dạng `LA-2019-00123` |
| `CUST_ID` | int | → `TBL_CUST_MST.CUST_ID` (bên mua bảo hiểm) |
| `PRD_CD` | char(4) | → `TBL_PRD_CD.PRD_CD` |
| `AGT_CD` | varchar(10) | → `TBL_AGT_MST.AGT_CD`, có thể NULL |
| `STS_CD` | char(2) | Trạng thái, nhóm mã `PLCY_STS` (lưu ý mã `A9`) |
| `EFF_DT` | datetime | Ngày bắt đầu hiệu lực |
| `EXP_DT` | varchar(8) | Ngày hết hạn, **text** `'YYYYMMDD'`. `'99991231'` = trọn đời. Có thể NULL |
| `PREM_AMT` | decimal(18,0) | Phí bảo hiểm mỗi kỳ (VND) |
| `PAY_FREQ` | char(1) | Kỳ đóng phí, nhóm mã `PAY_FREQ` |
| `SUM_ASSD` | decimal(18,0) | Số tiền bảo hiểm, mức chi trả tối đa (VND) |
| `FLG1` | char(1) | `Y` = tự động tái tục. Không có tài liệu gốc nào ghi lại |
| `FLG2` | char(1) | Không còn dùng, có thể chứa giá trị rác (ví dụ `X`). Bỏ qua |
| `RMK` | nvarchar(500) | Ghi chú tự do của nhân viên |
| `CRT_DT` | datetime | Ngày tạo bản ghi |
| `DEL_FLG` | char(1) | Xóa mềm |

## 6. `TBL_CLM_HDR`: yêu cầu bồi thường

Index `IX_CLM_POL` trên `POL_NO`.

| Cột | Kiểu | Ý nghĩa |
|---|---|---|
| `CLM_NO` | varchar(20) | Số claim (khóa chính), dạng `CL-2026-000501` |
| `POL_NO` | varchar(20) | → `TBL_PLCY_MST.POL_NO` |
| `CLM_TYP` | char(2) | Loại claim, nhóm mã `CLM_TYP` |
| `CLM_DT` | datetime | Ngày phát sinh hoặc nộp claim |
| `CLM_AMT` | decimal(18,0) | Số tiền yêu cầu (VND) |
| `STS_CD` | varchar(2) | Trạng thái, nhóm mã `CLM_STS`. **Bản sao, có thể đã cũ** |
| `LST_SYNC_DT` | datetime | Lần cuối đồng bộ trạng thái từ hệ thống claim |
| `RMK` | nvarchar(500) | Ghi chú |

Nguồn đúng cho trạng thái claim là SOAP service của hệ thống claim. `STS_CD` ở đây chỉ được chép lại
theo định kỳ. Ví dụ: `CL-2026-000501` trong DB là `02` (đồng bộ lần cuối 01/12/2026), SOAP trả về "Đã duyệt".

## Quy tắc MCP server phải áp dụng

| # | Vấn đề | Cách xử lý |
|---|---|---|
| 1 | Mã khó hiểu (`A3`, `02`, `IP`...) | Semantic layer đổi sang tên nghiệp vụ trước khi trả về |
| 2 | Mã `A9` thiếu trong bảng mã | Semantic layer tự định nghĩa, không chỉ dựa vào `TBL_CD_LKP` |
| 3 | Ngày lưu dạng text | Parse `'YYYYMMDD'`. `'99991231'` → "Trọn đời". NULL → "Không xác định" |
| 4 | Không có khóa ngoại | Dùng LEFT JOIN, chịu được bản ghi mồ côi |
| 5 | Xóa mềm | Luôn lọc `DEL_FLG = 'N'` |
| 6 | Khách hàng trùng | Hệ quả của quy tắc 5. Không gộp hồ sơ tự động |
| 7 | Cờ `FLG1`/`FLG2` | `FLG1` → "Tự động tái tục: có/không". Không trả `FLG2` |
| 8 | Trạng thái claim cũ | Lấy trạng thái từ SOAP. Nếu SOAP lỗi thì dùng DB và ghi rõ ngày đồng bộ |
| 9 | Sản phẩm ngừng bán | Không suy ra trạng thái hợp đồng từ `ACT_FLG` của sản phẩm |
| 10 | PII (`ID_NO`, `PHN_NO`) | Chỉ hiện 4 số cuối |

## Truy vấn mẫu: ghép đủ các bảng

```sql
SELECT p.POL_NO, c.CUST_NM, pr.PRD_DESC, a.AGT_NM,
       ISNULL(s.CD_DESC, N'(mã không có trong bảng mã: ' + p.STS_CD + ')') AS TRANG_THAI,
       CASE WHEN p.EXP_DT = '99991231' THEN N'Trọn đời'
            ELSE CONVERT(varchar(10), TRY_CONVERT(date, p.EXP_DT, 112), 103) END AS HET_HAN,
       (SELECT COUNT(*) FROM TBL_CLM_HDR h WHERE h.POL_NO = p.POL_NO) AS SO_CLAIM
FROM TBL_PLCY_MST p
JOIN TBL_CUST_MST c      ON c.CUST_ID = p.CUST_ID AND c.DEL_FLG = 'N'
LEFT JOIN TBL_PRD_CD pr  ON pr.PRD_CD = p.PRD_CD
LEFT JOIN TBL_AGT_MST a  ON a.AGT_CD = p.AGT_CD
LEFT JOIN TBL_CD_LKP s   ON s.CD_GRP = 'PLCY_STS' AND s.CD_VAL = p.STS_CD
WHERE p.DEL_FLG = 'N' AND p.CUST_ID BETWEEN 9001 AND 9004;
```
