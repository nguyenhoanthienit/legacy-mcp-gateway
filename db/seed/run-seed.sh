#!/usr/bin/env bash
# Chạy trong container legacy-sql-init. Tạo DB LOTUS_CORE, nạp dữ liệu giả, tạo login chỉ đọc.
# Mặc định chỉ seed một lần. Muốn seed lại từ đầu: FORCE_RESEED=1 docker compose up legacy-sql-init
set -euo pipefail

SQLCMD=/opt/mssql-tools18/bin/sqlcmd
HOST=legacy-sql
run() { "$SQLCMD" -S "$HOST" -U sa -P "$SA_PASSWORD" -C -b "$@"; }

EXISTS=$(run -h -1 -W -Q "SET NOCOUNT ON; SELECT CASE WHEN DB_ID('LOTUS_CORE') IS NULL THEN 0 ELSE 1 END" | tr -d '[:space:]')

if [[ "$EXISTS" == "1" && "${FORCE_RESEED:-0}" != "1" ]]; then
  echo "LOTUS_CORE da ton tai -> bo qua seed. (Dat FORCE_RESEED=1 de seed lai.)"
  exit 0
fi

echo "==> 01-schema.sql";        run -i /seed/01-schema.sql
echo "==> 02-seed.sql";          run -i /seed/02-seed.sql
echo "==> 03-readonly-user.sql"; run -v READER_PASSWORD="$READER_PASSWORD" -i /seed/03-readonly-user.sql

echo "==> Kiem tra nhanh"
run -d LOTUS_CORE -W -Q "SET NOCOUNT ON;
SELECT 'TBL_CUST_MST' AS TBL, COUNT(*) AS ROWS_CNT FROM dbo.TBL_CUST_MST
UNION ALL SELECT 'TBL_PLCY_MST', COUNT(*) FROM dbo.TBL_PLCY_MST
UNION ALL SELECT 'TBL_CLM_HDR',  COUNT(*) FROM dbo.TBL_CLM_HDR;"

echo "Seed xong."
