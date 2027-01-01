import {
  useEffect,
  useMemo,
  useRef,
  useState,
  type KeyboardEvent,
  type ReactNode,
} from 'react'
import { CheckIcon, ChevronDownIcon } from './icons/PharmacyIcons'

export interface ThemedOption<T extends string = string> {
  value: T
  label: string
  icon?: ReactNode
  dotColor?: string
}

interface ThemedSelectProps<T extends string = string> {
  id?: string
  value: T
  onChange: (value: T) => void
  options: ThemedOption<T>[]
  placeholder?: string
  leadingIcon?: ReactNode
  ariaLabel?: string
  height?: number
}

/**
 * Plain green-and-white interactive dropdown replacement for native <select>,
 * ensuring consistent light theming and option icons/status indicators.
 */
export function ThemedSelect<T extends string = string>({
  id,
  value,
  onChange,
  options,
  placeholder = 'Select an option',
  leadingIcon,
  ariaLabel,
  height = 40,
}: ThemedSelectProps<T>) {
  const [open, setOpen] = useState(false)
  const [highlightedIndex, setHighlightedIndex] = useState(-1)
  const rootRef = useRef<HTMLDivElement | null>(null)

  const selectedOption = useMemo(
    () => options.find((opt) => opt.value === value) ?? null,
    [options, value],
  )

  useEffect(() => {
    if (!open) return
    function handleOutside(e: MouseEvent) {
      if (rootRef.current && !rootRef.current.contains(e.target as Node)) {
        setOpen(false)
      }
    }
    document.addEventListener('mousedown', handleOutside)
    return () => document.removeEventListener('mousedown', handleOutside)
  }, [open])

  function handleToggle() {
    setOpen((prev) => {
      const next = !prev
      if (next) {
        const idx = options.findIndex((opt) => opt.value === value)
        setHighlightedIndex(idx >= 0 ? idx : 0)
      }
      return next
    })
  }

  function handleSelect(val: T) {
    onChange(val)
    setOpen(false)
  }

  function handleKeyDown(e: KeyboardEvent<HTMLButtonElement>) {
    if (e.key === 'Escape') {
      setOpen(false)
      return
    }
    if (e.key === 'ArrowDown') {
      e.preventDefault()
      if (!open) {
        setOpen(true)
        setHighlightedIndex(0)
      } else {
        setHighlightedIndex((prev) => (prev + 1) % Math.max(options.length, 1))
      }
      return
    }
    if (e.key === 'ArrowUp') {
      e.preventDefault()
      if (!open) {
        setOpen(true)
        setHighlightedIndex(Math.max(options.length - 1, 0))
      } else {
        setHighlightedIndex((prev) => (prev - 1 + options.length) % Math.max(options.length, 1))
      }
      return
    }
    if (e.key === 'Enter' && open && highlightedIndex >= 0 && options[highlightedIndex]) {
      e.preventDefault()
      handleSelect(options[highlightedIndex].value)
    }
  }

  return (
    <div ref={rootRef} className="themed-control">
      <button
        id={id}
        type="button"
        className={`themed-select-trigger ${open ? 'is-open' : ''}`}
        style={{ minHeight: `${height}px`, height: `${height}px` }}
        aria-haspopup="listbox"
        aria-expanded={open}
        aria-label={ariaLabel}
        onClick={handleToggle}
        onKeyDown={handleKeyDown}
      >
        <span className="themed-select-value">
          {selectedOption?.dotColor ? (
            <span
              className="themed-status-dot"
              style={{ backgroundColor: selectedOption.dotColor }}
              aria-hidden="true"
            />
          ) : selectedOption?.icon ? (
            <span className="themed-option-icon">{selectedOption.icon}</span>
          ) : leadingIcon ? (
            <span className="themed-option-icon">{leadingIcon}</span>
          ) : null}
          <span
            className={`themed-select-value-text ${selectedOption ? '' : 'themed-select-placeholder'}`}
          >
            {selectedOption ? selectedOption.label : placeholder}
          </span>
        </span>
        <span className={`themed-select-caret ${open ? 'is-open' : ''}`}>
          <ChevronDownIcon size={15} />
        </span>
      </button>

      {open && (
        <div className="themed-dropdown-menu" role="listbox" aria-label={ariaLabel || placeholder}>
          {options.map((opt, idx) => {
            const isSelected = opt.value === value
            const isHighlighted = idx === highlightedIndex
            return (
              <button
                key={opt.value}
                type="button"
                role="option"
                aria-selected={isSelected}
                className={`themed-dropdown-option ${isSelected ? 'is-selected' : ''} ${
                  isHighlighted ? 'is-highlighted' : ''
                }`}
                onClick={() => handleSelect(opt.value)}
                onMouseEnter={() => setHighlightedIndex(idx)}
              >
                <span className="themed-dropdown-option-main">
                  {opt.dotColor ? (
                    <span
                      className="themed-status-dot"
                      style={{ backgroundColor: opt.dotColor }}
                      aria-hidden="true"
                    />
                  ) : opt.icon ? (
                    <span className="themed-option-icon">{opt.icon}</span>
                  ) : null}
                  <span>{opt.label}</span>
                </span>
                {isSelected && <CheckIcon size={14} />}
              </button>
            )
          })}
        </div>
      )}
    </div>
  )
}

interface ThemedComboboxProps {
  id?: string
  value: string
  onChange: (value: string) => void
  options: Array<{ value: string; label?: string; icon?: ReactNode }>
  placeholder?: string
  leadingIcon?: ReactNode
  ariaLabel?: string
}

/**
 * Light-themed editable combobox replacement for native <datalist>,
 * letting users type freely or pick from categorized icon suggestions.
 */
export function ThemedCombobox({
  id,
  value,
  onChange,
  options,
  placeholder,
  leadingIcon,
  ariaLabel,
}: ThemedComboboxProps) {
  const [open, setOpen] = useState(false)
  const [filterQuery, setFilterQuery] = useState('')
  const rootRef = useRef<HTMLDivElement | null>(null)

  const filteredOptions = useMemo(() => {
    const q = filterQuery.trim().toLowerCase()
    if (!q) return options
    return options.filter((opt) =>
      (opt.label || opt.value).toLowerCase().includes(q),
    )
  }, [options, filterQuery])

  useEffect(() => {
    if (!open) return
    function handleOutside(e: MouseEvent) {
      if (rootRef.current && !rootRef.current.contains(e.target as Node)) {
        setOpen(false)
        setFilterQuery('')
      }
    }
    document.addEventListener('mousedown', handleOutside)
    return () => document.removeEventListener('mousedown', handleOutside)
  }, [open])

  return (
    <div ref={rootRef} className="themed-control">
      <div className="themed-combobox-wrap">
        {leadingIcon && <span className="input-leading-icon">{leadingIcon}</span>}
        <input
          id={id}
          type="text"
          className={`form-input themed-combobox-input ${leadingIcon ? 'has-leading-icon' : ''}`}
          placeholder={placeholder}
          aria-label={ariaLabel}
          autoComplete="off"
          value={value}
          onFocus={() => {
            setFilterQuery('')
            setOpen(true)
          }}
          onChange={(e) => {
            const nextVal = e.target.value
            onChange(nextVal)
            setFilterQuery(nextVal)
            setOpen(true)
          }}
          onKeyDown={(e) => {
            if (e.key === 'Escape') {
              setOpen(false)
              setFilterQuery('')
            }
          }}
        />
        <button
          type="button"
          className="themed-combobox-toggle"
          aria-label={open ? 'Close options' : 'Show options'}
          onClick={() => {
            setFilterQuery('')
            setOpen((prev) => !prev)
          }}
        >
          <span className={`themed-select-caret ${open ? 'is-open' : ''}`}>
            <ChevronDownIcon size={15} />
          </span>
        </button>
      </div>

      {open && (
        <div className="themed-dropdown-menu" role="listbox" aria-label={ariaLabel || placeholder}>
          {filteredOptions.length === 0 ? (
            <div className="themed-dropdown-empty">
              No matching presets — keeping custom entry
            </div>
          ) : (
            filteredOptions.map((opt) => {
              const label = opt.label || opt.value
              const isSelected = value.trim().toLowerCase() === opt.value.trim().toLowerCase()
              return (
                <button
                  key={opt.value}
                  type="button"
                  role="option"
                  aria-selected={isSelected}
                  className={`themed-dropdown-option ${isSelected ? 'is-selected' : ''}`}
                  onClick={() => {
                    onChange(opt.value)
                    setFilterQuery('')
                    setOpen(false)
                  }}
                >
                  <span className="themed-dropdown-option-main">
                    {opt.icon && <span className="themed-option-icon">{opt.icon}</span>}
                    <span>{label}</span>
                  </span>
                  {isSelected && <CheckIcon size={14} />}
                </button>
              )
            })
          )}
        </div>
      )}
    </div>
  )
}
