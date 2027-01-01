import { useState } from 'react'
import type { PharmacyRoute } from '../../types/pharmacy'
import {
  ArrowRightIcon,
  BellIcon,
  ChatRequestIcon,
  DashboardGridIcon,
  InventoryBoxIcon,
  MapPinIcon,
  PillIcon,
  SettingsGearIcon,
  StoreIcon,
} from '../icons/PharmacyIcons'
import {
  HELP_CATEGORIES,
  type HelpCategoryId,
  type HelpCategoryMeta,
} from './helpContent'

interface HelpCategoriesSectionProps {
  selectedCategoryId: HelpCategoryId
  onSelectCategory: (id: HelpCategoryId) => void
  onNavigate: (route: PharmacyRoute) => void
  onNeedSupportForCategory: (supportCategory: string, topicTitle: string) => void
}

function getCategoryIcon(id: HelpCategoryId) {
  switch (id) {
    case 'dashboard':
      return <DashboardGridIcon size={18} />
    case 'medicines':
      return <PillIcon size={18} />
    case 'inventory':
      return <InventoryBoxIcon size={18} />
    case 'farmer-requests':
      return <ChatRequestIcon size={18} />
    case 'pharmacy-profile':
      return <StoreIcon size={18} />
    case 'location-hours':
      return <MapPinIcon size={18} />
    case 'notifications':
      return <BellIcon size={18} />
    case 'settings':
      return <SettingsGearIcon size={18} />
  }
}

export function HelpCategoriesSection({
  selectedCategoryId,
  onSelectCategory,
  onNavigate,
  onNeedSupportForCategory,
}: HelpCategoriesSectionProps) {
  const [completedSteps, setCompletedSteps] = useState<Record<string, boolean>>({})

  const activeCategory: HelpCategoryMeta =
    HELP_CATEGORIES.find((c) => c.id === selectedCategoryId) ?? HELP_CATEGORIES[0]

  function toggleStep(stepKey: string) {
    setCompletedSteps((prev) => ({ ...prev, [stepKey]: !prev[stepKey] }))
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
      <div className="help-categories-grid" aria-label="Help Categories">
        {HELP_CATEGORIES.map((category) => {
          const isSelected = category.id === selectedCategoryId
          return (
            <button
              key={category.id}
              type="button"
              className={`help-category-card ${isSelected ? 'is-selected' : ''}`}
              aria-pressed={isSelected}
              onClick={() => onSelectCategory(category.id)}
              style={{ flexDirection: 'row', alignItems: 'center', gap: '12px', padding: '12px 14px' }}
            >
              <div className="help-category-icon" aria-hidden="true" style={{ flexShrink: 0 }}>
                {getCategoryIcon(category.id)}
              </div>
              <span style={{ fontWeight: 700, fontSize: '0.9rem', color: 'var(--pa-text-main)' }}>
                {category.title}
              </span>
            </button>
          )
        })}
      </div>

      {/* Selected Category Interactive Checklist */}
      <section className="dash-card" aria-labelledby="selected-guide-heading">
        {activeCategory.articles.map((article) => {
          const doneCount = article.steps.filter(
            (_, idx) => completedSteps[`${article.id}-${idx}`],
          ).length
          const progressPct = Math.round((doneCount / article.steps.length) * 100)

          return (
            <div key={article.id}>
              <div className="dash-card-header" style={{ flexWrap: 'wrap', marginBottom: '10px' }}>
                <div>
                  <h3 id="selected-guide-heading" className="dash-card-title">
                    {article.title}
                  </h3>
                  <span style={{ fontSize: '0.78rem', color: 'var(--pa-text-secondary)' }}>
                    Click steps to check off ({doneCount}/{article.steps.length})
                  </span>
                </div>

                <div style={{ display: 'inline-flex', flexWrap: 'wrap', gap: '8px' }}>
                  <button
                    type="button"
                    className="btn-secondary"
                    onClick={() =>
                      onNeedSupportForCategory(
                        activeCategory.supportIssueCategory,
                        `Help with ${activeCategory.title}`,
                      )
                    }
                    style={{ fontSize: '0.8rem', padding: '7px 12px' }}
                  >
                    Ask Support
                  </button>
                  <button
                    type="button"
                    className="btn-primary"
                    onClick={() => onNavigate(activeCategory.route)}
                    style={{ fontSize: '0.8rem', padding: '7px 13px' }}
                  >
                    <span>Open {activeCategory.title}</span>
                    <ArrowRightIcon size={14} />
                  </button>
                </div>
              </div>

              <div className="help-progress-track" aria-hidden="true" style={{ marginBottom: '12px' }}>
                <div
                  className="help-progress-fill"
                  style={{ width: `${progressPct}%` }}
                />
              </div>

              <div className="help-steps-list" role="group" aria-label="Walkthrough steps">
                {article.steps.map((step, index) => {
                  const key = `${article.id}-${index}`
                  const isDone = Boolean(completedSteps[key])
                  return (
                    <button
                      key={step}
                      type="button"
                      className={`help-step-btn ${isDone ? 'is-done' : ''}`}
                      aria-pressed={isDone}
                      onClick={() => toggleStep(key)}
                    >
                      <span className="help-step-num" aria-hidden="true">
                        {isDone ? '✓' : index + 1}
                      </span>
                      <span
                        style={{
                          textDecoration: isDone ? 'line-through' : 'none',
                          flex: 1,
                        }}
                      >
                        {step}
                      </span>
                    </button>
                  )
                })}
              </div>
            </div>
          )
        })}
      </section>
    </div>
  )
}
