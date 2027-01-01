import { CloseIcon, SearchIcon } from '../icons/PharmacyIcons'
import {
  QUICK_HELP_TOPICS,
  type HelpArticleGuide,
  type HelpFaqItem,
} from './helpContent'

interface HelpSearchSectionProps {
  query: string
  onQueryChange: (value: string) => void
  matchedArticles: HelpArticleGuide[]
  matchedFaqs: HelpFaqItem[]
  onSelectArticle: (article: HelpArticleGuide) => void
  onSelectFaq: (faq: HelpFaqItem) => void
  onJumpToSupport: () => void
}

export function HelpSearchSection({
  query,
  onQueryChange,
  matchedArticles,
  matchedFaqs,
  onSelectArticle,
  onSelectFaq,
  onJumpToSupport,
}: HelpSearchSectionProps) {
  const hasQuery = query.trim().length > 0
  const totalMatches = matchedArticles.length + matchedFaqs.length

  return (
    <section className="help-search-card" aria-label="Search Help and FAQs">
      <div
        style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          flexWrap: 'wrap',
          gap: '12px',
        }}
      >
        <div style={{ position: 'relative', flex: '1 1 320px', maxWidth: '560px' }}>
          <span
            style={{
              position: 'absolute',
              left: '14px',
              top: '50%',
              transform: 'translateY(-50%)',
              color: 'var(--pa-text-secondary)',
              pointerEvents: 'none',
              display: 'flex',
            }}
          >
            <SearchIcon size={17} />
          </span>
          <input
            type="text"
            className="form-input"
            value={query}
            onChange={(e) => onQueryChange(e.target.value)}
            placeholder="Search help guides or FAQs..."
            aria-label="Search help guides or FAQs"
            style={{
              width: '100%',
              paddingLeft: '40px',
              paddingRight: hasQuery ? '36px' : '14px',
              height: '42px',
              backgroundColor: 'var(--pa-surface)',
            }}
          />
          {hasQuery && (
            <button
              type="button"
              onClick={() => onQueryChange('')}
              aria-label="Clear help search"
              style={{
                position: 'absolute',
                right: '10px',
                top: '50%',
                transform: 'translateY(-50%)',
                color: 'var(--pa-text-muted)',
                padding: '4px',
                display: 'flex',
              }}
            >
              <CloseIcon size={15} />
            </button>
          )}
        </div>

        <div className="help-topic-chips" aria-label="Popular topics">
          {QUICK_HELP_TOPICS.map((topic) => {
            const isActive = query.trim().toLowerCase() === topic.toLowerCase()
            return (
              <button
                key={topic}
                type="button"
                className={`help-topic-chip ${isActive ? 'is-active' : ''}`}
                onClick={() => onQueryChange(isActive ? '' : topic)}
              >
                {topic}
              </button>
            )
          })}
        </div>
      </div>

      {hasQuery && (
        <div>
          {totalMatches === 0 ? (
            <div
              style={{
                padding: '10px 14px',
                borderRadius: '10px',
                backgroundColor: 'var(--pa-surface)',
                border: '1px dashed var(--pa-border)',
                fontSize: '0.84rem',
                color: 'var(--pa-text-secondary)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                flexWrap: 'wrap',
                gap: '10px',
              }}
            >
              <span>No results for &ldquo;{query.trim()}&rdquo;.</span>
              <div style={{ display: 'inline-flex', gap: '8px' }}>
                <button
                  type="button"
                  className="btn-secondary"
                  onClick={() => onQueryChange('')}
                  style={{ padding: '5px 11px', fontSize: '0.78rem' }}
                >
                  Clear
                </button>
                <button
                  type="button"
                  className="btn-primary"
                  onClick={onJumpToSupport}
                  style={{ padding: '5px 11px', fontSize: '0.78rem' }}
                >
                  Contact Support
                </button>
              </div>
            </div>
          ) : (
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}>
              {matchedArticles.map((article) => (
                <button
                  key={article.id}
                  type="button"
                  className="btn-action btn-action-view"
                  onClick={() => onSelectArticle(article)}
                >
                  <span>Guide: {article.title}</span>
                </button>
              ))}
              {matchedFaqs.map((faq) => (
                <button
                  key={faq.id}
                  type="button"
                  className="btn-action btn-action-edit"
                  onClick={() => onSelectFaq(faq)}
                >
                  <span>FAQ: {faq.question}</span>
                </button>
              ))}
            </div>
          )}
        </div>
      )}
    </section>
  )
}
