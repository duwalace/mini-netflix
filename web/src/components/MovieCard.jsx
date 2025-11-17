import { useState } from 'react'
import { Link } from 'react-router-dom'
import './MovieCard.css'

export default function MovieCard({ title }) {
  const [imageError, setImageError] = useState(false)

  return (
    <Link to={`/watch/${title.id}`} className="movie-card">
      <div className="movie-card-image">
        {!imageError && title.coverUrl ? (
          <img 
            src={`http://localhost:3001${title.coverUrl}`} 
            alt={title.name}
            onError={() => setImageError(true)}
          />
        ) : (
          <div className="movie-card-placeholder">
            <span>{title.name}</span>
          </div>
        )}
        
        <div className="movie-card-overlay">
          <div className="movie-card-info">
            <h3 className="movie-card-title">{title.name}</h3>
            <p className="movie-card-description">
              {title.description?.substring(0, 100)}
              {title.description?.length > 100 ? '...' : ''}
            </p>
            
            <div className="movie-card-actions">
              <button className="movie-card-btn play-btn" aria-label="Assistir">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor">
                  <path d="M8 5v14l11-7z"/>
                </svg>
              </button>
              
              <button className="movie-card-btn icon-btn" aria-label="Adicionar à lista">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M12 5v14M5 12h14"/>
                </svg>
              </button>
              
              <button className="movie-card-btn icon-btn" aria-label="Gostei">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M14 9V5a3 3 0 00-3-3l-4 9v11h11.28a2 2 0 002-1.7l1.38-9a2 2 0 00-2-2.3zM7 22H4a2 2 0 01-2-2v-7a2 2 0 012-2h3"/>
                </svg>
              </button>
              
              <button className="movie-card-btn icon-btn expand-btn" aria-label="Mais informações">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M19 9l-7 7-7-7"/>
                </svg>
              </button>
            </div>
            
            {title.duration && (
              <div className="movie-card-meta">
                <span className="movie-duration">
                  {Math.floor(title.duration / 60)}h {title.duration % 60}min
                </span>
              </div>
            )}
          </div>
        </div>
      </div>
    </Link>
  )
}

