-- One row per line of an ING current-account CSV export, as imported.
-- Source columns are stored as text, exactly as exported, so a load never fails
-- on formatting (dates are yyyymmdd, amounts use a decimal comma such as "7,50").
-- Each transaction is stored once: RowHash is unique, so rows already loaded from an
-- overlapping export are rejected. Typing (such as signed DECIMAL(19,4) amounts)
-- belongs in a later table.
CREATE TABLE [Bank].[IngTransaction]
(
    [IngTransactionID]  UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_IngTransaction_IngTransactionID] DEFAULT (NEWID()),

    -- Source columns (ING header name in comments)
    [Datum]             NVARCHAR (8)    NULL,  -- Datum: yyyymmdd
    [NaamOmschrijving]  NVARCHAR (200)  NULL,  -- Naam / Omschrijving
    [Rekening]          NVARCHAR (34)   NULL,  -- Rekening: own IBAN
    [Tegenrekening]     NVARCHAR (34)   NULL,  -- Tegenrekening: counterparty IBAN
    [Code]              NVARCHAR (10)   NULL,  -- Code: e.g. OV, BA, GT, IC
    [AfBij]             NVARCHAR (3)    NULL,  -- Af Bij: "Af" (debit) or "Bij" (credit)
    [BedragEur]         NVARCHAR (20)   NULL,  -- Bedrag (EUR): always positive, decimal comma
    [Mutatiesoort]      NVARCHAR (50)   NULL,  -- Mutatiesoort: e.g. Overschrijving, Betaalautomaat
    [Mededelingen]      NVARCHAR (1000) NULL,  -- Mededelingen: free-text details
    [SaldoNaMutatie]    NVARCHAR (20)   NULL,  -- Saldo na mutatie: balance after, decimal comma
    [Tag]               NVARCHAR (200)  NULL,  -- Tag

    [SourceFile]        NVARCHAR (260)  NOT NULL,  -- CSV file the row was loaded from

    -- Hash of the transaction, computed by the loading application, used to find the
    -- same transaction loaded from overlapping exports. The application chooses the
    -- algorithm and the columns; it must hash the same way on every load.
    [RowHash]           VARBINARY (64)  NOT NULL,

    -- Audit columns
    [CreatedAt]         DATETIME2       NOT NULL CONSTRAINT [DF_IngTransaction_CreatedAt]  DEFAULT (SYSUTCDATETIME()),
    [CreatedBy]         NVARCHAR (128)  NOT NULL CONSTRAINT [DF_IngTransaction_CreatedBy]  DEFAULT (SUSER_SNAME()),
    [ModifiedAt]        DATETIME2       NOT NULL CONSTRAINT [DF_IngTransaction_ModifiedAt] DEFAULT (SYSUTCDATETIME()),
    [ModifiedBy]        NVARCHAR (128)  NOT NULL CONSTRAINT [DF_IngTransaction_ModifiedBy] DEFAULT (SUSER_SNAME()),

    CONSTRAINT [PK_Bank_IngTransaction] PRIMARY KEY NONCLUSTERED ([IngTransactionID] ASC),
    CONSTRAINT [UQ_IngTransaction_RowHash] UNIQUE NONCLUSTERED ([RowHash] ASC)
);
GO

CREATE CLUSTERED INDEX [IX_IngTransaction_CreatedAt]
    ON [Bank].[IngTransaction] ([CreatedAt] ASC);
