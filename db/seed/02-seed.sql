/* =====================================================================
   Dữ liệu GIẢ cho LOTUS_CORE. Sinh có quy luật (deterministic):
   chạy lại bao nhiêu lần cũng ra đúng một bộ dữ liệu.
   - 4 khách hàng + 5 hợp đồng + 3 claim "cốt truyện" để demo
   - 200 khách hàng, 300 hợp đồng, 150 claim sinh tự động
   ===================================================================== */
USE LOTUS_CORE;
GO
SET NOCOUNT ON;
GO

/* ---------- Bảng mã (thiếu A9 trong PLCY_STS - cố ý) ---------- */
INSERT INTO dbo.TBL_CD_LKP (CD_GRP, CD_VAL, CD_DESC) VALUES
 ('PLCY_STS','A1',N'Chờ phát hành'),
 ('PLCY_STS','A3',N'Đang hiệu lực'),
 ('PLCY_STS','B2',N'Mất hiệu lực - quá hạn đóng phí'),
 ('PLCY_STS','C1',N'Đã hủy'),
 ('CLM_STS','01',N'Mới tiếp nhận'),
 ('CLM_STS','02',N'Đang thẩm định'),
 ('CLM_STS','05',N'Đã duyệt'),
 ('CLM_STS','07',N'Từ chối'),
 ('CLM_STS','09',N'Đã chi trả'),
 ('CLM_TYP','OP',N'Điều trị ngoại trú'),
 ('CLM_TYP','IP',N'Điều trị nội trú'),
 ('CLM_TYP','AC',N'Tai nạn'),
 ('CLM_TYP','DT',N'Tử vong'),
 ('PAY_FREQ','M',N'Hàng tháng'),
 ('PAY_FREQ','Q',N'Hàng quý'),
 ('PAY_FREQ','S',N'Nửa năm'),
 ('PAY_FREQ','Y',N'Hàng năm');

INSERT INTO dbo.TBL_PRD_CD (PRD_CD, PRD_DESC, ACT_FLG) VALUES
 ('LIF1',N'An Tâm Trọn Đời','Y'),
 ('HLT1',N'Sức Khỏe Cơ Bản (ngừng bán 2018)','N'),
 ('HLT2',N'Sức Khỏe Vàng','Y'),
 ('ACC1',N'Tai Nạn 24/7','Y'),
 ('EDU1',N'Tương Lai Sáng','Y');

INSERT INTO dbo.TBL_AGT_MST (AGT_CD, AGT_NM, BR_CD, ACT_FLG) VALUES
 ('AG001',N'Phạm Thu Hà','HCM','Y'),
 ('AG002',N'Đỗ Quang Huy','HCM','Y'),
 ('AG003',N'Bùi Lan Anh','HAN','Y'),
 ('AG004',N'Võ Đức Thịnh','DAN','N'),
 ('AG005',N'Hoàng Mỹ Linh','HAN','Y'),
 ('AG006',N'Huỳnh Tấn Phát','CTO','Y'),
 ('AG007',N'Trần Bảo Ngọc','HCM','Y'),
 ('AG008',N'Lê Gia Khang','DAN','Y');
GO

/* ---------- Dữ liệu "cốt truyện" để demo ----------
   9001 Nguyễn Văn An   : hợp đồng đang hiệu lực + claim đang thẩm định (SOAP sẽ báo đã duyệt)
   9002 Trần Thị Bình   : 1 hợp đồng mất hiệu lực + 1 hợp đồng mã A9 (không có trong bảng mã)
   9003 Lê Minh Châu    : hợp đồng đã hủy
   9004 Lê Minh Châu    : bản ghi TRÙNG của 9003, đã xóa mềm (DEL_FLG = 'Y')            */
INSERT INTO dbo.TBL_CUST_MST (CUST_ID, CUST_NM, ID_NO, PHN_NO, BRTH_DT, GNDR_CD, ADDR_TXT, CRT_DT, UPD_USR, DEL_FLG) VALUES
 (9001,N'Nguyễn Văn An', '079090001234','0901234567','19880415','M',N'12 Nguyễn Trãi, Quận 1, TP.HCM','2019-03-01','migr_2019','N'),
 (9002,N'Trần Thị Bình', '079192005678','0912345678','19920722','F',N'45 Lê Lợi, Hải Châu, Đà Nẵng','2017-05-10','hthanh','N'),
 (9003,N'Lê Minh Châu',  '001085009012','0987654321','19851130',NULL,N'8 Kim Mã, Ba Đình, Hà Nội','2016-01-20','migr_2016','N'),
 (9004,N'Lê Minh Châu',  '001085009012','0987654321','19851130','M',N'8 Kim Ma, Ba Dinh, Ha Noi','2016-01-21','dup_import','Y');

INSERT INTO dbo.TBL_PLCY_MST (POL_NO, CUST_ID, PRD_CD, AGT_CD, STS_CD, EFF_DT, EXP_DT, PREM_AMT, PAY_FREQ, SUM_ASSD, FLG1, FLG2, RMK, CRT_DT, DEL_FLG) VALUES
 ('LA-2019-00123',9001,'LIF1','AG001','A3','2019-04-01','99991231',24000000,'Y',1000000000,'Y',NULL,N'KH ưu tiên','2019-03-25','N'),
 ('LA-2017-00456',9002,'HLT2','AG008','B2','2017-06-01','20270601', 1500000,'M', 300000000,'N',NULL,N'Quá hạn đóng phí từ 08/2025','2017-05-12','N'),
 ('LA-2021-00789',9002,'ACC1','AG008','A9','2021-09-15','20310915', 3600000,'Q', 500000000,'Y',NULL,N'Tạm ngưng chờ bổ sung hồ sơ khôi phục','2021-09-10','N'),
 ('LA-2016-00321',9003,'EDU1','AG003','C1','2016-02-01','20340201',18000000,'Y', 400000000,'N','X',N'KH hủy hợp đồng 2023','2016-01-25','N'),
 ('LA-2016-00322',9004,'EDU1','AG003','C1','2016-02-01','20340201',18000000,'Y', 400000000,'N',NULL,N'Bản ghi trùng - không dùng','2016-01-26','Y');

INSERT INTO dbo.TBL_CLM_HDR (CLM_NO, POL_NO, CLM_TYP, CLM_DT, CLM_AMT, STS_CD, LST_SYNC_DT, RMK) VALUES
 ('CL-2026-000501','LA-2019-00123','IP','2026-11-28',45000000,'02','2026-12-01',N'Nằm viện 5 ngày'),
 ('CL-2024-000318','LA-2019-00123','OP','2024-03-10', 2500000,'09','2024-04-02',NULL),
 ('CL-2022-000207','LA-2021-00789','AC','2022-07-19',12000000,'07','2022-08-15',N'Thiếu hồ sơ y tế');
GO

/* ---------- Sinh dữ liệu tự động ---------- */
DECLARE @Ho  TABLE (k int PRIMARY KEY, v nvarchar(20));
DECLARE @Dem TABLE (k int PRIMARY KEY, v nvarchar(20));
DECLARE @Ten TABLE (k int PRIMARY KEY, v nvarchar(20));
DECLARE @Tp  TABLE (k int PRIMARY KEY, v nvarchar(50));

INSERT @Ho  VALUES (0,N'Nguyễn'),(1,N'Trần'),(2,N'Lê'),(3,N'Phạm'),(4,N'Hoàng'),
                   (5,N'Huỳnh'),(6,N'Võ'),(7,N'Đặng'),(8,N'Bùi'),(9,N'Đỗ');
INSERT @Dem VALUES (0,N'Văn'),(1,N'Thị'),(2,N'Minh'),(3,N'Thanh'),(4,N'Ngọc'),(5,N'Quốc'),(6,N'Hoài');
INSERT @Ten VALUES (0,N'Anh'),(1,N'Bảo'),(2,N'Chi'),(3,N'Dũng'),(4,N'Giang'),(5,N'Hùng'),
                   (6,N'Khoa'),(7,N'Lan'),(8,N'Mai'),(9,N'Nam'),(10,N'Phúc'),(11,N'Trang');
INSERT @Tp  VALUES (0,N'TP.HCM'),(1,N'Hà Nội'),(2,N'Đà Nẵng'),(3,N'Cần Thơ'),(4,N'Bình Dương'),(5,N'Đồng Nai');

;WITH n AS (
    SELECT TOP (200) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.TBL_CUST_MST (CUST_ID, CUST_NM, ID_NO, PHN_NO, BRTH_DT, GNDR_CD, ADDR_TXT, CRT_DT, UPD_USR, DEL_FLG)
SELECT
    1000 + n.i,
    h.v + N' ' + d.v + N' ' + t.v,
    '079' + RIGHT('000000000' + CAST(100000000 + n.i * 7919 AS varchar(9)), 9),
    CASE WHEN n.i % 13 = 0 THEN NULL
         ELSE '09' + RIGHT('00000000' + CAST((n.i * 104729) % 100000000 AS varchar(8)), 8) END,
    CONVERT(varchar(8), DATEADD(DAY, -((n.i * 373) % 18000), CAST('2004-01-01' AS date)), 112),
    CASE WHEN n.i % 17 = 0 THEN NULL WHEN d.k = 1 THEN 'F' WHEN d.k = 0 THEN 'M'
         WHEN n.i % 2 = 0 THEN 'F' ELSE 'M' END,
    N'Số ' + CAST(n.i % 300 + 1 AS nvarchar(5)) + N' đường số ' + CAST(n.i % 40 + 1 AS nvarchar(5)) + N', ' + tp.v,
    DATEADD(DAY, n.i * 9, CAST('2012-01-01' AS datetime)),
    CASE n.i % 4 WHEN 0 THEN 'migr_2012' WHEN 1 THEN 'hthanh' WHEN 2 THEN 'nvminh' ELSE NULL END,
    CASE WHEN n.i % 50 = 0 THEN 'Y' ELSE 'N' END
FROM n
JOIN @Ho  h  ON h.k  = (n.i * 7) % 10
JOIN @Dem d  ON d.k  = (n.i * 3) % 7
JOIN @Ten t  ON t.k  = (n.i * 5) % 12
JOIN @Tp  tp ON tp.k = n.i % 6;

;WITH n AS (
    SELECT TOP (300) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
), p AS (
    SELECT
        i,
        2015 + i % 10 AS yr,
        CASE i % 5 WHEN 0 THEN 'LIF1' WHEN 1 THEN 'HLT2' WHEN 2 THEN 'ACC1' WHEN 3 THEN 'EDU1' ELSE 'HLT1' END AS prd,
        CAST(5 + (i * 13) % 46 AS decimal(18,0)) * 1000000 AS prem   -- decimal để tránh tràn int
    FROM n
)
INSERT INTO dbo.TBL_PLCY_MST (POL_NO, CUST_ID, PRD_CD, AGT_CD, STS_CD, EFF_DT, EXP_DT, PREM_AMT, PAY_FREQ, SUM_ASSD, FLG1, FLG2, RMK, CRT_DT, DEL_FLG)
SELECT
    'LA-' + CAST(yr AS varchar(4)) + '-' + CAST(10000 + i AS varchar(5)),
    1000 + (i * 37) % 200 + 1,
    prd,
    'AG00' + CAST(i % 8 + 1 AS varchar(1)),
    CASE i % 10 WHEN 6 THEN 'B2' WHEN 7 THEN 'C1' WHEN 8 THEN 'A1' WHEN 9 THEN 'A9' ELSE 'A3' END,
    DATEFROMPARTS(yr, i % 12 + 1, i % 28 + 1),
    CASE WHEN prd = 'LIF1' THEN '99991231'
         WHEN i % 29 = 0 THEN NULL
         ELSE CONVERT(varchar(8), DATEADD(YEAR, CASE prd WHEN 'EDU1' THEN 18 WHEN 'ACC1' THEN 10 ELSE 15 END,
                                          DATEFROMPARTS(yr, i % 12 + 1, i % 28 + 1)), 112) END,
    prem,
    CASE i % 4 WHEN 0 THEN 'Y' WHEN 1 THEN 'S' WHEN 2 THEN 'Q' ELSE 'M' END,
    prem * (20 + i % 30),
    CASE WHEN i % 3 = 0 THEN 'Y' ELSE 'N' END,
    CASE WHEN i % 41 = 0 THEN 'X' ELSE NULL END,
    CASE WHEN i % 23 = 0 THEN N'Chuyển từ hệ thống cũ 2012'
         WHEN i % 31 = 0 THEN N'KH yêu cầu đổi địa chỉ nhận thư' ELSE NULL END,
    DATEADD(DAY, -7, DATEFROMPARTS(yr, i % 12 + 1, i % 28 + 1)),
    CASE WHEN i % 60 = 0 THEN 'Y' ELSE 'N' END
FROM p;

/* Claim cho các hợp đồng sinh tự động có số thứ tự chẵn */
;WITH p AS (
    SELECT POL_NO, EFF_DT, PRD_CD, CAST(RIGHT(POL_NO, 5) AS int) - 10000 AS i
    FROM dbo.TBL_PLCY_MST
    WHERE POL_NO LIKE 'LA-____-1____' AND EFF_DT IS NOT NULL
), c AS (
    SELECT p.*,
           CASE WHEN DATEADD(DAY, (i * 11) % 600 + 30, EFF_DT) > '2026-12-15' THEN CAST('2026-12-15' AS datetime)
                ELSE DATEADD(DAY, (i * 11) % 600 + 30, EFF_DT) END AS clm_dt
    FROM p
    WHERE i % 2 = 0
)
INSERT INTO dbo.TBL_CLM_HDR (CLM_NO, POL_NO, CLM_TYP, CLM_DT, CLM_AMT, STS_CD, LST_SYNC_DT, RMK)
SELECT
    'CL-' + CAST(YEAR(clm_dt) AS varchar(4)) + '-' + RIGHT('000000' + CAST(100000 + i AS varchar(6)), 6),
    POL_NO,
    CASE PRD_CD WHEN 'ACC1' THEN 'AC'
                WHEN 'LIF1' THEN CASE WHEN i % 20 = 0 THEN 'DT' ELSE 'IP' END
                WHEN 'EDU1' THEN 'AC'
                ELSE CASE WHEN i % 4 = 0 THEN 'IP' ELSE 'OP' END END,
    clm_dt,
    (1 + (i * 7) % 80) * 500000,
    CASE i % 5 WHEN 0 THEN '01' WHEN 1 THEN '02' WHEN 2 THEN '05' WHEN 3 THEN '07' ELSE '09' END,
    CASE WHEN clm_dt > '2026-10-01' THEN DATEADD(DAY, -(i % 40), CAST('2026-12-20' AS datetime))
         ELSE DATEADD(DAY, 20, clm_dt) END,
    CASE WHEN i % 7 = 0 THEN N'Bổ sung hóa đơn' ELSE NULL END
FROM c;
GO
