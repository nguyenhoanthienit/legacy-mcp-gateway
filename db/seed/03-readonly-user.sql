/* Login dành riêng cho MCP server: CHỈ ĐỌC.
   Mật khẩu truyền vào qua biến sqlcmd $(READER_PASSWORD). */
USE master;
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'mcp_reader')
    CREATE LOGIN mcp_reader WITH PASSWORD = '$(READER_PASSWORD)', CHECK_POLICY = ON, DEFAULT_DATABASE = LOTUS_CORE;
ELSE
    ALTER LOGIN mcp_reader WITH PASSWORD = '$(READER_PASSWORD)';
GO

USE LOTUS_CORE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'mcp_reader')
    CREATE USER mcp_reader FOR LOGIN mcp_reader;
GO
ALTER ROLE db_datareader ADD MEMBER mcp_reader;
DENY INSERT, UPDATE, DELETE, EXECUTE, ALTER ON SCHEMA::dbo TO mcp_reader;
GO
