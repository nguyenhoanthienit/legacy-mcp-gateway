/* =====================================================================
   LOTUS ASSURANCE - CORE POLICY SYSTEM (giả lập, "viết từ ~2008")
   Mọi tên công ty, người, số giấy tờ trong DB này đều là GIẢ.

   Schema được cố tình làm "xấu" giống hệ thống cũ ngoài đời:
   - Tên bảng/cột viết tắt khó đoán (TBL_PLCY_MST, STS_CD, FLG1...)
   - Không có khóa ngoại (FK) giữa các bảng
   - Ngày tháng lưu lẫn lộn: có cột datetime, có cột varchar 'YYYYMMDD'
   - Bảng mã TBL_CD_LKP thiếu một số mã đang được dùng (ví dụ A9)
   - Xóa mềm bằng DEL_FLG = 'Y', có bản ghi khách hàng trùng
   - Trạng thái claim trong DB là bản sao cũ; nguồn đúng là SOAP service
   ===================================================================== */

IF DB_ID('LOTUS_CORE') IS NOT NULL
BEGIN
    ALTER DATABASE LOTUS_CORE SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE LOTUS_CORE;
END
GO

CREATE DATABASE LOTUS_CORE;
GO

USE LOTUS_CORE;
GO

/* Bảng mã dùng chung - KHÔNG đầy đủ (cố ý) */
CREATE TABLE dbo.TBL_CD_LKP (
    CD_GRP   varchar(10)   NOT NULL,   -- PLCY_STS, CLM_STS, CLM_TYP, PAY_FREQ
    CD_VAL   varchar(2)    NOT NULL,
    CD_DESC  nvarchar(100) NULL,
    CONSTRAINT PK_TBL_CD_LKP PRIMARY KEY (CD_GRP, CD_VAL)
);

/* Sản phẩm bảo hiểm */
CREATE TABLE dbo.TBL_PRD_CD (
    PRD_CD   char(4)       NOT NULL CONSTRAINT PK_TBL_PRD_CD PRIMARY KEY,
    PRD_DESC nvarchar(200) NULL,
    ACT_FLG  char(1)       NOT NULL CONSTRAINT DF_PRD_ACT DEFAULT ('Y')
);

/* Đại lý */
CREATE TABLE dbo.TBL_AGT_MST (
    AGT_CD   varchar(10)   NOT NULL CONSTRAINT PK_TBL_AGT_MST PRIMARY KEY,
    AGT_NM   nvarchar(100) NULL,
    BR_CD    char(3)       NULL,       -- mã chi nhánh: HCM, HAN, DAN...
    ACT_FLG  char(1)       NULL
);

/* Khách hàng - có dữ liệu cá nhân (PII) */
CREATE TABLE dbo.TBL_CUST_MST (
    CUST_ID  int           NOT NULL CONSTRAINT PK_TBL_CUST_MST PRIMARY KEY,
    CUST_NM  nvarchar(150) NOT NULL,
    ID_NO    varchar(20)   NULL,       -- số CCCD/CMND (PII)
    PHN_NO   varchar(15)   NULL,       -- số điện thoại (PII)
    BRTH_DT  varchar(8)    NULL,       -- ngày sinh dạng text 'YYYYMMDD' (!)
    GNDR_CD  char(1)       NULL,       -- M/F, có thể NULL
    ADDR_TXT nvarchar(300) NULL,
    CRT_DT   datetime      NOT NULL CONSTRAINT DF_CUST_CRT DEFAULT (GETDATE()),
    UPD_USR  varchar(20)   NULL,
    DEL_FLG  char(1)       NOT NULL CONSTRAINT DF_CUST_DEL DEFAULT ('N')
);

/* Hợp đồng - không có FK tới khách hàng/sản phẩm (cố ý) */
CREATE TABLE dbo.TBL_PLCY_MST (
    POL_NO   varchar(20)   NOT NULL CONSTRAINT PK_TBL_PLCY_MST PRIMARY KEY,
    CUST_ID  int           NOT NULL,
    PRD_CD   char(4)       NOT NULL,
    AGT_CD   varchar(10)   NULL,
    STS_CD   char(2)       NOT NULL,   -- xem TBL_CD_LKP nhóm PLCY_STS (thiếu A9)
    EFF_DT   datetime      NULL,       -- ngày hiệu lực: datetime
    EXP_DT   varchar(8)    NULL,       -- ngày hết hạn: text 'YYYYMMDD', '99991231' = trọn đời
    PREM_AMT decimal(18,0) NULL,       -- phí bảo hiểm mỗi kỳ (VND)
    PAY_FREQ char(1)       NULL,       -- M/Q/S/Y
    SUM_ASSD decimal(18,0) NULL,       -- số tiền bảo hiểm (VND)
    FLG1     char(1)       NULL,       -- 'Y' = tự động tái tục (không ai ghi lại ở đâu)
    FLG2     char(1)       NULL,       -- không còn dùng
    RMK      nvarchar(500) NULL,
    CRT_DT   datetime      NOT NULL CONSTRAINT DF_PLCY_CRT DEFAULT (GETDATE()),
    DEL_FLG  char(1)       NOT NULL CONSTRAINT DF_PLCY_DEL DEFAULT ('N')
);
CREATE INDEX IX_PLCY_CUST ON dbo.TBL_PLCY_MST (CUST_ID);

/* Yêu cầu bồi thường - STS_CD là bản sao cũ, đồng bộ theo LST_SYNC_DT */
CREATE TABLE dbo.TBL_CLM_HDR (
    CLM_NO      varchar(20)   NOT NULL CONSTRAINT PK_TBL_CLM_HDR PRIMARY KEY,
    POL_NO      varchar(20)   NOT NULL,
    CLM_TYP     char(2)       NOT NULL,   -- OP/IP/AC/DT
    CLM_DT      datetime      NOT NULL,
    CLM_AMT     decimal(18,0) NULL,       -- số tiền yêu cầu (VND)
    STS_CD      varchar(2)    NULL,       -- 01/02/05/07/09 (có thể lệch so với SOAP)
    LST_SYNC_DT datetime      NULL,
    RMK         nvarchar(500) NULL
);
CREATE INDEX IX_CLM_POL ON dbo.TBL_CLM_HDR (POL_NO);
GO
