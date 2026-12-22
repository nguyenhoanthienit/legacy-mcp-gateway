# LOTUS_CORE: dữ liệu giả lập "hệ thống cũ"

Toàn bộ công ty, người, số CCCD và số điện thoại ở đây đều là **giả**.

## Chạy

```bash
cp .env.example .env              # rồi đổi mật khẩu trong .env
docker compose up -d
docker compose logs -f legacy-sql-init   # xem seed chạy, thấy "Seed xong." là được
```

Seed lại từ đầu (xóa sạch DB cũ):

```bash
FORCE_RESEED=1 docker compose up legacy-sql-init
```

## Hai tài khoản

| Login | Quyền | Dùng cho |
|---|---|---|
| `sa` | Toàn quyền | Chỉ dùng để seed và debug |
| `mcp_reader` | `db_datareader`, bị DENY ghi/sửa/xóa/execute | MCP server |

## Các "cái bẫy" cố ý (để ghi vào docs/discovery.md)

1. **Tên khó đọc:** `TBL_PLCY_MST.STS_CD = 'A3'` nghĩa là "Đang hiệu lực".
2. **Bảng mã thiếu:** mã `A9` (tạm ngưng chờ khôi phục) có trong dữ liệu nhưng **không có** trong `TBL_CD_LKP`. MCP server phải tự định nghĩa nghĩa của mã trong semantic layer.
3. **Ngày lưu lẫn lộn:** `EFF_DT` là `datetime`, `EXP_DT` và `BRTH_DT` là text `'YYYYMMDD'`. `EXP_DT = '99991231'` nghĩa là trọn đời, và có vài dòng `EXP_DT` bị NULL.
4. **Không có khóa ngoại:** phải tự join `CUST_ID`, `PRD_CD`, `POL_NO`.
5. **Xóa mềm:** bản ghi có `DEL_FLG = 'Y'` không được trả về cho người dùng.
6. **Khách hàng trùng:** 9003 và 9004 cùng tên, cùng CCCD. 9004 đã bị xóa mềm.
7. **Cờ bí ẩn:** `FLG1 = 'Y'` là tự động tái tục. `FLG2` không còn dùng.
8. **Trạng thái claim cũ:** `TBL_CLM_HDR.STS_CD` là bản sao, xem `LST_SYNC_DT`. Nguồn đúng là SOAP service (sẽ làm ở bước sau).
9. **Sản phẩm ngừng bán:** `HLT1` vẫn còn hợp đồng đang hiệu lực.
10. **PII:** `ID_NO` và `PHN_NO` phải được che khi trả ra cho agent.

## Câu hỏi demo (dùng làm bộ eval sau này)

- "Hợp đồng LA-2019-00123 còn hiệu lực không? Có claim nào đang mở?"
  Đáp án: còn hiệu lực, trọn đời. Claim CL-2026-000501 trong DB ghi "đang thẩm định", nhưng SOAP sẽ trả về "đã duyệt".
- "Khách hàng Trần Thị Bình có những hợp đồng nào, trạng thái ra sao?"
  Đáp án: LA-2017-00456 mất hiệu lực, LA-2021-00789 mã A9 (tạm ngưng).
- "Lê Minh Châu có mấy hồ sơ khách hàng?"
  Đáp án: 1. Bản 9004 đã bị xóa mềm, không được tính.
- "Mã trạng thái A9 nghĩa là gì?"

## Kiểm tra nhanh bằng login chỉ đọc

```bash
docker exec -it legacy-sql /opt/mssql-tools18/bin/sqlcmd -S localhost -U mcp_reader -P '<READER_PASSWORD>' -C -d LOTUS_CORE \
  -Q "SELECT POL_NO, STS_CD, EXP_DT FROM dbo.TBL_PLCY_MST WHERE CUST_ID = 9002"

# Lệnh này phải bị từ chối (chỉ đọc):
docker exec -it legacy-sql /opt/mssql-tools18/bin/sqlcmd -S localhost -U mcp_reader -P '<READER_PASSWORD>' -C -d LOTUS_CORE \
  -Q "UPDATE dbo.TBL_PLCY_MST SET STS_CD = 'C1' WHERE POL_NO = 'LA-2019-00123'"
```
