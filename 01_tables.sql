/*
    CPortal mock database - tables, keys, checks, indexes and sequences
    Built from: CPortal_Mock_Database_Design (35 tables), the 15 CPortal WSDLs and the existing mock seeds.
    Safe to run more than once: each object is created only if it does not exist.
    Run in the mock database, for example:  USE DEMobile_Dev;
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
IF OBJECT_ID('dbo.seq_BarcodeNumb') IS NULL
CREATE SEQUENCE dbo.seq_BarcodeNumb AS BIGINT START WITH 500001 INCREMENT BY 1;
GO
IF OBJECT_ID('dbo.seq_EventGlobalSeqNumb') IS NULL
CREATE SEQUENCE dbo.seq_EventGlobalSeqNumb AS BIGINT START WITH 600001 INCREMENT BY 1;
GO
-- Member: A person: name, birth date, SSN, phone numbers, email
IF OBJECT_ID(N'dbo.Member', N'U') IS NULL
BEGIN
CREATE TABLE dbo.Member (
 MemberMciIdno BIGINT NOT NULL,
 ScenarioCode NVARCHAR(20) NULL,
 MemberName NVARCHAR(60) NULL,
 FullDisplayName NVARCHAR(60) NULL,
 LastName NVARCHAR(20) NULL,
 FirstName NVARCHAR(16) NULL,
 MemberSsnNumb INT NULL,
 BirthDate DATETIME2(0) NULL,
 ContactEml NVARCHAR(100) NULL,
 PhoneNumb BIGINT NULL,
 MiddleName NVARCHAR(20) NULL,
 SuffixName NVARCHAR(60) NULL,
 FullName NVARCHAR(60) NULL,
 ChildName NVARCHAR(60) NULL,
 CellPhoneNumb BIGINT NULL,
 HomePhoneNumb BIGINT NULL,
 WorkPhoneNumb BIGINT NULL,
 FamilyViolenceIndc NVARCHAR(1) NULL,
 DescriptionIdentifyingMarksText NVARCHAR(500) NULL,
 CreateDate DATETIME2(0) NULL,
 PagerCellNumb BIGINT NULL,
 CONSTRAINT PK_Member PRIMARY KEY (MemberMciIdno),
 CONSTRAINT CK_Member_MemberMciIdno CHECK (MemberMciIdno BETWEEN 1 AND 9999999999)
);
END
GO
-- Case: A child-support case: status, worker, county, money totals
IF OBJECT_ID(N'dbo.[Case]', N'U') IS NULL
BEGIN
CREATE TABLE dbo.[Case] (
 CaseIdno INT NOT NULL,
 ScenarioCode NVARCHAR(20) NULL,
 RespondInitCode NVARCHAR(10) NULL,
 StatusCaseCode NVARCHAR(10) NULL,
 TypeCaseCode NVARCHAR(10) NULL,
 IvaCaseWelfareIdno BIGINT NULL,
 IveCaseWelfareIdno BIGINT NULL,
 WorkerLastName NVARCHAR(60) NULL,
 WorkerFirstName NVARCHAR(60) NULL,
 WorkerMiddleName NVARCHAR(60) NULL,
 WorkerSuffixName NVARCHAR(60) NULL,
 WorkerNameText NVARCHAR(500) NULL,
 CountyIdno INT NULL,
 CountyName NVARCHAR(60) NULL,
 CaseCategoryCode NVARCHAR(10) NULL,
 TotArrearsAmnt DECIMAL(18,2) NULL,
 TotAssignArrAmnt DECIMAL(18,2) NULL,
 TotFutureAmnt DECIMAL(18,2) NULL,
 TotDistHeldAmnt DECIMAL(18,2) NULL,
 TotUnassignedArrAmnt DECIMAL(18,2) NULL,
 LastPayDate DATETIME2(0) NULL,
 DashboardCaseSummaryMessage NVARCHAR(100) NULL,
 TotArrAdjAmnt DECIMAL(18,2) NULL,
 TotDirPayCreditAmnt DECIMAL(18,2) NULL,
 TotMonthlyDiffAmnt DECIMAL(18,2) NULL,
 TotMonthlyPaymentAmnt DECIMAL(18,2) NULL,
 TotMonthToDateAmnt DECIMAL(18,2) NULL,
 TotDisburseCpAmnt DECIMAL(18,2) NULL,
 TotDisburseAgencyAmnt DECIMAL(18,2) NULL,
 TotEndingBalAmnt DECIMAL(18,2) NULL,
 TotDisbursementHeldAmnt DECIMAL(18,2) NULL,
 TotHeldDisbursementAmnt DECIMAL(18,2) NULL,
 BeginObligationDate DATETIME2(0) NULL,
 EndObligationDate DATETIME2(0) NULL,
 CONSTRAINT PK_Case PRIMARY KEY (CaseIdno),
 CONSTRAINT CK_Case_CaseIdno CHECK (CaseIdno BETWEEN 1 AND 999999)
);
END
GO
-- UserAccount: Who can log in: user id, password state, security answers, tokens
IF OBJECT_ID(N'dbo.UserAccount', N'U') IS NULL
BEGIN
CREATE TABLE dbo.UserAccount (
 SignedOnUserID NVARCHAR(125) NOT NULL,
 ScenarioCode NVARCHAR(20) NULL,
 IamExternalLoginID NVARCHAR(125) NULL,
 MemberMciIdno BIGINT NULL,
 CaseIdno INT NULL,
 PasswordText NVARCHAR(64) NULL,
 StatusCode NVARCHAR(1) NULL,
 ReasonCode NVARCHAR(2) NULL,
 PasswordActivatedIndc NVARCHAR(1) NULL,
 LastLoginDttm DATETIME2(0) NULL,
 AuthenticationTicket NVARCHAR(100) NULL,
 TemporaryPasswordText NVARCHAR(60) NULL,
 EventGlobalSeqNumb BIGINT NULL,
 SecurityAnswerOneText NVARCHAR(20) NULL,
 SecurityAnswerTwoText NVARCHAR(20) NULL,
 SecurityAnswerThreeText NVARCHAR(20) NULL,
 SecurityAnswerFourText NVARCHAR(20) NULL,
 SecurityQuestionOneID INT NULL,
 SecurityQuestionTwoID INT NULL,
 SecurityQuestionThreeID INT NULL,
 SecurityQuestionFourID INT NULL,
 WorkerUpdateID NVARCHAR(30) NULL,
 AuthToken NVARCHAR(100) NULL,
 JwtToken NVARCHAR(100) NULL,
 PcnUrl NVARCHAR(100) NULL,
 NoticeID NVARCHAR(8) NULL,
 NoticeTransmissionCode NVARCHAR(1) NULL,
 CONSTRAINT PK_UserAccount PRIMARY KEY (SignedOnUserID),
 CONSTRAINT FK_UserAccount_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno),
 CONSTRAINT FK_UserAccount_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_UserAccount_MemberMciIdno')
 CREATE INDEX IX_UserAccount_MemberMciIdno ON dbo.UserAccount (MemberMciIdno);
GO
-- SecurityQuestion: The list of security questions
IF OBJECT_ID(N'dbo.SecurityQuestion', N'U') IS NULL
BEGIN
CREATE TABLE dbo.SecurityQuestion (
 QuestionID INT NOT NULL,
 Question NVARCHAR(100) NULL,
 CONSTRAINT PK_SecurityQuestion PRIMARY KEY (QuestionID)
);
END
GO
-- ScreenBlocked: Screens a member is not allowed to see
IF OBJECT_ID(N'dbo.ScreenBlocked', N'U') IS NULL
BEGIN
CREATE TABLE dbo.ScreenBlocked (
 MemberMciIdno BIGINT NOT NULL,
 ScreenID NVARCHAR(50) NOT NULL,
 CONSTRAINT PK_ScreenBlocked PRIMARY KEY (MemberMciIdno, ScreenID),
 CONSTRAINT FK_ScreenBlocked_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno)
);
END
GO
-- MemberAddress: A person's addresses, one row per address type
IF OBJECT_ID(N'dbo.MemberAddress', N'U') IS NULL
BEGIN
CREATE TABLE dbo.MemberAddress (
 MemberMciIdno BIGINT NOT NULL,
 TypeAddressCode NVARCHAR(10) NOT NULL,
 CityAddr NVARCHAR(28) NULL,
 AttnAddr NVARCHAR(40) NULL,
 Line1Addr NVARCHAR(50) NULL,
 Line2Addr NVARCHAR(50) NULL,
 StateAddr NVARCHAR(2) NULL,
 ZipAddr NVARCHAR(15) NULL,
 CountryAddr NVARCHAR(2) NULL,
 StatusCode NVARCHAR(1) NULL,
 DescriptionCommentsText NVARCHAR(1000) NULL,
 ReasonCode NVARCHAR(2) NULL,
 DescriptionReasonText NVARCHAR(1000) NULL,
 DescriptionCommentsOtherText NVARCHAR(1000) NULL,
 WorkerUpdateID NVARCHAR(30) NULL,
 EventGlobalSeqNumb BIGINT NULL,
 CONSTRAINT PK_MemberAddress PRIMARY KEY (MemberMciIdno, TypeAddressCode),
 CONSTRAINT FK_MemberAddress_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno)
);
END
GO
-- MemberEmployer: A person's employers and income sources
IF OBJECT_ID(N'dbo.MemberEmployer', N'U') IS NULL
BEGIN
CREATE TABLE dbo.MemberEmployer (
 RowID INT IDENTITY(1,1) NOT NULL,
 DescriptionContactOtherText NVARCHAR(500) NULL,
 OtherPartyName NVARCHAR(60) NULL,
 EmployerPrimeIndc NVARCHAR(1) NULL,
 Line1Addr NVARCHAR(50) NULL,
 Line2Addr NVARCHAR(50) NULL,
 CityAddr NVARCHAR(28) NULL,
 ZipAddr NVARCHAR(15) NULL,
 StateAddr NVARCHAR(2) NULL,
 CountryAddr NVARCHAR(2) NULL,
 StatusCode NVARCHAR(1) NULL,
 MemberMciIdno BIGINT NULL,
 TypeEmploymentCode NVARCHAR(2) NULL,
 EmployerName NVARCHAR(40) NULL,
 AttnAddr NVARCHAR(40) NULL,
 PhoneNumb BIGINT NULL,
 BeginEmploymentDate DATETIME2(0) NULL,
 DescriptionCommentsText NVARCHAR(1000) NULL,
 ReasonCode NVARCHAR(2) NULL,
 DescriptionReasonText NVARCHAR(1000) NULL,
 WorkerUpdateID NVARCHAR(30) NULL,
 EventGlobalSeqNumb BIGINT NULL,
 CONSTRAINT PK_MemberEmployer PRIMARY KEY (RowID),
 CONSTRAINT FK_MemberEmployer_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_MemberEmployer_MemberMciIdno')
 CREATE INDEX IX_MemberEmployer_MemberMciIdno ON dbo.MemberEmployer (MemberMciIdno);
GO
-- MemberPaymentMethod: A person's bank details and how they get paid
IF OBJECT_ID(N'dbo.MemberPaymentMethod', N'U') IS NULL
BEGIN
CREATE TABLE dbo.MemberPaymentMethod (
 MemberMciIdno BIGINT NOT NULL,
 MediumDisburseCode NVARCHAR(10) NULL,
 BankName NVARCHAR(50) NULL,
 BankLine1Addr NVARCHAR(50) NULL,
 BankLine2Addr NVARCHAR(50) NULL,
 BankCityAddr NVARCHAR(28) NULL,
 BankStateAddr NVARCHAR(2) NULL,
 BankZipAddr NVARCHAR(15) NULL,
 BankPhoneNumb BIGINT NULL,
 BankAccountCode NVARCHAR(10) NULL,
 BankRoutingNumb BIGINT NULL,
 BankAccountNumb BIGINT NULL,
 DirectDepositCode NVARCHAR(10) NULL,
 CONSTRAINT PK_MemberPaymentMethod PRIMARY KEY (MemberMciIdno),
 CONSTRAINT FK_MemberPaymentMethod_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno)
);
END
GO
-- MemberNameChange: A request to change a person's name
IF OBJECT_ID(N'dbo.MemberNameChange', N'U') IS NULL
BEGIN
CREATE TABLE dbo.MemberNameChange (
 RowID INT IDENTITY(1,1) NOT NULL,
 MemberMciIdno BIGINT NULL,
 FormerFirstName NVARCHAR(16) NULL,
 FormerMiddleName NVARCHAR(20) NULL,
 FormerLastName NVARCHAR(20) NULL,
 FormerSuffixName NVARCHAR(4) NULL,
 CurrentFirstName NVARCHAR(16) NULL,
 CurrentMiddleName NVARCHAR(20) NULL,
 CurrentLastName NVARCHAR(20) NULL,
 CurrentSuffixName NVARCHAR(4) NULL,
 BirthDate DATETIME2(0) NULL,
 MemberSsnNumb INT NULL,
 CaseIdno INT NULL,
 SecondCaseIdno INT NULL,
 AttnAddr NVARCHAR(40) NULL,
 Line1Addr NVARCHAR(50) NULL,
 Line2Addr NVARCHAR(50) NULL,
 CityAddr NVARCHAR(28) NULL,
 StateAddr NVARCHAR(2) NULL,
 Zip1Addr NVARCHAR(15) NULL,
 Zip2Addr NVARCHAR(15) NULL,
 CountryAddr NVARCHAR(2) NULL,
 PhoneNumb BIGINT NULL,
 CONSTRAINT PK_MemberNameChange PRIMARY KEY (RowID),
 CONSTRAINT FK_MemberNameChange_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno),
 CONSTRAINT FK_MemberNameChange_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_MemberNameChange_MemberMciIdno')
 CREATE INDEX IX_MemberNameChange_MemberMciIdno ON dbo.MemberNameChange (MemberMciIdno);
GO
-- CaseMember: Who is on which case and in what role
IF OBJECT_ID(N'dbo.CaseMember', N'U') IS NULL
BEGIN
CREATE TABLE dbo.CaseMember (
 CaseIdno INT NOT NULL,
 MemberMciIdno BIGINT NOT NULL,
 CaseRelationshipCode NVARCHAR(10) NULL,
 StatusCaseCode NVARCHAR(10) NULL,
 OtherPartyName NVARCHAR(60) NULL,
 OtherPartyMemberMciIdno BIGINT NULL,
 OtherPartyCaseRelationshipCode NVARCHAR(10) NULL,
 CaseMemberBothCode NVARCHAR(10) NULL,
 DependentFirstName NVARCHAR(60) NULL,
 RestrictedIndc NVARCHAR(1) NULL,
 RespondInitCode NVARCHAR(10) NULL,
 TypeCaseCode NVARCHAR(10) NULL,
 MtdCurSupOwedAmnt DECIMAL(18,2) NULL,
 CONSTRAINT PK_CaseMember PRIMARY KEY (CaseIdno, MemberMciIdno),
 CONSTRAINT FK_CaseMember_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno),
 CONSTRAINT FK_CaseMember_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_CaseMember_MemberMciIdno')
 CREATE INDEX IX_CaseMember_MemberMciIdno ON dbo.CaseMember (MemberMciIdno);
GO
-- CourtOrder: Court-ordered amounts and frequencies for a case
IF OBJECT_ID(N'dbo.CourtOrder', N'U') IS NULL
BEGIN
CREATE TABLE dbo.CourtOrder (
 RowID INT IDENTITY(1,1) NOT NULL,
 CaseIdno INT NULL,
 FreqChildSupportCode NVARCHAR(10) NULL,
 FreqMedicalSupportCode NVARCHAR(10) NULL,
 FreqSpousalSupportCode NVARCHAR(10) NULL,
 FreqChildSupportPaybackCode NVARCHAR(10) NULL,
 FreqMedicalSupportPaybackCode NVARCHAR(10) NULL,
 FreqSpousalSupportPaybackCode NVARCHAR(10) NULL,
 OrderEffectiveDate DATETIME2(0) NULL,
 EndSchDttm DATETIME2(0) NULL,
 FreqPaybackCode NVARCHAR(10) NULL,
 FreqArrearsCode NVARCHAR(10) NULL,
 ChildSupportAmnt DECIMAL(18,2) NULL,
 MedicalSupportAmnt DECIMAL(18,2) NULL,
 SpousalSupportAmnt DECIMAL(18,2) NULL,
 ChildSupportPaybackAmnt DECIMAL(18,2) NULL,
 MedicalSupportPaybackAmnt DECIMAL(18,2) NULL,
 SpousalSupportPaybackAmnt DECIMAL(18,2) NULL,
 OrderIssuedDate DATETIME2(0) NULL,
 OrderEndDate DATETIME2(0) NULL,
 FileID NVARCHAR(50) NULL,
 OrderSeqNumb INT NULL,
 SupportAmnt DECIMAL(18,2) NULL,
 PaybackAmnt DECIMAL(18,2) NULL,
 FreqPeriodicCode NVARCHAR(10) NULL,
 ObligationExistsIndc NVARCHAR(1) NULL,
 SpousalObligationExistsIndc NVARCHAR(1) NULL,
 ChildObligationExistsIndc NVARCHAR(1) NULL,
 MedicalObligationExistsIndc NVARCHAR(1) NULL,
 FreqGeneticTestCode NVARCHAR(10) NULL,
 FreqGeneticTestPaybackCode NVARCHAR(10) NULL,
 GeneticTestAmnt DECIMAL(18,2) NULL,
 GeneticTestPaybackAmnt DECIMAL(18,2) NULL,
 GeneticTestExistsIndc NVARCHAR(1) NULL,
 CONSTRAINT PK_CourtOrder PRIMARY KEY (RowID),
 CONSTRAINT FK_CourtOrder_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_CourtOrder_CaseIdno')
 CREATE INDEX IX_CourtOrder_CaseIdno ON dbo.CourtOrder (CaseIdno);
GO
-- MemberObligation: What each person on a case owes
IF OBJECT_ID(N'dbo.MemberObligation', N'U') IS NULL
BEGIN
CREATE TABLE dbo.MemberObligation (
 RowID INT IDENTITY(1,1) NOT NULL,
 CaseIdno INT NULL,
 MemberMciIdno BIGINT NULL,
 PeriodicAmnt DECIMAL(18,2) NULL,
 FreqPeriodicCode NVARCHAR(10) NULL,
 CaseRelationshipCode NVARCHAR(10) NULL,
 TypeDebtCode NVARCHAR(10) NULL,
 BeginObligationDate DATETIME2(0) NULL,
 EndObligationDate DATETIME2(0) NULL,
 MemberNameText NVARCHAR(500) NULL,
 CONSTRAINT PK_MemberObligation PRIMARY KEY (RowID),
 CONSTRAINT FK_MemberObligation_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno),
 CONSTRAINT FK_MemberObligation_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_MemberObligation_CaseIdno')
 CREATE INDEX IX_MemberObligation_CaseIdno ON dbo.MemberObligation (CaseIdno);
GO
-- FinancialSummary: Month-by-month money summary for a case
IF OBJECT_ID(N'dbo.FinancialSummary', N'U') IS NULL
BEGIN
CREATE TABLE dbo.FinancialSummary (
 CaseIdno INT NOT NULL,
 SupportYearMonthNumb INT NOT NULL,
 TransactionAdjustmentsAmnt DECIMAL(18,2) NULL,
 AppTotCurSupAmnt DECIMAL(18,2) NULL,
 OweTotCurSupAmnt DECIMAL(18,2) NULL,
 TransactionArrearsPaidAmnt DECIMAL(18,2) NULL,
 TotalTransactionPaidAmnt DECIMAL(18,2) NULL,
 TotalTransactionAdjustmentsAmnt DECIMAL(18,2) NULL,
 TotalAppTotCurSupAmnt DECIMAL(18,2) NULL,
 TotalOweTotCurSupAmnt DECIMAL(18,2) NULL,
 TotalArrearsAmnt DECIMAL(18,2) NULL,
 TotalTransactionArrearsPaidAmnt DECIMAL(18,2) NULL,
 TransactionPaidAmnt DECIMAL(18,2) NULL,
 CONSTRAINT PK_FinancialSummary PRIMARY KEY (CaseIdno, SupportYearMonthNumb),
 CONSTRAINT FK_FinancialSummary_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno)
);
END
GO
-- EnforcementActivity: Enforcement actions taken on a case
IF OBJECT_ID(N'dbo.EnforcementActivity', N'U') IS NULL
BEGIN
CREATE TABLE dbo.EnforcementActivity (
 RowID INT IDENTITY(1,1) NOT NULL,
 CaseIdno INT NULL,
 DescriptionActivityText NVARCHAR(500) NULL,
 DescriptionActivityMinorText NVARCHAR(500) NULL,
 DueDate DATETIME2(0) NULL,
 CONSTRAINT PK_EnforcementActivity PRIMARY KEY (RowID),
 CONSTRAINT FK_EnforcementActivity_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_EnforcementActivity_CaseIdno')
 CREATE INDEX IX_EnforcementActivity_CaseIdno ON dbo.EnforcementActivity (CaseIdno);
GO
-- Appointment: Scheduled appointments
IF OBJECT_ID(N'dbo.Appointment', N'U') IS NULL
BEGIN
CREATE TABLE dbo.Appointment (
 RowID INT IDENTITY(1,1) NOT NULL,
 CaseIdno INT NULL,
 MemberMciIdno BIGINT NULL,
 FileID NVARCHAR(50) NULL,
 PetitionIdno INT NULL,
 ScheduleDate DATETIME2(0) NULL,
 BeginSchDttm DATETIME2(0) NULL,
 EndSchDttm DATETIME2(0) NULL,
 TypeActivityCode NVARCHAR(10) NULL,
 DescriptionActivityText NVARCHAR(500) NULL,
 LocationName NVARCHAR(60) NULL,
 LocationAddr NVARCHAR(100) NULL,
 CaseRelationshipCode NVARCHAR(10) NULL,
 NonIvdCaseIndc NVARCHAR(1) NULL,
 OtherPartyName NVARCHAR(60) NULL,
 Line1Addr NVARCHAR(50) NULL,
 Line2Addr NVARCHAR(50) NULL,
 CityAddr NVARCHAR(28) NULL,
 StateAddr NVARCHAR(2) NULL,
 CountryAddr NVARCHAR(2) NULL,
 ZipAddr NVARCHAR(15) NULL,
 CONSTRAINT PK_Appointment PRIMARY KEY (RowID),
 CONSTRAINT FK_Appointment_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno),
 CONSTRAINT FK_Appointment_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Appointment_CaseIdno_MemberMciIdno')
 CREATE INDEX IX_Appointment_CaseIdno_MemberMciIdno ON dbo.Appointment (CaseIdno, MemberMciIdno);
GO
-- PaymentTransaction: Payments received and payments sent out
IF OBJECT_ID(N'dbo.PaymentTransaction', N'U') IS NULL
BEGIN
CREATE TABLE dbo.PaymentTransaction (
 RowID INT IDENTITY(1,1) NOT NULL,
 DirectionCode NCHAR(1) NULL,
 DisburseDate DATETIME2(0) NULL,
 DisburseAmnt DECIMAL(18,2) NULL,
 CaseIdno INT NULL,
 BatchDate DATETIME2(0) NULL,
 ReceiptDate DATETIME2(0) NULL,
 MemberMciIdno BIGINT NULL,
 CONSTRAINT PK_PaymentTransaction PRIMARY KEY (RowID),
 CONSTRAINT FK_PaymentTransaction_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno),
 CONSTRAINT CK_PaymentTransaction_DirectionCode CHECK (DirectionCode IN ('R','S'))
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_PaymentTransaction_CaseIdno_DirectionCode')
 CREATE INDEX IX_PaymentTransaction_CaseIdno_DirectionCode ON dbo.PaymentTransaction (CaseIdno, DirectionCode);
GO
-- Notice: Notices generated for a person, one row per notice
IF OBJECT_ID(N'dbo.Notice', N'U') IS NULL
BEGIN
CREATE TABLE dbo.Notice (
 BarcodeNumb BIGINT NOT NULL CONSTRAINT DF_Notice_BarcodeNumb DEFAULT (NEXT VALUE FOR dbo.seq_BarcodeNumb),
 ReprintText NVARCHAR(MAX) NULL,
 PdfContent VARBINARY(MAX) NULL,
 CaseIdno INT NULL,
 MemberMciIdno BIGINT NULL,
 DescriptionNoticeText NVARCHAR(500) NULL,
 NoticeReadIndc NVARCHAR(1) NULL,
 NoticeID NVARCHAR(8) NULL,
 GenerateDate DATETIME2(0) NULL,
 StatusCode NVARCHAR(1) NULL,
 NoticeXml NVARCHAR(MAX) NULL,
 EventGlobalSeqNumb BIGINT NULL,
 GenerateDttm DATETIME2(0) NULL,
 CONSTRAINT PK_Notice PRIMARY KEY (BarcodeNumb),
 CONSTRAINT FK_Notice_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno),
 CONSTRAINT FK_Notice_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Notice_CaseIdno_MemberMciIdno')
 CREATE INDEX IX_Notice_CaseIdno_MemberMciIdno ON dbo.Notice (CaseIdno, MemberMciIdno);
GO
-- NoticeTemplate: Notice types and their templates
IF OBJECT_ID(N'dbo.NoticeTemplate', N'U') IS NULL
BEGIN
CREATE TABLE dbo.NoticeTemplate (
 NoticeID NVARCHAR(8) NOT NULL,
 NoticeVersionNumb INT NOT NULL,
 PrintOutText NVARCHAR(MAX) NULL,
 XslTemplateText NVARCHAR(MAX) NULL,
 NoticeXmlText NVARCHAR(MAX) NULL,
 CONSTRAINT PK_NoticeTemplate PRIMARY KEY (NoticeID, NoticeVersionNumb)
);
END
GO
-- ElectronicSignature: Signatures captured on notices
IF OBJECT_ID(N'dbo.ElectronicSignature', N'U') IS NULL
BEGIN
CREATE TABLE dbo.ElectronicSignature (
 ESignIdno BIGINT NOT NULL,
 SignatureText NVARCHAR(MAX) NULL,
 TransactionEventSeqNumb BIGINT NULL,
 CONSTRAINT PK_ElectronicSignature PRIMARY KEY (ESignIdno)
);
END
GO
-- InboxMessage: Secure messages in the inbox
IF OBJECT_ID(N'dbo.InboxMessage', N'U') IS NULL
BEGIN
CREATE TABLE dbo.InboxMessage (
 EventGlobalSeqNumb BIGINT NOT NULL CONSTRAINT DF_InboxMessage_EventGlobalSeqNumb DEFAULT (NEXT VALUE FOR dbo.seq_EventGlobalSeqNumb),
 MessageSendFromName NVARCHAR(40) NULL,
 CaseIdno INT NULL,
 TypeMessageCode NVARCHAR(1) NULL,
 DescriptionSubjectText NVARCHAR(50) NULL,
 DescriptionMessageText NVARCHAR(MAX) NULL,
 MessageStatusCode NVARCHAR(1) NULL,
 MessageReplySeqNumb BIGINT NULL,
 BeginValidityDttm DATETIME2(0) NULL,
 MemberMciIdno BIGINT NULL,
 WorkerUpdateID NVARCHAR(30) NULL,
 FeedbackName NVARCHAR(40) NULL,
 TransactionEventSeqNumb BIGINT NULL,
 CONSTRAINT PK_InboxMessage PRIMARY KEY (EventGlobalSeqNumb),
 CONSTRAINT FK_InboxMessage_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno),
 CONSTRAINT FK_InboxMessage_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_InboxMessage_MemberMciIdno_CaseIdno')
 CREATE INDEX IX_InboxMessage_MemberMciIdno_CaseIdno ON dbo.InboxMessage (MemberMciIdno, CaseIdno);
GO
-- MedicalExpense: Medical expense claims
IF OBJECT_ID(N'dbo.MedicalExpense', N'U') IS NULL
BEGIN
CREATE TABLE dbo.MedicalExpense (
 RowID INT IDENTITY(1,1) NOT NULL,
 RowNumber INT NULL,
 ExpenseDate NVARCHAR(100) NULL,
 ChildName NVARCHAR(60) NULL,
 HealthcareProvider NVARCHAR(100) NULL,
 ServiceType NVARCHAR(100) NULL,
 InsuranceAvaialble NVARCHAR(100) NULL,
 TotalBill DECIMAL(18,2) NULL,
 PaidByInsurance DECIMAL(18,2) NULL,
 TotalUncovered DECIMAL(18,2) NULL,
 MemberMciIdno BIGINT NULL,
 CaseIdno INT NULL,
 TransactionEventSeqNumb BIGINT NULL,
 NoticeId NVARCHAR(8) NULL,
 NoticeVersionNumb INT NULL,
 XmlText NVARCHAR(MAX) NULL,
 CONSTRAINT PK_MedicalExpense PRIMARY KEY (RowID),
 CONSTRAINT FK_MedicalExpense_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno),
 CONSTRAINT FK_MedicalExpense_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_MedicalExpense_CaseIdno_MemberMciIdno')
 CREATE INDEX IX_MedicalExpense_CaseIdno_MemberMciIdno ON dbo.MedicalExpense (CaseIdno, MemberMciIdno);
GO
-- Report: Generated account-summary PDFs
IF OBJECT_ID(N'dbo.Report', N'U') IS NULL
BEGIN
CREATE TABLE dbo.Report (
 CaseIdno INT NOT NULL,
 ReportFrom NVARCHAR(100) NOT NULL,
 ReportContent VARBINARY(MAX) NULL,
 ContentType NVARCHAR(100) NULL,
 FileNameExtension NVARCHAR(100) NULL,
 CONSTRAINT PK_Report PRIMARY KEY (CaseIdno, ReportFrom),
 CONSTRAINT FK_Report_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno)
);
END
GO
-- Application: An online application for services, linked to the case it becomes
IF OBJECT_ID(N'dbo.Application', N'U') IS NULL
BEGIN
CREATE TABLE dbo.Application (
 ApplicationIdno BIGINT NOT NULL,
 CaseIdno INT NULL,
 MemberMciIdno BIGINT NULL,
 ApplicationDate DATETIME2(0) NULL,
 Application2Idno BIGINT NULL,
 AddressPfaProtectionIndc NVARCHAR(1) NULL,
 InformationReleaseRiskIndc NVARCHAR(1) NULL,
 ChildSupportOrMedicalAssistanceIndc NVARCHAR(1) NULL,
 ChildBirthCertificateStatusCode NVARCHAR(10) NULL,
 ModifiedSupportOrderDecreeStatusCode NVARCHAR(10) NULL,
 PaymentArrearsStatementStatusCode NVARCHAR(10) NULL,
 MarriedDivorceDecreeStatusCode NVARCHAR(10) NULL,
 MemberSocialSecurityCardStatusCode NVARCHAR(10) NULL,
 PayStubW2FormStatusCode NVARCHAR(10) NULL,
 MedicalInsuranceCardStatusCode NVARCHAR(10) NULL,
 ServiceCode NVARCHAR(10) NULL,
 ServiceCountyName NVARCHAR(60) NULL,
 ServiceStateCode NVARCHAR(10) NULL,
 PreventAddressReleaseStatusCode NVARCHAR(10) NULL,
 AttorneyCourtText NVARCHAR(500) NULL,
 PaternityAcknowledgmentStatusCode NVARCHAR(10) NULL,
 AttorneyCountyName NVARCHAR(60) NULL,
 AttorneyStateCode NVARCHAR(2) NULL,
 TransactionEventSeqNumb BIGINT NULL,
 WorkerUpdateID NVARCHAR(30) NULL,
 TransactionEventSeqNumbApcs BIGINT NULL,
 CONSTRAINT PK_Application PRIMARY KEY (ApplicationIdno),
 CONSTRAINT FK_Application_Case FOREIGN KEY (CaseIdno) REFERENCES dbo.[Case] (CaseIdno),
 CONSTRAINT FK_Application_Member FOREIGN KEY (MemberMciIdno) REFERENCES dbo.Member (MemberMciIdno)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Application_CaseIdno')
 CREATE INDEX IX_Application_CaseIdno ON dbo.Application (CaseIdno);
GO
-- ApplicationMember: Each parent and child on an application, with their details
IF OBJECT_ID(N'dbo.ApplicationMember', N'U') IS NULL
BEGIN
CREATE TABLE dbo.ApplicationMember (
 ApplicationIdno BIGINT NOT NULL,
 MemberMciIdno BIGINT NOT NULL,
 OutMemberMciIdno BIGINT NULL,
 CreateMemberMciIndc NVARCHAR(1) NULL,
 CaseRelationshipCode NVARCHAR(10) NULL,
 NcpRelationshipToChildCode NVARCHAR(10) NULL,
 CpRelationshipToChildCode NVARCHAR(3) NULL,
 CpRelationshipToNcpCode NVARCHAR(10) NULL,
 DescriptionRelationshipText NVARCHAR(500) NULL,
 TransactionEventSeqNumbApcm BIGINT NULL,
 WorkerUpdateID NVARCHAR(30) NULL,
 FirstName NVARCHAR(16) NULL,
 LastName NVARCHAR(20) NULL,
 MiddleName NVARCHAR(20) NULL,
 LastAliasName NVARCHAR(20) NULL,
 FirstAliasName NVARCHAR(16) NULL,
 MiddleAliasName NVARCHAR(20) NULL,
 MotherMaidenName NVARCHAR(30) NULL,
 MemberSexCode NVARCHAR(1) NULL,
 MemberSsnNumb INT NULL,
 BirthCityName NVARCHAR(28) NULL,
 BirthCountryCode NVARCHAR(2) NULL,
 BirthStateCode NVARCHAR(2) NULL,
 ColorEyesCode NVARCHAR(3) NULL,
 ColorHairCode NVARCHAR(3) NULL,
 RaceCode NVARCHAR(1) NULL,
 DescriptionHeightText NVARCHAR(3) NULL,
 DescriptionHeightFtText NVARCHAR(2) NULL,
 DescriptionHeightInText NVARCHAR(2) NULL,
 DescriptionWeightLbsText NVARCHAR(3) NULL,
 CellPhoneNumb BIGINT NULL,
 HomePhoneNumb BIGINT NULL,
 ContactEml NVARCHAR(100) NULL,
 CurrentMilitaryIndc NVARCHAR(1) NULL,
 MilitaryBranchCode NVARCHAR(2) NULL,
 EverIncarceratedIndc NVARCHAR(1) NULL,
 TransactionEventSeqNumbApdm BIGINT NULL,
 StateMarriageCode NVARCHAR(2) NULL,
 StateDivorceCode NVARCHAR(2) NULL,
 CountyPaternityIdno INT NULL,
 GeneticTestingIndc NVARCHAR(1) NULL,
 ChildCoveredInsuranceIndc NVARCHAR(1) NULL,
 EverReceivedMedicaidIndc NVARCHAR(1) NULL,
 ChildParentDivorceStateCode NVARCHAR(2) NULL,
 ChildParentDivorceCountyName NVARCHAR(40) NULL,
 DirectSupportPayIndc NVARCHAR(1) NULL,
 AdditionalNotesText NVARCHAR(MAX) NULL,
 TypeOrderCode NVARCHAR(1) NULL,
 PaternityEstablishedByOrderIndc NVARCHAR(1) NULL,
 HusbandIsNotFatherIndc NVARCHAR(1) NULL,
 MarriageDuringChildBirthStateCode NVARCHAR(2) NULL,
 MarriageDuringChildBirthCountyName NVARCHAR(40) NULL,
 MarriedDuringChildBirthHusbandName NVARCHAR(60) NULL,
 MotherMarriedDuringChildBirthIndc NVARCHAR(1) NULL,
 AdoptionIndc NVARCHAR(1) NULL,
 FatherNameOnBirthCertificateIndc NVARCHAR(2) NULL,
 ConceptionStateCode NVARCHAR(2) NULL,
 ConceptionCityName NVARCHAR(30) NULL,
 IncomeFrequencyCode NVARCHAR(1) NULL,
 OtherIncomeAmnt DECIMAL(18,2) NULL,
 OtherIncomeTypeCode NVARCHAR(2) NULL,
 OtherIncomeIndc NVARCHAR(28) NULL,
 DivorceCountyName NVARCHAR(40) NULL,
 CountyMarriageName NVARCHAR(40) NULL,
 CourtDivorceText NVARCHAR(40) NULL,
 StateLastSharedCode NVARCHAR(2) NULL,
 DivorceProceedingIndc NVARCHAR(1) NULL,
 NcpProvideChildInsuranceIndc NVARCHAR(1) NULL,
 MarriageDuringChildBirthDate DATETIME2(0) NULL,
 BirthDate DATETIME2(0) NULL,
 DeceasedDate DATETIME2(0) NULL,
 DivorceDate DATETIME2(0) NULL,
 MarriageDate DATETIME2(0) NULL,
 MilitaryEndDate DATETIME2(0) NULL,
 ChildParentDivorceDate DATETIME2(0) NULL,
 EstablishedParentsMarriageDate DATETIME2(0) NULL,
 IncarceratedToDate DATETIME2(0) NULL,
 IncarceratedFromDate DATETIME2(0) NULL,
 MilitaryStartDate DATETIME2(0) NULL,
 DivorceIndc NVARCHAR(1) NULL,
 CreateMemberMciCode NVARCHAR(10) NULL,
 FullDisplayName NVARCHAR(60) NULL,
 SuffixName NVARCHAR(60) NULL,
 AgencyName NVARCHAR(60) NULL,
 AgencyLine1Addr NVARCHAR(50) NULL,
 AgencyLine2Addr NVARCHAR(50) NULL,
 AgencyCityAddr NVARCHAR(28) NULL,
 AgencyStateAddr NVARCHAR(2) NULL,
 AgencyZipAddr NVARCHAR(15) NULL,
 AgencyCountryAddr NVARCHAR(2) NULL,
 AgencyPhoneNumb BIGINT NULL,
 YearMonthNumb INT NULL,
 TransactionEventSeqNumbApeh BIGINT NULL,
 CONSTRAINT PK_ApplicationMember PRIMARY KEY (ApplicationIdno, MemberMciIdno),
 CONSTRAINT FK_ApplicationMember_Application FOREIGN KEY (ApplicationIdno) REFERENCES dbo.Application (ApplicationIdno)
);
END
GO
-- ApplicationAddress: Addresses given on an application
IF OBJECT_ID(N'dbo.ApplicationAddress', N'U') IS NULL
BEGIN
CREATE TABLE dbo.ApplicationAddress (
 ApplicationIdno BIGINT NOT NULL,
 MemberMciIdno BIGINT NOT NULL,
 TypeAddressCode NVARCHAR(10) NOT NULL,
 StatusCode NVARCHAR(1) NULL,
 Line1Addr NVARCHAR(50) NULL,
 Line2Addr NVARCHAR(50) NULL,
 CityAddr NVARCHAR(28) NULL,
 StateAddr NVARCHAR(2) NULL,
 CountyAddr NVARCHAR(100) NULL,
 ZipAddr NVARCHAR(15) NULL,
 BeginValidityDate DATETIME2(0) NULL,
 WorkerUpdateID NVARCHAR(30) NULL,
 AttnAddr NVARCHAR(40) NULL,
 CountryAddr NVARCHAR(2) NULL,
 NormalizationCode NVARCHAR(10) NULL,
 AddressAsOfDate DATETIME2(0) NULL,
 MemberAddressCode NVARCHAR(10) NULL,
 NewTransactionEventSeqNumbAhis BIGINT NULL,
 TransactionEventSeqNumbAhis BIGINT NULL,
 TransactionEventSeqNumbApah BIGINT NULL,
 CONSTRAINT PK_ApplicationAddress PRIMARY KEY (ApplicationIdno, MemberMciIdno, TypeAddressCode),
 CONSTRAINT FK_ApplicationAddress_ApplicationMember FOREIGN KEY (ApplicationIdno, MemberMciIdno) REFERENCES dbo.ApplicationMember (ApplicationIdno, MemberMciIdno)
);
END
GO
-- ApplicationSupportOrder: Existing support orders reported on an application
IF OBJECT_ID(N'dbo.ApplicationSupportOrder', N'U') IS NULL
BEGIN
CREATE TABLE dbo.ApplicationSupportOrder (
 ApplicationIdno BIGINT NOT NULL,
 MemberMciIdno BIGINT NOT NULL,
 PaternityAcknowledgmentIndc NVARCHAR(1) NULL,
 PersonRepresentChildAsOwnIndc NVARCHAR(1) NULL,
 ChildSupportPayingFrequencyCode NVARCHAR(10) NULL,
 SupportOrderedCourtText NVARCHAR(500) NULL,
 ChildSupportEffectiveDate DATETIME2(0) NULL,
 ChildSupportOrderExistsIndc NVARCHAR(1) NULL,
 ChildSupportAmnt DECIMAL(18,2) NULL,
 ChildSupportCountyName NVARCHAR(60) NULL,
 ChildSupportStateCode NVARCHAR(2) NULL,
 TransactionEventSeqNumbApsr BIGINT NULL,
 CONSTRAINT PK_ApplicationSupportOrder PRIMARY KEY (ApplicationIdno, MemberMciIdno),
 CONSTRAINT FK_ApplicationSupportOrder_ApplicationMember FOREIGN KEY (ApplicationIdno, MemberMciIdno) REFERENCES dbo.ApplicationMember (ApplicationIdno, MemberMciIdno)
);
END
GO
-- ApplicationMedicalInsurance: Health and dental insurance reported on an application
IF OBJECT_ID(N'dbo.ApplicationMedicalInsurance', N'U') IS NULL
BEGIN
CREATE TABLE dbo.ApplicationMedicalInsurance (
 ApplicationIdno BIGINT NOT NULL,
 MemberMciIdno BIGINT NOT NULL,
 ChildCoveredInsuranceIndc NVARCHAR(1) NULL,
 EverReceivedMedicaidIndc NVARCHAR(1) NULL,
 TransactionEventSeqNumb BIGINT NULL,
 MedicalPolicyInsNoText NVARCHAR(20) NULL,
 HealthMonthlyPremiumAmnt DECIMAL(18,2) NULL,
 MedicalInsIndc NVARCHAR(1) NULL,
 DentalInsIndc NVARCHAR(1) NULL,
 DentalPolicyInsNoText NVARCHAR(20) NULL,
 DentalMonthlyPremiumAmnt DECIMAL(18,2) NULL,
 MedicalOthpInsIdno INT NULL,
 MedicalMonthlyPremiumAmnt DECIMAL(18,2) NULL,
 DentalOthpInsIdno INT NULL,
 OldChildCoveredInsuranceIndc NVARCHAR(1) NULL,
 HealthOtherPartyIdno INT NULL,
 DentalOtherPartyIdno INT NULL,
 TransactionEventSeqNumbHealth BIGINT NULL,
 TransactionEventSeqNumbDental BIGINT NULL,
 TransactionEventSeqNumbApmi BIGINT NULL,
 CONSTRAINT PK_ApplicationMedicalInsurance PRIMARY KEY (ApplicationIdno, MemberMciIdno),
 CONSTRAINT FK_ApplicationMedicalInsurance_ApplicationMember FOREIGN KEY (ApplicationIdno, MemberMciIdno) REFERENCES dbo.ApplicationMember (ApplicationIdno, MemberMciIdno)
);
END
GO
-- ApplicationMedicalCovered: Which children are covered by which policy
IF OBJECT_ID(N'dbo.ApplicationMedicalCovered', N'U') IS NULL
BEGIN
CREATE TABLE dbo.ApplicationMedicalCovered (
 ApplicationIdno BIGINT NOT NULL,
 MemberMciIdno BIGINT NOT NULL,
 DependantMciIdno BIGINT NOT NULL,
 MedicalInsIndc NVARCHAR(1) NULL,
 DentalInsIndc NVARCHAR(1) NULL,
 OldMedicalInsIndc NVARCHAR(1) NULL,
 OldDentalInsIndc NVARCHAR(1) NULL,
 TransactionEventSeqNumb BIGINT NULL,
 CONSTRAINT PK_ApplicationMedicalCovered PRIMARY KEY (ApplicationIdno, MemberMciIdno, DependantMciIdno),
 CONSTRAINT FK_ApplicationMedicalCovered_ApplicationMember FOREIGN KEY (ApplicationIdno, MemberMciIdno) REFERENCES dbo.ApplicationMember (ApplicationIdno, MemberMciIdno)
);
END
GO
-- AffidavitPayment: Month-by-month payment history sworn on an application
IF OBJECT_ID(N'dbo.AffidavitPayment', N'U') IS NULL
BEGIN
CREATE TABLE dbo.AffidavitPayment (
 ApplicationIdno BIGINT NOT NULL,
 MemberMciIdno BIGINT NOT NULL,
 MonthYearNumb INT NOT NULL,
 AmountOwedAmnt DECIMAL(18,2) NULL,
 AmountPaidAmnt DECIMAL(18,2) NULL,
 BalanceAmt DECIMAL(18,2) NULL,
 YearNumb INT NULL,
 SupportPaymentIndc NVARCHAR(1) NULL,
 TransactionEventSeqNumb BIGINT NULL,
 CONSTRAINT PK_AffidavitPayment PRIMARY KEY (ApplicationIdno, MemberMciIdno, MonthYearNumb),
 CONSTRAINT FK_AffidavitPayment_ApplicationMember FOREIGN KEY (ApplicationIdno, MemberMciIdno) REFERENCES dbo.ApplicationMember (ApplicationIdno, MemberMciIdno)
);
END
GO
-- RefmCode: Code lists: case types, statuses, relationships and so on
IF OBJECT_ID(N'dbo.RefmCode', N'U') IS NULL
BEGIN
CREATE TABLE dbo.RefmCode (
 TableID NVARCHAR(4) NOT NULL,
 TableSubID NVARCHAR(4) NOT NULL,
 ValueCode NVARCHAR(10) NOT NULL,
 DescriptionValueText NVARCHAR(500) NULL,
 NoticeText NVARCHAR(500) NULL,
 TransactionEventSeqNumb BIGINT NULL,
 DescriptionText NVARCHAR(500) NULL,
 DispOrderNumb INT NULL,
 CONSTRAINT PK_RefmCode PRIMARY KEY (TableID, TableSubID, ValueCode)
);
END
GO
-- RefmScreenLookup: Which code list feeds which screen field
IF OBJECT_ID(N'dbo.RefmScreenLookup', N'U') IS NULL
BEGIN
CREATE TABLE dbo.RefmScreenLookup (
 RowID INT IDENTITY(1,1) NOT NULL,
 ScreenID NVARCHAR(50) NULL,
 FieldName NVARCHAR(60) NULL,
 DependentValueText NVARCHAR(500) NULL,
 ColumnName NVARCHAR(60) NULL,
 RefTypeID NVARCHAR(50) NULL,
 TableID NVARCHAR(4) NULL,
 TableSubID NVARCHAR(4) NULL,
 CONSTRAINT PK_RefmScreenLookup PRIMARY KEY (RowID)
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_RefmScreenLookup_ScreenID')
 CREATE INDEX IX_RefmScreenLookup_ScreenID ON dbo.RefmScreenLookup (ScreenID);
GO
-- StateCode: US states
IF OBJECT_ID(N'dbo.StateCode', N'U') IS NULL
BEGIN
CREATE TABLE dbo.StateCode (
 StateCodeAddr NVARCHAR(2) NOT NULL,
 DescriptionValueText NVARCHAR(500) NULL,
 StateName NVARCHAR(60) NULL,
 CONSTRAINT PK_StateCode PRIMARY KEY (StateCodeAddr)
);
END
GO
-- County: Delaware counties
IF OBJECT_ID(N'dbo.County', N'U') IS NULL
BEGIN
CREATE TABLE dbo.County (
 CountyIdno INT NOT NULL,
 CountyDescriptionName NVARCHAR(60) NULL,
 CountyName NVARCHAR(60) NULL,
 CONSTRAINT PK_County PRIMARY KEY (CountyIdno)
);
END
GO
-- SystemMessage: Status codes and their text (S, E0012 and so on)
IF OBJECT_ID(N'dbo.SystemMessage', N'U') IS NULL
BEGIN
CREATE TABLE dbo.SystemMessage (
 ErrorCode NVARCHAR(10) NOT NULL,
 DescriptionErrorText NVARCHAR(500) NULL,
 CONSTRAINT PK_SystemMessage PRIMARY KEY (ErrorCode)
);
END
GO
-- DefaultDateRange: Default from/to dates for date pickers
IF OBJECT_ID(N'dbo.DefaultDateRange', N'U') IS NULL
BEGIN
CREATE TABLE dbo.DefaultDateRange (
 DateRange INT NOT NULL,
 FromDate DATETIME2(0) NULL,
 ToDate DATETIME2(0) NULL,
 BeginObligationDate DATETIME2(0) NULL,
 EndObligationDate DATETIME2(0) NULL,
 CONSTRAINT PK_DefaultDateRange PRIMARY KEY (DateRange)
);
END
GO
