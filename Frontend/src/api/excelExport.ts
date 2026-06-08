import * as XLSX from "xlsx";

function safeSheetName(name: string) {
  return name.replace(/[\\/?*\[\]:]/g, " ").slice(0, 31) || "Sheet";
}

export function downloadExcel(filename: string, payload: Record<string, any>) {
  const wb = XLSX.utils.book_new();

  Object.entries(payload).forEach(([sheetName, value]) => {
    let rows: any[] = [];

    if (Array.isArray(value)) {
      rows = value;
    } else if (value && typeof value === "object") {
      rows = Object.entries(value).map(([key, val]) => ({
        Metric: key,
        Value: typeof val === "object" ? JSON.stringify(val) : val,
      }));
    } else {
      rows = [{ Value: value }];
    }

    const ws = XLSX.utils.json_to_sheet(rows.length ? rows : [{ Message: "No data" }]);
    XLSX.utils.book_append_sheet(wb, ws, safeSheetName(sheetName));
  });

  XLSX.writeFile(wb, filename);
}
