import { CalendarDays, Download, RefreshCw } from "lucide-react";
import { Filter, ReferenceOption, formatRange } from "../api/dashboardApi";

type Props = {
  title: string;
  subtitle: string;
  filter: Filter;
  departments: ReferenceOption[];
  onFilterChange: (filter: Filter) => void;
  onRefresh: () => void;
  onDownload: () => void;
  hideDepartment?: boolean;
};

export default function Header({ title, subtitle, filter, departments, onFilterChange, onRefresh, onDownload, hideDepartment }: Props) {
  function changeFromDate(value: string) {
    onFilterChange({ ...filter, fromDate: value });
  }

  function changeToDate(value: string) {
    onFilterChange({ ...filter, toDate: value });
  }

  function changeDepartment(value: string) {
    onFilterChange({ ...filter, department: value });
  }

  return (
    <div className="page-top">
      <div>
        <h1>{title}</h1>
        <p>{subtitle}</p>
      </div>

      <div className="header-controls">
        <div className="ceo-date-range" title={formatRange(filter)}>
          <div className="ceo-date-item">
            <div className="date-icon"><CalendarDays size={18} /></div>
            <div className="date-content">
              <span>Từ ngày</span>
              <input type="date" value={filter.fromDate} onChange={(e) => changeFromDate(e.target.value)} />
            </div>
          </div>

          <div className="date-arrow">→</div>

          <div className="ceo-date-item">
            <div className="date-icon"><CalendarDays size={18} /></div>
            <div className="date-content">
              <span>Đến ngày</span>
              <input type="date" value={filter.toDate} onChange={(e) => changeToDate(e.target.value)} />
            </div>
          </div>
        </div>

        {!hideDepartment && (
          <label className="filter-pill department-filter">
            <select value={filter.department} onChange={(e) => changeDepartment(e.target.value)}>
              <option value="ALL">Tất cả khoa phòng</option>
              {departments.map((d) => (
                <option key={d.value} value={d.value}>{d.label}</option>
              ))}
            </select>
          </label>
        )}

        <button className="icon-button" onClick={onRefresh} title="Refresh"><RefreshCw size={20} /></button>
        <button className="icon-button" onClick={onDownload} title="Download Excel"><Download size={20} /></button>
      </div>
    </div>
  );
}
