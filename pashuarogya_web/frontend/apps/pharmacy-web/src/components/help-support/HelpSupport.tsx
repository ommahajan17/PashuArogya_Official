import { useMemo, useState } from 'react'
import type { DataConnectionStatus, PharmacyRoute } from '../../types/pharmacy'
import { ContactSupportSection } from './ContactSupportSection'
import { HelpCategoriesSection } from './HelpCategoriesSection'
import {
  HELP_CATEGORIES,
  HELP_FAQS,
  type HelpArticleGuide,
  type HelpCategoryId,
  type HelpFaqItem,
  type SupportTicketRecord,
} from './helpContent'
import { HelpFaqSection } from './HelpFaqSection'
import { HelpSearchSection } from './HelpSearchSection'
import { MySupportRequestsSection } from './MySupportRequestsSection'

type SupportTab = 'guides' | 'faqs' | 'contact'

interface HelpSupportViewProps {
  connectionStatus?: DataConnectionStatus
  onNavigate?: (route: PharmacyRoute) => void
}

export function HelpSupportView({
  connectionStatus = 'demo',
  onNavigate,
}: HelpSupportViewProps) {
  const [activeTab, setActiveTab] = useState<SupportTab>('guides')
  const [searchQuery, setSearchQuery] = useState('')
  const [selectedCategoryId, setSelectedCategoryId] =
    useState<HelpCategoryId>('dashboard')
  const [faqCategoryFilter, setFaqCategoryFilter] = useState<'ALL' | HelpCategoryId>(
    'ALL',
  )
  const [expandedFaqIds, setExpandedFaqIds] = useState<string[]>(
    HELP_FAQS[0] ? [HELP_FAQS[0].id] : [],
  )

  const [supportPrefill, setSupportPrefill] = useState<{
    category: string
    subject: string
    nonce: number
  }>({ category: '', subject: '', nonce: 0 })

  const [demoTickets, setDemoTickets] = useState<SupportTicketRecord[]>([])

  const allArticles = useMemo(
    () => HELP_CATEGORIES.flatMap((c) => c.articles),
    [],
  )

  const matchedArticles = useMemo(() => {
    const q = searchQuery.trim().toLowerCase()
    if (!q) return []
    return allArticles.filter(
      (article) =>
        article.title.toLowerCase().includes(q) ||
        article.steps.some((step) => step.toLowerCase().includes(q)),
    )
  }, [allArticles, searchQuery])

  const filteredFaqs = useMemo(() => {
    const q = searchQuery.trim().toLowerCase()
    return HELP_FAQS.filter((faq) => {
      const matchesCat =
        faqCategoryFilter === 'ALL' || faq.categoryId === faqCategoryFilter
      const matchesSearch =
        !q ||
        faq.question.toLowerCase().includes(q) ||
        faq.answer.toLowerCase().includes(q) ||
        faq.categoryLabel.toLowerCase().includes(q)
      return matchesCat && matchesSearch
    })
  }, [faqCategoryFilter, searchQuery])

  const searchMatchedFaqs = useMemo(() => {
    const q = searchQuery.trim().toLowerCase()
    if (!q) return []
    return HELP_FAQS.filter(
      (faq) =>
        faq.question.toLowerCase().includes(q) ||
        faq.answer.toLowerCase().includes(q),
    )
  }, [searchQuery])

  function handleSelectArticle(article: HelpArticleGuide) {
    setActiveTab('guides')
    setSelectedCategoryId(article.categoryId)
  }

  function handleSelectFaq(faq: HelpFaqItem) {
    setActiveTab('faqs')
    setFaqCategoryFilter(faq.categoryId)
    setExpandedFaqIds((prev) =>
      prev.includes(faq.id) ? prev : [...prev, faq.id],
    )
  }

  function handleJumpToSupport(category = '', subject = '') {
    setSupportPrefill({
      category,
      subject,
      nonce: Date.now(),
    })
    setActiveTab('contact')
  }

  function handleToggleFaq(id: string) {
    setExpandedFaqIds((prev) =>
      prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id],
    )
  }

  function handleResetFaqFilters() {
    setSearchQuery('')
    setFaqCategoryFilter('ALL')
  }

  function handleAddDemoTicket(ticket: SupportTicketRecord) {
    setDemoTickets((prev) => [ticket, ...prev])
  }

  function handleToggleTicketStatus(ticketId: string) {
    const nowFormatted = new Date().toLocaleString('en-IN', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hour12: true,
    })
    setDemoTickets((prev) =>
      prev.map((t) =>
        t.id === ticketId
          ? {
              ...t,
              status: t.status === 'RESOLVED' ? 'OPEN' : 'RESOLVED',
              updatedAt: nowFormatted,
            }
          : t,
      ),
    )
  }

  function handleAddTicketFollowUp(ticketId: string, note: string) {
    const nowFormatted = new Date().toLocaleString('en-IN', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hour12: true,
    })
    setDemoTickets((prev) =>
      prev.map((t) =>
        t.id === ticketId
          ? { ...t, followUpNote: note, updatedAt: nowFormatted }
          : t,
      ),
    )
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '18px' }}>
      {/* Compact Search Bar */}
      <HelpSearchSection
        query={searchQuery}
        onQueryChange={setSearchQuery}
        matchedArticles={matchedArticles}
        matchedFaqs={searchMatchedFaqs}
        onSelectArticle={handleSelectArticle}
        onSelectFaq={handleSelectFaq}
        onJumpToSupport={() => handleJumpToSupport()}
      />

      {/* Focused 3-Tab Switcher */}
      <div>
        <div className="catalogue-tabs" role="tablist" aria-label="Help center sections">
          <button
            type="button"
            role="tab"
            aria-selected={activeTab === 'guides'}
            className={`catalogue-tab-btn ${activeTab === 'guides' ? 'is-active' : ''}`}
            onClick={() => setActiveTab('guides')}
          >
            <span>Help Guides</span>
            <span className="catalogue-tab-badge">{HELP_CATEGORIES.length}</span>
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={activeTab === 'faqs'}
            className={`catalogue-tab-btn ${activeTab === 'faqs' ? 'is-active' : ''}`}
            onClick={() => setActiveTab('faqs')}
          >
            <span>FAQs</span>
            <span className="catalogue-tab-badge">{HELP_FAQS.length}</span>
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={activeTab === 'contact'}
            className={`catalogue-tab-btn ${activeTab === 'contact' ? 'is-active' : ''}`}
            onClick={() => setActiveTab('contact')}
          >
            <span>Contact Support</span>
            {demoTickets.length > 0 && (
              <span className="catalogue-tab-badge">{demoTickets.length}</span>
            )}
          </button>
        </div>
      </div>

      {/* Tab Content */}
      {activeTab === 'guides' && (
        <HelpCategoriesSection
          selectedCategoryId={selectedCategoryId}
          onSelectCategory={setSelectedCategoryId}
          onNavigate={(route) => onNavigate?.(route)}
          onNeedSupportForCategory={(cat, subject) =>
            handleJumpToSupport(cat, subject)
          }
        />
      )}

      {activeTab === 'faqs' && (
        <HelpFaqSection
          faqs={filteredFaqs}
          faqCategoryFilter={faqCategoryFilter}
          onCategoryFilterChange={setFaqCategoryFilter}
          expandedFaqIds={expandedFaqIds}
          onToggleFaq={handleToggleFaq}
          onResetFilters={handleResetFaqFilters}
          onNavigate={(route) => onNavigate?.(route)}
          onAskSupport={() => handleJumpToSupport()}
          hasQuery={searchQuery.trim().length > 0}
        />
      )}

      {activeTab === 'contact' && (
        <div className="help-support-grid">
          <ContactSupportSection
            key={supportPrefill.nonce}
            connectionStatus={connectionStatus}
            prefillCategory={supportPrefill.category}
            prefillSubject={supportPrefill.subject}
            onSubmitDemoTicket={handleAddDemoTicket}
          />
          <MySupportRequestsSection
            tickets={demoTickets}
            onToggleTicketStatus={handleToggleTicketStatus}
            onAddFollowUp={handleAddTicketFollowUp}
          />
        </div>
      )}

      <p className="inquiry-disclaimer">
        Scope note: PashuArogya Pharmacy Portal manages medicine availability only — not prescriptions, diagnosis, or orders.
      </p>
    </div>
  )
}
