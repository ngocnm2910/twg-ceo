import {
  Activity,
  Bed,
  Building2,
  CircleDollarSign,
  ClipboardPlus,
  Database,
  FileText,
  FlaskConical,
  Home,
  Pill,
  Settings,
  Stethoscope,
  Users,
  Wallet,
} from "lucide-react";

const menu = [
  { group: "TỔNG QUAN", items: [
    { key: "executive", label: "Tổng quan điều hành", icon: Home },
    { key: "patient", label: "Bệnh nhân & Lượt khám", icon: Activity },
    { key: "patient-analytics", label: "Phân tích bệnh nhân", icon: Users },
    { key: "department", label: "Khoa phòng", icon: Building2 },
    { key: "doctor", label: "Hiệu quả bác sĩ", icon: Stethoscope, comingSoon: true },
  ]},
  { group: "NGHIỆP VỤ", items: [
    { key: "service", label: "Dịch vụ", icon: ClipboardPlus },
    { key: "lab", label: "Xét nghiệm", icon: FlaskConical },
    { key: "pharmacy", label: "Nhà thuốc & Kho", icon: Pill },
    { key: "bed", label: "Công suất giường", icon: Bed, comingSoon: true },
  ]},
  { group: "TÀI CHÍNH", items: [
    { key: "revenue", label: "Doanh thu & Viện phí", icon: CircleDollarSign },
    { key: "cashflow", label: "Dòng tiền", icon: Wallet, comingSoon: true },
    { key: "debt", label: "Công nợ", icon: FileText, comingSoon: true },
  ]},
  { group: "HỆ THỐNG", items: [
    { key: "data-audit", label: "Kiểm tra dữ liệu", icon: Database, comingSoon: true },
    { key: "settings", label: "Cấu hình", icon: Settings, comingSoon: true },
  ]}
];

type Props = {
  active: string;
  onChange: (key: string) => void;
};

export default function Sidebar({ active, onChange }: Props) {
  return (
    <aside className="sidebar">
      <div className="brand">
        <div className="brand-logo">+</div>
        <div>
          <div className="brand-title">TWG DASHBOARD</div>
          <div className="brand-subtitle">Phân tích bệnh viện</div>
        </div>
      </div>

      <div className="user-box">
        <div className="avatar">CEO</div>
        <div>
          <div className="user-name">Nguyễn Văn An</div>
          <div className="user-role">CEO</div>
          <div className="online">● Online</div>
        </div>
      </div>

      <nav>
        {menu.map((group) => (
          <div className="menu-section" key={group.group}>
            <div className="menu-title">{group.group}</div>
            {group.items.map((item) => {
              const Icon = item.icon;
              return (
                <button
                  key={item.key}
                  className={`menu-link ${active === item.key ? "active" : ""}`}
                  onClick={() => onChange(item.key)}
                >
                  <Icon size={18} />
                  <span>{item.label}</span>
                  {item.comingSoon && <small>Sau</small>}
                </button>
              );
            })}
          </div>
        ))}
      </nav>
    </aside>
  );
}
