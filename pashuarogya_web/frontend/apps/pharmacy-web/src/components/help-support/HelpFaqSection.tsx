import type { PharmacyRoute } from '../../types/pharmacy'
import { ArrowRightIcon, ChevronDownIcon } from '../icons/PharmacyIcons'
import {
  HELP_CATEGORIES,
  type HelpCategoryId,
  type HelpFaqItem,
} from './helpContent'

interface HelpFaqSectionProps {
  faqs: HelpFaqItem[]
  faqCategoryFilter: 'ALL' | HelpCategoryId
  onCategoryFilterChange: (cat: 'ALL' | HelpCategoryId) => void
  expandedFaqIds: string[]
  onToggleFaq: (faqId: string) => void
  onResetFilters: () => void
  onNavigate: (route: PharmacyRoute) => void
  onAskSupport: () => void
  hasQuery: boolean
}

export function HelpFaqSection({
  faqs,
  faqCategoryFilter,
  onCategoryFilterChange,
  expandedFaqIds,
  onToggleFaq,
  onResetFilters,
  onNavigate,
  onAskSupport,
  hasQuery,
}: HelpFaqSectionProps) {
  return (
    <section className="dash-card" aria-labelledby="help-faq-heading">
      <div className="dash-card-header" style={{ marginBottom: '12px' }}>
        <h2 id="help-faq-heading" className="dash-card-title">
          Frequently Asked Questions
        </h2>
        <button
          type="button"
          className="dash-card-link"
          onClick={onAskSupport}
        >
          <span>Still need help? Contact Support</span>
          <ArrowRightIcon size={14} />
        </button>
      </div>

      {/* Category Filter Pills */}
      <div className="faq-pills-row" role="tablist" aria-label="Filter FAQs by category">
        <button
          type="button"
          role="tab"
          aria-selected={faqCategoryFilter === 'ALL'}
          className={`faq-pill ${faqCategoryFilter === 'ALL' ? 'is-active' : ''}`}
          onClick={() => onCategoryFilterChange('ALL')}
        >
          All
        </button>
        {HELP_CATEGORIES.filter((c) => c.id !== 'dashboard').map((cat) => (
          <button
            key={cat.id}
            type="button"
            role="tab"
            aria-selected={faqCategoryFilter === cat.id}
            className={`faq-pill ${faqCategoryFilter === cat.id ? 'is-active' : ''}`}
            onClick={() => onCategoryFilterChange(cat.id)}
          >
            {cat.title}
          </button>
        ))}
      </div>

      {faqs.length === 0 ? (
        <div className="table-empty-state">
          <div className="table-empty-title">No matching FAQs</div>
          {hasQuery && (
            <div style={{ marginTop: '10px' }}>
              <button type="button" className="btn-secondary" onClick={onResetFilters}>
                Reset Filters
              </button>
            </div>
          )}
        </div>
      ) : (
        <div className="faq-list">
          {faqs.map((faq) => {
            const isOpen = expandedFaqIds.includes(faq.id)
            return (
              <div key={faq.id} className="faq-item">
                <button
                  type="button"
                  className="faq-trigger"
                  aria-expanded={isOpen}
                  aria-controls={`faq-panel-${faq.id}`}
                  onClick={() => onToggleFaq(faq.id)}
                >
                  <span>{faq.question}</span>
                  <ChevronDownIcon
                    size={18}
                    className={`faq-chevron ${isOpen ? 'is-open' : ''}`}
                  />
                </button>
                {isOpen && (
                  <div id={`faq-panel-${faq.id}`} className="faq-answer">
                    <p>{faq.answer}</p>
                    <div style={{ marginTop: '10px' }}>
                      <button
                        type="button"
                        className="btn-action btn-action-view"
                        onClick={() => onNavigate(faq.route)}
                      >
                        <span>Go to {faq.categoryLabel}</span>
                        <ArrowRightIcon size={13} />
                      </button>
                    </div>
                  </div>
                )}
              </div>
            )
          })}
        </div>
      )}
    </section>
  )
}
