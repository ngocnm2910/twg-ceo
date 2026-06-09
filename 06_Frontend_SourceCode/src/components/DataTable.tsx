import { useMemo, useState } from "react";

export default function DataTable({ title, rows, pageSize = 10 }: { title: string; rows: any[]; pageSize?: number }) {
  const data = rows || [];
  const columns = data.length ? Object.keys(data[0]) : [];
  const [page, setPage] = useState(1);

  const totalPages = Math.max(1, Math.ceil(data.length / pageSize));
  const currentPage = Math.min(page, totalPages);

  const pageRows = useMemo(() => {
    const start = (currentPage - 1) * pageSize;
    return data.slice(start, start + pageSize);
  }, [data, currentPage, pageSize]);

  function prev() {
    setPage((p) => Math.max(1, p - 1));
  }

  function next() {
    setPage((p) => Math.min(totalPages, p + 1));
  }

  return (
    <div className="card table-card">
      <div className="table-header">
        <h3>{title}</h3>
        {data.length > pageSize && (
          <div className="pagination">
            <button onClick={prev} disabled={currentPage <= 1}>Trước</button>
            <span>Trang {currentPage}/{totalPages}</span>
            <button onClick={next} disabled={currentPage >= totalPages}>Sau</button>
          </div>
        )}
      </div>

      {!data.length ? <div className="empty">Không có dữ liệu</div> : (
        <div className="table-wrap">
          <table>
            <thead><tr>{columns.map(c => <th key={c}>{c}</th>)}</tr></thead>
            <tbody>
              {pageRows.map((row, i) => <tr key={i}>{columns.map(c => <td key={c}>{String(row[c] ?? "")}</td>)}</tr>)}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
