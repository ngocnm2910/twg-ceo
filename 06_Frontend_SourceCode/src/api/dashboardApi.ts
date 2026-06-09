import { getApi } from "./client";

export type Filter = {
  fromDate: string;
  toDate: string;
  department: string;
};

export type KpiCard = {
  title: string;
  value: string;
  subtitle?: string;
  tone: string;
  icon: string;
  evidence?: string;
};

export type DashboardSection = {
  title: string;
  kpis: KpiCard[];
  data: Record<string, any>;
};

export type ExecutiveResponse = {
  updatedAt: string;
  fromDate: string;
  toDate: string;
  department: string;
  sections: DashboardSection[];
};

export type ReferenceOption = {
  value: string;
  label: string;
};

export function currentMonthFilter(): Filter {
  const now = new Date();
  const first = new Date(now.getFullYear(), now.getMonth(), 1);
  const last = new Date(now.getFullYear(), now.getMonth() + 1, 0);
  return {
    fromDate: first.toISOString().slice(0, 10),
    toDate: last.toISOString().slice(0, 10),
    department: "ALL",
  };
}

export function formatRange(filter: Filter) {
  const f = filter.fromDate.split("-").reverse().join("/");
  const t = filter.toDate.split("-").reverse().join("/");
  return `${f} - ${t}`;
}

function query(filter: Filter) {
  const q = new URLSearchParams();
  q.set("fromDate", filter.fromDate);
  q.set("toDate", filter.toDate);
  q.set("department", filter.department || "ALL");
  return `?${q.toString()}`;
}

export function formatInteger(value: unknown) {
  const n = typeof value === "number" ? value : Number(String(value ?? "").replace(/,/g, ""));
  if (Number.isNaN(n)) return String(value ?? "0");
  return new Intl.NumberFormat("en-US", { maximumFractionDigits: 0 }).format(n);
}

export function formatVnd(value: unknown) {
  if (typeof value === "string" && /VND/i.test(value)) return value;
  const n = typeof value === "number" ? value : Number(String(value ?? "").replace(/,/g, ""));
  if (Number.isNaN(n)) return `${value ?? 0} VND`;
  if (Math.abs(n) >= 1_000_000_000) return `${(n / 1_000_000_000).toFixed(2)}B VND`;
  if (Math.abs(n) >= 1_000_000) return `${(n / 1_000_000).toFixed(2)}M VND`;
  return `${formatInteger(n)} VND`;
}

function improveDepartmentLabel(label: unknown) {
  const raw = String(label ?? "").trim();
  if (!raw) return "Không xác định";
  if (/^Mã khoa:/i.test(raw) || raw.includes(" - ")) return raw;
  return `Mã khoa: ${raw}`;
}

function improveServiceLabel(label: unknown) {
  const raw = String(label ?? "").trim();
  if (!raw) return "Không xác định";
  return raw;
}

function normalizePointLabels(rows: any[] = [], kind: "department" | "service" | "normal" = "normal") {
  return rows.map((x) => ({
    ...x,
    label:
      kind === "department"
        ? improveDepartmentLabel(x.label ?? x.name ?? x.department)
        : kind === "service"
          ? improveServiceLabel(x.label ?? x.name ?? x.service)
          : x.label ?? x.name ?? "Không xác định",
    value: typeof x.value === "number" ? x.value : Number(x.value ?? 0),
  }));
}

function normalizeKpiValues(section: DashboardSection): DashboardSection {
  return {
    ...section,
    kpis: section.kpis.map((k) => {
      const isMoney =
        /revenue|paid|amount|gross|cash|bill|cost|vnd/i.test(k.title);

      return {
        ...k,
        value: isMoney ? formatVnd(k.value) : formatInteger(k.value),
        subtitle: k.subtitle || "Dữ liệu trong kỳ lọc",
      };
    }),
  };
}

function normalizeSection(section: DashboardSection): DashboardSection {
  const data = { ...(section.data ?? {}) };

  for (const key of Object.keys(data)) {
    if (!Array.isArray(data[key])) continue;

    const lower = key.toLowerCase();
    if (lower.includes("department") || lower.includes("ward")) {
      data[key] = normalizePointLabels(data[key], "department");
    } else if (lower.includes("service")) {
      data[key] = normalizePointLabels(data[key], "service");
    } else {
      data[key] = normalizePointLabels(data[key], "normal");
    }
  }

  return normalizeKpiValues({ ...section, data });
}

function normalizeExecutive(response: ExecutiveResponse): ExecutiveResponse {
  return {
    ...response,
    sections: response.sections.map(normalizeSection),
  };
}


export function displayTitle(key: string) {
  const map: Record<string, string> = {
    encounterTrend: "Xu hướng lượt khám",
    encountersByDepartment: "Lượt khám theo khoa phòng",
    revenueByDepartment: "Doanh thu theo khoa phòng",
    topServices: "Top dịch vụ",
    topTests: "Top xét nghiệm",
    topInventory: "Top thuốc/vật tư tồn kho",
    patientByDepartment: "Bệnh nhân theo khoa phòng",
    serviceByDepartment: "Dịch vụ theo khoa phòng",
    ageGroups: "Nhóm tuổi bệnh nhân",
    genderDistribution: "Giới tính",
    cityDistribution: "Tỉnh/Thành phố",
    dataQuality: "Chất lượng thông tin bệnh nhân",
    birthdaysNextMonth: "Bệnh nhân sinh nhật tháng tới",
    missingContactList: "Bệnh nhân thiếu thông tin liên hệ",
    billingSummary: "Chi tiết viện phí",
    recentResults: "Kết quả xét nghiệm gần nhất",
    stockByWarehouse: "Tồn kho theo kho",
    departmentTable: "Bảng hiệu quả khoa phòng"
  };

  return map[key] ?? key;
}

export const dashboardApi = {
  executive: async (filter: Filter) => normalizeExecutive(await getApi<ExecutiveResponse>(`/hospital-dashboard/executive${query(filter)}`)),
  patientEncounter: async (filter: Filter) => normalizeSection(await getApi<DashboardSection>(`/hospital-dashboard/patient-encounter${query(filter)}`)),
  patientAnalytics: async (filter: Filter) => normalizeSection(await getApi<DashboardSection>(`/hospital-dashboard/patient-analytics${query(filter)}`)),
  revenueBilling: async (filter: Filter) => normalizeSection(await getApi<DashboardSection>(`/hospital-dashboard/revenue-billing${query(filter)}`)),
  service: async (filter: Filter) => normalizeSection(await getApi<DashboardSection>(`/hospital-dashboard/service${query(filter)}`)),
  lab: async (filter: Filter) => normalizeSection(await getApi<DashboardSection>(`/hospital-dashboard/lab${query(filter)}`)),
  pharmacyInventory: async (filter: Filter) => normalizeSection(await getApi<DashboardSection>(`/hospital-dashboard/pharmacy-inventory${query(filter)}`)),
  department: async (filter: Filter) => normalizeSection(await getApi<DashboardSection>(`/hospital-dashboard/department${query(filter)}`)),
  departments: () => getApi<ReferenceOption[]>("/reference/departments"),
};
