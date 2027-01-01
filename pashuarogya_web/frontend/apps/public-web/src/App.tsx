import { useState, useEffect } from 'react'
import { Header, type AppNavRoute } from './components/Header'
import { HomePage } from './components/HomePage'
import { AboutUs } from './components/AboutUs'
import { HowItWorksPage } from './components/HowItWorksPage'
import { AiHealthPage } from './components/AiHealthPage'
import { ForFarmersPage } from './components/ForFarmersPage'
import { ForVeterinariansPage } from './components/ForVeterinariansPage'
import { ForGoshalasPage } from './components/ForGoshalasPage'
import { ForPharmaciesPage } from './components/ForPharmaciesPage'
import { CommunityHealthPage } from './components/CommunityHealthPage'
import { ContactPage } from './components/ContactPage'
import { Footer } from './components/Footer'

export type AppRoute = AppNavRoute

function getInitialRoute(): AppRoute {
  if (typeof window === 'undefined') return 'home'
  const hash = window.location.hash.toLowerCase()
  if (hash === '#/about' || hash === '#about' || window.location.pathname === '/about') {
    return 'about'
  }
  if (
    hash === '#/how-it-works' ||
    hash === '#how-it-works-page' ||
    window.location.pathname === '/how-it-works'
  ) {
    return 'how-it-works'
  }
  if (
    hash === '#/ai-health' ||
    hash === '#ai-health-page' ||
    window.location.pathname === '/ai-health'
  ) {
    return 'ai-health'
  }
  if (
    hash === '#/for-farmers' ||
    hash === '#for-farmers' ||
    window.location.pathname === '/for-farmers'
  ) {
    return 'for-farmers'
  }
  if (
    hash === '#/for-veterinarians' ||
    hash === '#for-veterinarians' ||
    window.location.pathname === '/for-veterinarians'
  ) {
    return 'for-veterinarians'
  }
  if (
    hash === '#/for-goshalas' ||
    hash === '#for-goshalas' ||
    window.location.pathname === '/for-goshalas'
  ) {
    return 'for-goshalas'
  }
  if (
    hash === '#/for-pharmacies' ||
    hash === '#for-pharmacies' ||
    window.location.pathname === '/for-pharmacies'
  ) {
    return 'for-pharmacies'
  }
  if (
    hash === '#/community-health' ||
    hash === '#community-health' ||
    window.location.pathname === '/community-health'
  ) {
    return 'community-health'
  }
  if (
    hash === '#/contact' ||
    hash === '#contact' ||
    window.location.pathname === '/contact'
  ) {
    return 'contact'
  }
  return 'home'
}

export default function App() {
  const [route, setRoute] = useState<AppRoute>(getInitialRoute)

  useEffect(() => {
    function handleRouteSync() {
      const hash = window.location.hash.toLowerCase()
      if (hash === '#/about' || hash === '#about' || window.location.pathname === '/about') {
        setRoute('about')
      } else if (
        hash === '#/how-it-works' ||
        hash === '#how-it-works-page' ||
        window.location.pathname === '/how-it-works'
      ) {
        setRoute('how-it-works')
      } else if (
        hash === '#/ai-health' ||
        hash === '#ai-health-page' ||
        window.location.pathname === '/ai-health'
      ) {
        setRoute('ai-health')
      } else if (
        hash === '#/for-farmers' ||
        hash === '#for-farmers' ||
        window.location.pathname === '/for-farmers'
      ) {
        setRoute('for-farmers')
      } else if (
        hash === '#/for-veterinarians' ||
        hash === '#for-veterinarians' ||
        window.location.pathname === '/for-veterinarians'
      ) {
        setRoute('for-veterinarians')
      } else if (
        hash === '#/for-goshalas' ||
        hash === '#for-goshalas' ||
        window.location.pathname === '/for-goshalas'
      ) {
        setRoute('for-goshalas')
      } else if (
        hash === '#/for-pharmacies' ||
        hash === '#for-pharmacies' ||
        window.location.pathname === '/for-pharmacies'
      ) {
        setRoute('for-pharmacies')
      } else if (
        hash === '#/community-health' ||
        hash === '#community-health' ||
        window.location.pathname === '/community-health'
      ) {
        setRoute('community-health')
      } else if (
        hash === '#/contact' ||
        hash === '#contact' ||
        window.location.pathname === '/contact'
      ) {
        setRoute('contact')
      } else if (hash === '#home' || hash === '' || hash === '#/') {
        setRoute('home')
      }
    }

    window.addEventListener('hashchange', handleRouteSync)
    window.addEventListener('popstate', handleRouteSync)
    return () => {
      window.removeEventListener('hashchange', handleRouteSync)
      window.removeEventListener('popstate', handleRouteSync)
    }
  }, [])

  useEffect(() => {
    if (route === 'about') {
      document.title = 'About Us | PashuArogya — AI Powered Rural Animal Health & Care'
    } else if (route === 'how-it-works') {
      document.title = 'How It Works | PashuArogya — AI Powered Rural Animal Health & Care'
    } else if (route === 'ai-health') {
      document.title = 'AI Health Support | PashuArogya — AI Powered Rural Animal Health & Care'
    } else if (route === 'for-farmers') {
      document.title = 'For Farmers | PashuArogya — AI Powered Rural Animal Health & Care'
    } else if (route === 'for-veterinarians') {
      document.title = 'For Veterinarians | PashuArogya — AI Powered Rural Animal Health & Care'
    } else if (route === 'for-goshalas') {
      document.title = 'For Goshalas | PashuArogya — AI Powered Rural Animal Health & Care'
    } else if (route === 'for-pharmacies') {
      document.title = 'For Pharmacies | PashuArogya — AI Powered Rural Animal Health & Care'
    } else if (route === 'community-health') {
      document.title = 'Community Health | PashuArogya — AI Powered Rural Animal Health & Care'
    } else if (route === 'contact') {
      document.title = 'Contact Us | PashuArogya — AI Powered Rural Animal Health & Care'
    } else {
      document.title = 'PashuArogya — AI Powered Rural Animal Health & Care Platform'
    }
  }, [route])

  function handleNavigate(newRoute: AppRoute, sectionId?: string) {
    if (newRoute === 'about') {
      setRoute('about')
      if (window.location.hash !== '#/about') {
        window.location.hash = '#/about'
      }
      window.scrollTo({ top: 0, behavior: 'smooth' })
    } else if (newRoute === 'how-it-works') {
      setRoute('how-it-works')
      if (window.location.hash !== '#/how-it-works') {
        window.location.hash = '#/how-it-works'
      }
      window.scrollTo({ top: 0, behavior: 'smooth' })
    } else if (newRoute === 'ai-health') {
      setRoute('ai-health')
      if (window.location.hash !== '#/ai-health') {
        window.location.hash = '#/ai-health'
      }
      window.scrollTo({ top: 0, behavior: 'smooth' })
    } else if (newRoute === 'for-farmers') {
      setRoute('for-farmers')
      if (window.location.hash !== '#/for-farmers') {
        window.location.hash = '#/for-farmers'
      }
      window.scrollTo({ top: 0, behavior: 'smooth' })
    } else if (newRoute === 'for-veterinarians') {
      setRoute('for-veterinarians')
      if (window.location.hash !== '#/for-veterinarians') {
        window.location.hash = '#/for-veterinarians'
      }
      window.scrollTo({ top: 0, behavior: 'smooth' })
    } else if (newRoute === 'for-goshalas') {
      setRoute('for-goshalas')
      if (window.location.hash !== '#/for-goshalas') {
        window.location.hash = '#/for-goshalas'
      }
      window.scrollTo({ top: 0, behavior: 'smooth' })
    } else if (newRoute === 'for-pharmacies') {
      setRoute('for-pharmacies')
      if (window.location.hash !== '#/for-pharmacies') {
        window.location.hash = '#/for-pharmacies'
      }
      window.scrollTo({ top: 0, behavior: 'smooth' })
    } else if (newRoute === 'community-health') {
      setRoute('community-health')
      if (window.location.hash !== '#/community-health') {
        window.location.hash = '#/community-health'
      }
      window.scrollTo({ top: 0, behavior: 'smooth' })
    } else if (newRoute === 'contact') {
      setRoute('contact')
      if (window.location.hash !== '#/contact') {
        window.location.hash = '#/contact'
      }
      window.scrollTo({ top: 0, behavior: 'smooth' })
    } else {
      setRoute('home')
      if (sectionId && sectionId !== 'home') {
        window.location.hash = `#${sectionId}`
        setTimeout(() => {
          const el = document.getElementById(sectionId)
          if (el) {
            el.scrollIntoView({ behavior: 'smooth' })
          } else {
            window.scrollTo({ top: 0, behavior: 'smooth' })
          }
        }, 60)
      } else {
        window.location.hash = '#home'
        window.scrollTo({ top: 0, behavior: 'smooth' })
      }
    }
  }

  return (
    <div
      style={{
        minHeight: '100vh',
        backgroundColor: '#FFFFFF',
        display: 'flex',
        flexDirection: 'column',
        width: '100%',
        overflowX: 'hidden',
      }}
    >
      <Header currentRoute={route} onNavigate={handleNavigate} />
      <main style={{ flex: 1, width: '100%' }}>
        {route === 'about' ? (
          <AboutUs
            onNavigateHome={(sec) => handleNavigate('home', sec)}
            onNavigateHowItWorks={() => handleNavigate('how-it-works')}
          />
        ) : route === 'how-it-works' ? (
          <HowItWorksPage
            onNavigateHome={(sec) => handleNavigate('home', sec)}
            onNavigateAbout={() => handleNavigate('about')}
            onNavigateAiHealth={() => handleNavigate('ai-health')}
          />
        ) : route === 'ai-health' ? (
          <AiHealthPage
            onNavigateHome={(sec) => handleNavigate('home', sec)}
            onNavigateHowItWorks={() => handleNavigate('how-it-works')}
            onNavigateAbout={() => handleNavigate('about')}
            onNavigateForFarmers={() => handleNavigate('for-farmers')}
          />
        ) : route === 'for-farmers' ? (
          <ForFarmersPage
            onNavigateHome={(sec) => handleNavigate('home', sec)}
            onNavigateHowItWorks={() => handleNavigate('how-it-works')}
            onNavigateAiHealth={() => handleNavigate('ai-health')}
            onNavigateAbout={() => handleNavigate('about')}
          />
        ) : route === 'for-veterinarians' ? (
          <ForVeterinariansPage
            onNavigateHome={(sec) => handleNavigate('home', sec)}
            onNavigateHowItWorks={() => handleNavigate('how-it-works')}
            onNavigateAiHealth={() => handleNavigate('ai-health')}
            onNavigateForFarmers={() => handleNavigate('for-farmers')}
            onNavigateAbout={() => handleNavigate('about')}
          />
        ) : route === 'for-goshalas' ? (
          <ForGoshalasPage
            onNavigateHome={(sec) => handleNavigate('home', sec)}
            onNavigateHowItWorks={() => handleNavigate('how-it-works')}
            onNavigateAiHealth={() => handleNavigate('ai-health')}
            onNavigateForFarmers={() => handleNavigate('for-farmers')}
            onNavigateForVeterinarians={() => handleNavigate('for-veterinarians')}
            onNavigateAbout={() => handleNavigate('about')}
          />
        ) : route === 'for-pharmacies' ? (
          <ForPharmaciesPage
            onNavigateHome={(sec) => handleNavigate('home', sec)}
            onNavigateHowItWorks={() => handleNavigate('how-it-works')}
            onNavigateAiHealth={() => handleNavigate('ai-health')}
            onNavigateForFarmers={() => handleNavigate('for-farmers')}
            onNavigateForVeterinarians={() => handleNavigate('for-veterinarians')}
            onNavigateForGoshalas={() => handleNavigate('for-goshalas')}
            onNavigateAbout={() => handleNavigate('about')}
          />
        ) : route === 'community-health' ? (
          <CommunityHealthPage
            onNavigateHome={(sec) => handleNavigate('home', sec)}
            onNavigateHowItWorks={() => handleNavigate('how-it-works')}
            onNavigateAiHealth={() => handleNavigate('ai-health')}
            onNavigateForFarmers={() => handleNavigate('for-farmers')}
            onNavigateForVeterinarians={() => handleNavigate('for-veterinarians')}
            onNavigateForGoshalas={() => handleNavigate('for-goshalas')}
            onNavigateForPharmacies={() => handleNavigate('for-pharmacies')}
            onNavigateAbout={() => handleNavigate('about')}
          />
        ) : route === 'contact' ? (
          <ContactPage
            onNavigateHome={(sec) => handleNavigate('home', sec)}
            onNavigateHowItWorks={() => handleNavigate('how-it-works')}
            onNavigateAiHealth={() => handleNavigate('ai-health')}
            onNavigateForFarmers={() => handleNavigate('for-farmers')}
            onNavigateForVeterinarians={() => handleNavigate('for-veterinarians')}
            onNavigateForGoshalas={() => handleNavigate('for-goshalas')}
            onNavigateForPharmacies={() => handleNavigate('for-pharmacies')}
            onNavigateCommunityHealth={() => handleNavigate('community-health')}
            onNavigateAbout={() => handleNavigate('about')}
          />
        ) : (
          <HomePage
            onNavigate={handleNavigate}
            onNavigateHowItWorks={() => handleNavigate('how-it-works')}
          />
        )}
      </main>
      <Footer
        onNavigateHome={(sec) => handleNavigate('home', sec)}
        onNavigateAbout={() => handleNavigate('about')}
        onNavigateHowItWorks={() => handleNavigate('how-it-works')}
        onNavigateAiHealth={() => handleNavigate('ai-health')}
        onNavigateForFarmers={() => handleNavigate('for-farmers')}
        onNavigateForVeterinarians={() => handleNavigate('for-veterinarians')}
        onNavigateForGoshalas={() => handleNavigate('for-goshalas')}
        onNavigateForPharmacies={() => handleNavigate('for-pharmacies')}
        onNavigateCommunityHealth={() => handleNavigate('community-health')}
        onNavigateContact={() => handleNavigate('contact')}
      />
    </div>
  )
}
