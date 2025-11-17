import { useEffect, useState } from 'react'
import axios from 'axios'
import Banner from '../components/Banner'
import MovieRow from '../components/MovieRow'
import './Home.css'

export default function Home() {
  const [titles, setTitles] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    axios
      .get('http://localhost:3001/api/titles')
      .then(({ data }) => {
        setTitles(data)
        setLoading(false)
      })
      .catch((error) => {
        console.error('Erro ao carregar títulos:', error)
        setLoading(false)
      })
  }, [])

  if (loading) {
    return (
      <div className="home-loading">
        <div className="loading-spinner"></div>
      </div>
    )
  }

  // Organize titles into categories
  const featuredTitle = titles[0]
  const recentTitles = titles.slice(0, 6)
  const popularTitles = titles.slice().reverse().slice(0, 6)
  const allTitles = titles

  return (
    <div className="home">
      <Banner title={featuredTitle} />
      
      <div className="home-content">
        {recentTitles.length > 0 && (
          <MovieRow title="Adicionados Recentemente" movies={recentTitles} />
        )}
        
        {popularTitles.length > 0 && (
          <MovieRow title="Populares no mini-flix" movies={popularTitles} />
        )}
        
        {allTitles.length > 0 && (
          <MovieRow title="Catálogo Completo" movies={allTitles} />
        )}
        
        {titles.length === 0 && (
          <div className="home-empty">
            <h2>Nenhum título disponível</h2>
            <p>O catálogo está vazio no momento.</p>
          </div>
        )}
      </div>
    </div>
  )
}
