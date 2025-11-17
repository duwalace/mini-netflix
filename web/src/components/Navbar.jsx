import { useState, useEffect } from 'react'
import { Link } from 'react-router-dom'
import './Navbar.css'

export default function Navbar() {
  const [scrolled, setScrolled] = useState(false)

  useEffect(() => {
    const handleScroll = () => {
      setScrolled(window.scrollY > 50)
    }

    window.addEventListener('scroll', handleScroll)
    return () => window.removeEventListener('scroll', handleScroll)
  }, [])

  return (
    <nav className={`navbar ${scrolled ? 'navbar-scrolled' : ''}`}>
      <div className="navbar-content">
        <div className="navbar-left">
          <Link to="/" className="navbar-logo">
            mini-flix
          </Link>
          <ul className="navbar-menu">
            <li>
              <Link to="/" className="navbar-link">Início</Link>
            </li>
            <li>
              <a href="#" className="navbar-link">Séries</a>
            </li>
            <li>
              <a href="#" className="navbar-link">Filmes</a>
            </li>
            <li>
              <a href="#" className="navbar-link">Bombando</a>
            </li>
            <li>
              <a href="#" className="navbar-link">Minha Lista</a>
            </li>
          </ul>
        </div>
        
        <div className="navbar-right">
          <button className="navbar-search" aria-label="Buscar">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none">
              <path d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
          </button>
          
          <button className="navbar-notifications" aria-label="Notificações">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor">
              <path d="M10 2a6 6 0 00-6 6v3.586l-.707.707A1 1 0 004 14h16a1 1 0 00.707-1.707L20 11.586V8a6 6 0 00-6-6h-4z"/>
              <path d="M10 18a2 2 0 104 0h-4z"/>
            </svg>
          </button>

          <div className="navbar-profile">
            <img 
              src="https://i.pravatar.cc/40?img=33" 
              alt="Perfil" 
              className="navbar-avatar"
            />
            <svg className="navbar-dropdown-icon" width="12" height="12" viewBox="0 0 12 12" fill="currentColor">
              <path d="M6 9L1 4h10z"/>
            </svg>
          </div>
        </div>
      </div>
    </nav>
  )
}

