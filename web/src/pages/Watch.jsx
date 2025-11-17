import { useEffect, useState } from 'react'
import axios from 'axios'
import { useParams, Link } from 'react-router-dom'
import VideoPlayer from '../components/VideoPlayer'
import MovieCard from '../components/MovieCard'
import './Watch.css'

export default function Watch() {
  const { id } = useParams()
  const [title, setTitle] = useState(null)
  const [recommendations, setRecommendations] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    setLoading(true)
    
    // Load current title
    axios
      .get(`http://localhost:3001/api/titles/${id}`)
      .then(({ data }) => {
        setTitle(data)
        setLoading(false)
      })
      .catch((error) => {
        console.error('Erro ao carregar título:', error)
        setLoading(false)
      })

    // Load recommendations (all titles except current)
    axios
      .get('http://localhost:3001/api/titles')
      .then(({ data }) => {
        const filtered = data.filter((t) => t.id !== parseInt(id))
        setRecommendations(filtered.slice(0, 6))
      })
      .catch((error) => {
        console.error('Erro ao carregar recomendações:', error)
      })

    // Scroll to top when switching videos
    window.scrollTo(0, 0)
  }, [id])

  if (loading) {
    return (
      <div className="watch-loading">
        <div className="loading-spinner"></div>
      </div>
    )
  }

  if (!title) {
    return (
      <div className="watch-error">
        <h2>Título não encontrado</h2>
        <p>O vídeo que você está procurando não existe.</p>
        <Link to="/" className="btn-primary">
          Voltar para o início
        </Link>
      </div>
    )
  }

  const videoSrc = `http://localhost:3001${title.hlsPath}`

  return (
    <div className="watch">
      <div className="watch-player-container">
        <VideoPlayer src={videoSrc} title={title.name} />
      </div>

      <div className="watch-content">
        <div className="watch-info">
          <div className="watch-header">
            <h1 className="watch-title">{title.name}</h1>
            
            <div className="watch-actions">
              <button className="watch-action-btn" aria-label="Adicionar à lista">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M12 5v14M5 12h14"/>
                </svg>
                Minha Lista
              </button>
              
              <button className="watch-action-btn" aria-label="Gostei">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M14 9V5a3 3 0 00-3-3l-4 9v11h11.28a2 2 0 002-1.7l1.38-9a2 2 0 00-2-2.3zM7 22H4a2 2 0 01-2-2v-7a2 2 0 012-2h3"/>
                </svg>
              </button>
              
              <button className="watch-action-btn" aria-label="Não gostei">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M10 15v4a3 3 0 003 3l4-9V2H5.72a2 2 0 00-2 1.7l-1.38 9a2 2 0 002 2.3zm7-13h2.67A2.31 2.31 0 0122 4v7a2.31 2.31 0 01-2.33 2H17"/>
                </svg>
              </button>
              
              <button className="watch-action-btn" aria-label="Compartilhar">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <circle cx="18" cy="5" r="3"/>
                  <circle cx="6" cy="12" r="3"/>
                  <circle cx="18" cy="19" r="3"/>
                  <path d="M8.59 13.51l6.83 3.98M15.41 6.51l-6.82 3.98"/>
                </svg>
              </button>
            </div>
          </div>

          <div className="watch-metadata">
            {title.duration && (
              <span className="watch-duration">
                {Math.floor(title.duration / 60)}h {title.duration % 60}min
              </span>
            )}
            <span className="watch-year">2024</span>
            <span className="watch-quality">HD</span>
          </div>

          <p className="watch-description">{title.description}</p>
        </div>

        {recommendations.length > 0 && (
          <div className="watch-recommendations">
            <h2 className="watch-recommendations-title">Títulos semelhantes</h2>
            <div className="watch-recommendations-grid">
              {recommendations.map((movie) => (
                <div key={movie.id} className="watch-recommendation-item">
                  <MovieCard title={movie} />
                </div>
              ))}
            </div>
          </div>
        )}
      </div>
    </div>
  )
}
