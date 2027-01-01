import type { ReactNode } from 'react'

export interface DataTableColumn<T> {
  key: string
  header: string
  align?: 'left' | 'right' | 'center'
  render: (row: T) => ReactNode
}

export interface DataTableProps<T> {
  columns: readonly DataTableColumn<T>[]
  data: readonly T[]
  getRowKey: (row: T) => string | number
  onRowClick?: (row: T) => void
  emptyMessage?: string
  ariaLabel?: string
}

export function DataTable<T>({
  columns,
  data,
  getRowKey,
  onRowClick,
  emptyMessage = 'No records available.',
  ariaLabel = 'Data table',
}: DataTableProps<T>) {
  return (
    <div className="data-table-container" role="region" aria-label={ariaLabel} tabIndex={0}>
      <table className="data-table">
        <thead className="data-table__head">
          <tr className="data-table__head-row">
            {columns.map((column) => (
              <th
                key={column.key}
                scope="col"
                className="data-table__th"
                style={column.align ? { textAlign: column.align } : undefined}
              >
                {column.header}
              </th>
            ))}
          </tr>
        </thead>
        <tbody className="data-table__body">
          {data.length > 0 ? (
            data.map((row) => (
              <tr
                key={getRowKey(row)}
                className={`data-table__row${onRowClick ? ' data-table__row--clickable' : ''}`}
                onClick={onRowClick ? () => onRowClick(row) : undefined}
              >
                {columns.map((column) => (
                  <td
                    key={column.key}
                    className="data-table__td"
                    style={column.align ? { textAlign: column.align } : undefined}
                  >
                    {column.render(row)}
                  </td>
                ))}
              </tr>
            ))
          ) : (
            <tr className="data-table__empty-row">
              <td colSpan={columns.length} className="data-table__empty-cell">
                {emptyMessage}
              </td>
            </tr>
          )}
        </tbody>
      </table>
    </div>
  )
}
