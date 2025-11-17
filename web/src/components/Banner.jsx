import { Link } from 'react-router-dom'
import './Banner.css'

export default function Banner({ title }) {
  if (!title) return null

  return (
    <div className="banner">
      <div className="banner-content">
        <h1 className="banner-title">{title.name}</h1>
        
        <p className="banner-description">
          {title.description}
        </p>
        
        <div className="banner-buttons">
          <Link to={`/watch/${title.id}`} className="btn-primary">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor">
              <path d="M8 5v14l11-7z"/>
            </svg>
            Assistir
          </Link>
          
          <button className="btn-secondary">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            Mais informações
          </button>
        </div>
      </div>
      
      <div className="banner-fade" />
    </div>
  )
}

