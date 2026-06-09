USE TWG_Warehouses;
GO

DECLARE @FromDate date = '2026-03-01';
DECLARE @ToDate   date = '2026-03-31';

/* Patients in Period */
SELECT COUNT(DISTINCT PatientCode) AS PatientsInPeriod
FROM Dashboard.vw_Encounter
WHERE ReportDate BETWEEN @FromDate AND @ToDate
  AND PatientCode IS NOT NULL;

/* Encounters in Period */
SELECT COUNT(1) AS EncountersInPeriod
FROM Dashboard.vw_Encounter
WHERE ReportDate BETWEEN @FromDate AND @ToDate;

/* Gross Revenue */
SELECT COALESCE(SUM(TotalCost), 0) AS GrossRevenueVND
FROM Dashboard.vw_Billing
WHERE ReportDate IS NULL OR ReportDate BETWEEN @FromDate AND @ToDate;

/* Paid Amount */
SELECT COALESCE(SUM(TotalPaid), 0) AS PaidAmountVND
FROM Dashboard.vw_Billing
WHERE ReportDate IS NULL OR ReportDate BETWEEN @FromDate AND @ToDate;

/* Service Items */
SELECT COUNT(1) AS ServiceItems
FROM Dashboard.vw_ServiceOrderItem
WHERE ReportDate IS NULL OR ReportDate BETWEEN @FromDate AND @ToDate;

/* Lab Results */
SELECT COUNT(1) AS LabResults
FROM Dashboard.vw_LabResult
WHERE ReportDate IS NULL OR ReportDate BETWEEN @FromDate AND @ToDate;

/* Prescriptions */
SELECT COUNT(1) AS Prescriptions
FROM Pharmacy.Prescription
WHERE PrescriptionDate IS NULL OR TRY_CONVERT(date, PrescriptionDate) BETWEEN @FromDate AND @ToDate;
GO
