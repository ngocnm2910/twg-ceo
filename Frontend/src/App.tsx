import { useEffect, useMemo, useState } from "react";
import Sidebar from "./components/Sidebar";
import Header from "./components/Header";
import KpiGrid from "./components/KpiGrid";
import { BarChartCard, LineChartCard } from "./components/Charts";
import DataTable from "./components/DataTable";
import { dashboardApi, currentMonthFilter, DashboardSection, ExecutiveResponse, Filter, ReferenceOption, displayTitle } from "./api/dashboardApi";
import { downloadExcel } from "./api/excelExport";
import "./styles/main.css";

const titles: Record<string, { title: string; subtitle: string }> = {
  executive: { title: "Tổng quan điều hành", subtitle: "Các chỉ số chính theo kỳ báo cáo" },
  patient: { title: "Bệnh nhân & Lượt khám", subtitle: "Phân tích bệnh nhân, lượt khám và hồ sơ điều trị" },
  "patient-analytics": { title: "Phân tích bệnh nhân", subtitle: "Độ tuổi, giới tính, sinh nhật tháng tới và chất lượng thông tin liên hệ" },
  revenue: { title: "Doanh thu & Viện phí", subtitle: "Theo dõi doanh thu, viện phí và trạng thái xác thực dữ liệu" },
  service: { title: "Dịch vụ", subtitle: "Dịch vụ chỉ định, cận lâm sàng, thủ thuật" },
  lab: { title: "Xét nghiệm", subtitle: "Yêu cầu xét nghiệm và kết quả LIS" },
  pharmacy: { title: "Nhà thuốc & Kho", subtitle: "Thuốc, vật tư, kho và tồn kho" },
  department: { title: "Khoa phòng", subtitle: "Hiệu quả hoạt động theo khoa phòng" },
  doctor: { title: "Hiệu quả bác sĩ", subtitle: "Sẽ làm sau" },
  bed: { title: "Công suất giường", subtitle: "Sẽ làm sau" },
  cashflow: { title: "Dòng tiền", subtitle: "Sẽ làm sau" },
  debt: { title: "Công nợ", subtitle: "Sẽ làm sau" },
  "data-audit": { title: "Kiểm tra dữ liệu", subtitle: "Sẽ làm sau" },
  settings: { title: "Cấu hình", subtitle: "Sẽ làm sau" },
};

const comingSoonReason: Record<string, string> = {
  doctor: "Chưa có bảng nhân sự/bác sĩ chuẩn. Provider hiện được dựng tạm từ text trong các bảng nghiệp vụ.",
  bed: "Database migration hiện tại chưa có bảng chuẩn cho số giường, loại giường và occupancy theo ngày.",
  cashflow: "Chưa xác minh đủ bảng phiếu thu/chi, phương thức thanh toán và cash movement để tính cashflow chuẩn.",
  debt: "Chưa có bảng công nợ aging, hạn thanh toán và đối tượng phải thu được xác minh đầy đủ.",
  "data-audit": "Trang audit dữ liệu sẽ làm sau khi chốt rule kiểm tra chất lượng migration.",
  settings: "Trang cấu hình hệ thống chưa cần cho bản CEO research demo.",
};

function findSection(response: ExecutiveResponse | null, title: string): DashboardSection | null {
  return response?.sections.find(x => x.title === title) ?? null;
}

function extractExecutiveKpis(response: ExecutiveResponse | null) {
  if (!response) return [];
  const summary = findSection(response, "Executive Summary");
  if (summary) return summary.kpis;
  return [];
}

function ComingSoon({ reason }: { reason: string }) {
  return (
    <div className="coming-soon-card">
      <div className="coming-soon-badge">SẼ LÀM SAU</div>
      <h2>Trang này chưa có dữ liệu chuẩn</h2>
      <p>{reason}</p>
      <p>Để tránh hiển thị số giả, trang này không dùng mock data. Khi xác định được bảng nguồn và rule tính toán, API sẽ được bổ sung sau.</p>
    </div>
  );
}

function SectionDashboard({ section }: { section: DashboardSection }) {
  const data = section.data || {};
  const keys = Object.keys(data);
  const trendKey = keys.find(k => k.toLowerCase().includes("trend"));
  const chartKeys = keys.filter(k => Array.isArray(data[k]) && data[k].length && k !== trendKey);

  return (
    <>
      <KpiGrid kpis={section.kpis} />
      <div className="dashboard-grid cols-3">
        {trendKey && <LineChartCard title={displayTitle(trendKey)} data={data[trendKey]} />}
        {chartKeys.slice(0, 2).map(k => <BarChartCard key={k} title={displayTitle(k)} data={data[k]} />)}
      </div>
      {chartKeys.slice(2, 5).map(k => <DataTable key={k} title={displayTitle(k)} rows={data[k]} />)}
    </>
  );
}


function PatientAnalyticsDashboard({ section }: { section: DashboardSection }) {
  const data = section.data || {};
  return (
    <>
      <KpiGrid kpis={section.kpis} />
      <div className="dashboard-grid cols-3">
        <BarChartCard title="Nhóm tuổi bệnh nhân" data={data.ageGroups || []} />
        <BarChartCard title="Giới tính" data={data.genderDistribution || []} />
        <BarChartCard title="Tỉnh/Thành phố" data={data.cityDistribution || []} />
      </div>
      <div className="dashboard-grid cols-2">
        <BarChartCard title="Chất lượng thông tin bệnh nhân" data={data.dataQuality || []} />
        <DataTable title="Bệnh nhân sinh nhật tháng tới" rows={data.birthdaysNextMonth || []} />
      </div>
      <DataTable title="Bệnh nhân thiếu thông tin liên hệ" rows={data.missingContactList || []} />
    </>
  );
}

export default function App() {
  const [active, setActive] = useState("executive");
  const [filter, setFilter] = useState<Filter>(currentMonthFilter());
  const [departments, setDepartments] = useState<ReferenceOption[]>([]);
  const [executive, setExecutive] = useState<ExecutiveResponse | null>(null);
  const [section, setSection] = useState<DashboardSection | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  const page = titles[active] ?? titles.executive;

  async function load() {
    setLoading(true);
    setError("");
    try {
      if (active === "executive") {
        const data = await dashboardApi.executive(filter);
        setExecutive(data);
        setSection(null);
      } else if (active === "patient") {
        setSection(await dashboardApi.patientEncounter(filter));
      } else if (active === "patient-analytics") {
        setSection(await dashboardApi.patientAnalytics(filter));
      } else if (active === "revenue") {
        setSection(await dashboardApi.revenueBilling(filter));
      } else if (active === "service") {
        setSection(await dashboardApi.service(filter));
      } else if (active === "lab") {
        setSection(await dashboardApi.lab(filter));
      } else if (active === "pharmacy") {
        setSection(await dashboardApi.pharmacyInventory(filter));
      } else if (active === "department") {
        setSection(await dashboardApi.department(filter));
      } else {
        setSection(null);
      }
    } catch (e: any) {
      setError(e.message || "Cannot load dashboard data");
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    dashboardApi.departments().then(setDepartments).catch(() => setDepartments([]));
  }, []);

  useEffect(() => {
    load();
  }, [active, filter]);

  function handleDownload() {
    if (active === "executive" && executive) {
      downloadExcel("ExecutiveOverview.xlsx", {
        Filter: filter,
        KPIs: extractExecutiveKpis(executive),
        Sections: executive.sections.map(s => ({ Title: s.title, KpiCount: s.kpis.length })),
      });
      return;
    }

    if (section) {
      downloadExcel(`${section.title}.xlsx`, {
        KPIs: section.kpis,
        ...section.data,
      });
    }
  }

  const executiveKpis = useMemo(() => extractExecutiveKpis(executive), [executive]);
  const executiveSummary = findSection(executive, "Executive Summary");
  const patient = findSection(executive, "Patient & Encounter");
  const revenue = findSection(executive, "Revenue & Billing");
  const service = findSection(executive, "Service Orders");
  const lab = findSection(executive, "Laboratory");
  const pharmacy = findSection(executive, "Pharmacy & Inventory");
  const department = findSection(executive, "Department Performance");

  return (
    <div className="dashboard-shell">
      <Sidebar active={active} onChange={setActive} />
      <main className="dashboard-main">
        <Header
          title={page.title}
          subtitle={page.subtitle}
          filter={filter}
          departments={departments}
          hideDepartment={active === "executive"}
          onFilterChange={setFilter}
          onRefresh={load}
          onDownload={handleDownload}
        />

        {loading && <div className="state-card">Loading data from API...</div>}
        {error && (
          <div className="error-card">
            <b>Không tải được dữ liệu dashboard.</b>
            <div>{error}</div>
            <div className="error-help">
              Kiểm tra: backend đã chạy chưa, Swagger có mở được không, và file <code>.env</code> của frontend có đúng API URL không.
            </div>
          </div>
        )}

        {!loading && !error && comingSoonReason[active] && <ComingSoon reason={comingSoonReason[active]} />}

        {!loading && !error && active === "executive" && executive && (
          <>
            <KpiGrid kpis={executiveKpis} />
            <div className="dashboard-grid cols-3">
              <LineChartCard title="Xu hướng lượt khám trong kỳ" data={executiveSummary?.data.encounterTrend || []} />
              <BarChartCard title="Doanh thu theo khoa phòng (VND)" data={executiveSummary?.data.revenueByDepartment || []} />
              <BarChartCard title="Top dịch vụ trong kỳ" data={executiveSummary?.data.topServices || []} />
            </div>
            <div className="dashboard-grid cols-3">
              <BarChartCard title="Lượt khám theo khoa phòng" data={patient?.data.encountersByDepartment || []} />
              <BarChartCard title="Top xét nghiệm" data={lab?.data.topTests || []} />
              <BarChartCard title="Top tồn kho" data={pharmacy?.data.topInventory || []} />
            </div>
          </>
        )}

        {!loading && !error && section && active === "patient-analytics" && <PatientAnalyticsDashboard section={section} />}
        {!loading && !error && section && active !== "patient-analytics" && !comingSoonReason[active] && <SectionDashboard section={section} />}
      </main>
    </div>
  );
}
