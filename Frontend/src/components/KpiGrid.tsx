import {
  Activity,
  AlertTriangle,
  Boxes,
  Building2,
  CircleDollarSign,
  ClipboardPlus,
  FileText,
  FlaskConical,
  Library,
  ListChecks,
  LogOut,
  Pill,
  Receipt,
  ScrollText,
  ShieldPlus,
  Stethoscope,
  TestTube2,
  Users,
  Wallet,
  Phone,
  PhoneOff,
  Mail,
  MailX,
  MapPinOff,
  CalendarX,
  Warehouse,
} from "lucide-react";
import type { KpiCard } from "../api/dashboardApi";

const iconMap: Record<string, any> = {
  Activity, AlertTriangle, Boxes, Building2, CircleDollarSign, ClipboardPlus,
  FileText, FlaskConical, Library, ListChecks, LogOut, Pill, Receipt,
  ScrollText, ShieldPlus, Stethoscope, TestTube2, Users, Wallet, Warehouse, Phone, PhoneOff, Mail, MailX, MapPinOff, CalendarX
};

export default function KpiGrid({ kpis }: { kpis: KpiCard[] }) {
  return (
    <div className="kpi-grid">
      {kpis.map((kpi) => {
        const Icon = iconMap[kpi.icon] ?? Activity;
        return (
          <div className="card kpi-card" key={kpi.title} title={kpi.evidence}>
            <div className={`kpi-icon ${kpi.tone}`}><Icon size={28} /></div>
            <div>
              <div className="kpi-title">{kpi.title}</div>
              <div className="kpi-value">{kpi.value}</div>
              {kpi.subtitle && <div className="kpi-sub">{kpi.subtitle}</div>}
            </div>
          </div>
        );
      })}
    </div>
  );
}
