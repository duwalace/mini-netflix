import { useRef, useState } from 'react'
import MovieCard from './MovieCard'
import './MovieRow.css'

export default function MovieRow({ title, movies }) {
  const rowRef = useRef(null)
  const [scrollPosition, setScrollPosition] = useState(0)
  const [showLeftArrow, setShowLeftArrow] = useState(false)
  const [showRightArrow, setShowRightArrow] = useState(true)

  const handleScroll = (direction) => {
    const container = rowRef.current
    if (!container) return

    const scrollAmount = container.clientWidth * 0.8
    const newPosition = direction === 'left' 
      ? scrollPosition - scrollAmount 
      : scrollPosition + scrollAmount

    container.scrollTo({
      left: newPosition,
      behavior: 'smooth'
    })

    setScrollPosition(newPosition)
    
    // Update arrow visibility
    setTimeout(() => {
      setShowLeftArrow(container.scrollLeft > 0)
      setShowRightArrow(
        container.scrollLeft < container.scrollWidth - container.clientWidth - 10
      )
    }, 300)
  }

  const handleScrollEvent = (e) => {
    const container = e.target
    setShowLeftArrow(container.scrollLeft > 0)
    setShowRightArrow(
      container.scrollLeft < container.scrollWidth - container.clientWidth - 10
    )
  }

  if (!movies || movies.length === 0) return null

  return (
    <div className="movie-row">
      <h2 className="movie-row-title">{title}</h2>
      
      <div className="movie-row-container">
        {showLeftArrow && (
          <button 
            className="movie-row-arrow movie-row-arrow-left"
            onClick={() => handleScroll('left')}
            aria-label="Rolar para esquerda"
          >
            <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor">
              <path d="M15.41 7.41L14 6l-6 6 6 6 1.41-1.41L10.83 12z"/>
            </svg>
          </button>
        )}
        
        <div 
          className="movie-row-list" 
          ref={rowRef}
          onScroll={handleScrollEvent}
        >
          {movies.map((movie) => (
            <div key={movie.id} className="movie-row-item">
              <MovieCard title={movie} />
            </div>
          ))}
        </div>
        
        {showRightArrow && (
          <button 
            className="movie-row-arrow movie-row-arrow-right"
            onClick={() => handleScroll('right')}
            aria-label="Rolar para direita"
          >
            <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor">
              <path d="M8.59 16.59L10 18l6-6-6-6-1.41 1.41L13.17 12z"/>
            </svg>
          </button>
        )}
      </div>
    </div>
  )
}

