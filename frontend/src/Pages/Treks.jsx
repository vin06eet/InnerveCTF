import React, { useState, useEffect, useMemo } from 'react';
import { useNavigate } from 'react-router-dom';
import supabase from '../config/supabaseClient';
import { useCookies } from 'react-cookie';
import { motion } from 'framer-motion';
import FloatingIsland from '../components/FloatingIsland';
import ConnectingPaths from '../components/ConnectingPaths';
import CharacterReveal from '../components/CharacterReveal';

export default function Treks() {
  const [cookies] = useCookies(['userId']);
  const navigate = useNavigate();
  const [treks, setTreks] = useState([]);
  const [trekProgress, setTrekProgress] = useState({});
  const [loading, setLoading] = useState(true);
  const userId = cookies.userId;

  useEffect(() => {
    if (!userId) {
      navigate('/auth');
      return;
    }
    fetchTreksAndProgress();
  }, [userId]);

  const fetchTreksAndProgress = async () => {
    try {
      // Fetch all treks
      const { data: treksData, error: treksError } = await supabase
        .from('treks')
        .select('*')
        .order('display_order');

      if (treksError) throw treksError;

      // Fetch user's progress for each trek
      const { data: progressData, error: progressError } = await supabase
        .from('trek_progress')
        .select('trek_id, total_points, questions_solved, current_league_id')
        .eq('team_id', userId);

      if (progressError) throw progressError;

      // Convert progress to a map for easy lookup
      const progressMap = {};
      progressData?.forEach(p => {
        progressMap[p.trek_id] = p;
      });

      setTreks(treksData);
      setTrekProgress(progressMap);
      setLoading(false);
    } catch (error) {
      console.error('Error fetching treks:', error);
      setLoading(false);
    }
  };

  const handleTrekClick = (trek) => {
    const slug = trek.name === 'ML' ? 'cp' : trek.name.toLowerCase();
    navigate(`/trek/${slug}`, { state: { trekId: trek.id } });
  };

  const islands = useMemo(() => {
    const positions = {
      Dev: { x: 16, y: 28 },
      ML: { x: 44, y: 28 },
      DSA: { x: 26, y: 62 },
      Systems: { x: 64, y: 62 }
    };

    return treks
      .filter((trek) => ['Dev', 'DSA', 'ML', 'Systems'].includes(trek.name))
      .map((trek, index) => {
        const pos = positions[trek.name] || { x: 10 + index * 20, y: 30 + index * 10 };
        const label = trek.name;
        return {
          id: trek.id,
          name: trek.name,
          label,
          x: pos.x,
          y: pos.y,
          image: '/221b.png'
        };
      });
  }, [treks]);

  if (loading) {
    return (
      <div className="min-h-screen" style={{
        backgroundImage: `linear-gradient(to bottom, rgba(0, 0, 0, 0.85), rgba(0, 0, 0, 0.75)), url('/img.jpg')`,
        backgroundSize: 'cover',
        backgroundPosition: 'center',
        backgroundAttachment: 'fixed'
      }}>
        <div className="flex items-center justify-center min-h-screen">
          <div className="text-amber-500 text-2xl font-serif">Loading Treks...</div>
        </div>
      </div>
    );
  }

  return (
    <div className="sherlock-background bg-[url('https://static.vecteezy.com/system/resources/previews/036/105/309/non_2x/ai-generated-vintage-map-of-the-world-on-the-old-paper-background-sepia-tone-ai-generated-free-photo.jpg')] bg-no-repeat bg-cover bg-center object-cover relative min-h-screen">
      <div className="absolute inset-0 bg-black bg-opacity-40" />

      {/* Character Reveal Component - Fixed Button Top Right */}
      <CharacterReveal />

      <main className="relative z-10 h-screen">
        <ConnectingPaths islands={islands} unlockedLevel={islands.length} />

        {islands.map((island) => ( 
          <FloatingIsland
            key={island.id}
            {...island}
            isUnlocked={true}
            backgroundImage={island.image}
            openModal={false}
            showLabel={true}
            label={island.label}
            onClick={() => {
              const trek = treks.find((t) => t.id === island.id);
              if (trek) handleTrekClick(trek);
            }}
          />
        ))}
      </main>

      <div className="relative z-10 max-w-7xl mx-auto px-4 pb-16">
        {/* Progress Summary - Detective Theme */}
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.5 }}
          className="mt-8 bg-gradient-to-b from-stone-900/70 to-stone-950/70 
                   backdrop-blur-md border border-amber-900/40 rounded-xl p-8 relative overflow-hidden"
        >
          <div className="absolute inset-0">
            <div className="absolute top-0 left-0 w-32 h-32 border-l-2 border-t-2 border-amber-800/20 rounded-tl-3xl" />
            <div className="absolute bottom-0 right-0 w-32 h-32 border-r-2 border-b-2 border-amber-800/20 rounded-br-3xl" />
          </div>
          
          <h3 className="text-3xl font-bold text-amber-500 mb-6 text-center font-serif relative z-10">
            Your Investigation Progress
          </h3>
          <div className="grid grid-cols-2 md:grid-cols-4 gap-6 relative z-10">
            <div className="text-center bg-black/30 rounded-lg p-4 border border-amber-900/30">
              <div className="text-4xl font-bold text-amber-500 mb-2">
                {Object.values(trekProgress).reduce((acc, p) => acc + (p.total_points || 0), 0)}
              </div>
              <div className="text-amber-300/70 text-sm font-serif">Total Points</div>
            </div>
            <div className="text-center bg-black/30 rounded-lg p-4 border border-amber-900/30">
              <div className="text-4xl font-bold text-amber-500 mb-2">
                {Object.values(trekProgress).reduce((acc, p) => acc + (p.questions_solved || 0), 0)}
              </div>
              <div className="text-amber-300/70 text-sm font-serif">Clues Solved</div>
            </div>
            <div className="text-center bg-black/30 rounded-lg p-4 border border-amber-900/30">
              <div className="text-4xl font-bold text-amber-500 mb-2">
                {Object.keys(trekProgress).length}
              </div>
              <div className="text-amber-300/70 text-sm font-serif">Treks Started</div>
            </div>
            <div className="text-center bg-black/30 rounded-lg p-4 border border-amber-900/30">
              <div className="text-4xl font-bold text-amber-500 mb-2">
                {treks.length}
              </div>
              <div className="text-amber-300/70 text-sm font-serif">Total Treks</div>
            </div>
          </div>
        </motion.div>
      </div>
    </div>
  );
}
