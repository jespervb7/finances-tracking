# AGENTS.md

Personal finance tracking, built on a SQL database project.

## Layout
- `finances-database/`: SDK-style SQL project (`Microsoft.Build.Sql`, targeting Azure SQL).
  - One folder per schema. The schema's `CREATE SCHEMA` file sits in that folder, named after the schema.
  - Tables go in `<schema>/Tables/<table>.sql`, one object per file.

## Build
- `dotnet build finances-database/finances-database.sqlproj` (also the default VS Code build task).
- Needs the .NET SDK.

## SQL conventions
- Use PascalCase for schema, table and column names, and bracket-quote every identifier: `[Schema].[Table]`.
- Schemas group tables by subject, such as `[Bank]` or `[Budget]`.
- Table names are singular: `[Bank].[Transaction]`, not `[Bank].[Transactions]`.
- Primary and foreign key columns end in `ID`, always in capitals: `TransactionID`, not `TransactionId`.
- Primary and foreign keys are version 4 UUIDs (`UNIQUEIDENTIFIER`). The application usually supplies them; give the primary key `DEFAULT NEWID()` as a fallback.
- Make the primary key `NONCLUSTERED`, because random UUIDs fragment a clustered index. Put the clustered index on `CreatedAt`.
- Store money as a signed `DECIMAL(19,4)` in one amount column: positive for money in, negative for money out.
- Every table ends with these columns, in this order:
  - `CreatedAt` and `ModifiedAt`: `DATETIME2`, UTC, default `SYSUTCDATETIME()`.
  - `CreatedBy` and `ModifiedBy`: `NVARCHAR(128)`, default `SUSER_SNAME()`.
  - The application sets `ModifiedAt` and `ModifiedBy` on every update. Don't use triggers for this.
- Name constraints and indexes explicitly, with an uppercase prefix: `PK_<Schema>_<Table>`, `FK_<Table>_<ReferencedTable>`, `DF_<Table>_<Column>`, `UQ_<Table>_<Columns>`, `IX_<Table>_<Columns>`.
- Start every table file with a short comment saying what one row represents.

## Data sources
  - ING CSV exports (`<IBAN>_<dd-mm-yyyy>_<dd-mm-yyyy>.csv`) use a semicolon separator and quote every field.
  - Dates are `yyyymmdd`, amounts use a decimal comma and are always positive. `Af`/`Bij` gives the direction.
  - Date ranges of exports overlap, so the same transaction appears in more than one file.

## Privacy
- Transaction data is personal financial data. Never commit CSV exports or real transaction rows, and never send them to external services.
