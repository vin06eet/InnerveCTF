import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import supabase from '../config/supabaseClient';
import { useCookies } from 'react-cookie';
import { motion } from 'framer-motion';
import { Code, Brain, Bot, Cpu, Lock, Trophy, Target } from 'lucide-react';

const trekIcons = {
  'Dev': Code,
  'DSA': Brain,
  'ML': Bot,
  'Systems': Cpu
};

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
    navigate(`/trek/${trek.name.toLowerCase()}`, { state: { trekId: trek.id } });
  };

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
    <div className="min-h-screen" style={{
      backgroundImage: `linear-gradient(to bottom, rgba(0, 0, 0, 0.85), rgba(0, 0, 0, 0.75)), url('/img.jpg')`,
      backgroundSize: 'cover',
      backgroundPosition: 'center',
      backgroundAttachment: 'fixed'
    }}>
      <div className="max-w-7xl mx-auto py-12 px-4 mt-8">
        {/* Header - Detective Theme */}
        <motion.div
          initial={{ opacity: 0, y: -20 }}
          animate={{ opacity: 1, y: 0 }}
          className="text-center mb-16"
        >
          <h1 className="text-6xl font-bold mb-4 font-serif" style={{ color: '#D4AF37' }}>
            The Investigation Paths
          </h1>
          <p className="text-xl text-amber-200 font-serif italic">
            "Every great detective follows a trail of clues..."
          </p>
        </motion.div>

        {/* Trek Cards Grid - Matching Map style */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-8">
          {treks.map((trek, index) => {
            const Icon = trekIcons[trek.name] || Code;
            const points = trekProgress[trek.id]?.total_points || 0;
            const questionsSolved = trekProgress[trek.id]?.questions_solved || 0;
            
            return (
              <motion.div
                key={trek.id}
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: index * 0.1 }}
                onClick={() => handleTrekClick(trek)}
                className="cursor-pointer group"
              >
                <div className="relative overflow-hidden bg-gradient-to-b from-stone-900/70 to-stone-950/70 
                               backdrop-blur-md border border-amber-900/40 rounded-xl 
                               hover:border-amber-500/60 hover:shadow-2xl hover:shadow-amber-900/20
                               transition-all duration-500 p-6 h-full">
                  {/* Decorative corners */}
                  <div className="absolute top-0 left-0 w-20 h-20 border-l-2 border-t-2 border-amber-800/30 rounded-tl-2xl" />
                  <div className="absolute bottom-0 right-0 w-20 h-20 border-r-2 border-b-2 border-amber-800/30 rounded-br-2xl" />
                  
                  {/* Trek Icon */}
                  <div className="flex justify-center mb-6 relative z-10">
                    <div className="w-24 h-24 rounded-full bg-gradient-to-br from-amber-900/50 to-amber-950/50 
                                  border-2 border-amber-700/50 flex items-center justify-center
                                  group-hover:border-amber-500 group-hover:shadow-lg group-hover:shadow-amber-600/50
                                  transition-all duration-500">
                      <Icon className="w-12 h-12 text-amber-500 group-hover:text-amber-400 transition-colors" />
                    </div>
                  </div>

                  {/* Trek Name */}
                  <h2 className="text-2xl font-bold text-amber-500 text-center mb-3 font-serif group-hover:text-amber-400 transition-colors">
                    {trek.name}
                  </h2>

                  {/* Trek Description */}
                  <p className="text-amber-200/70 text-sm text-center mb-6 min-h-[40px] font-serif italic">
                    {trek.description}
                  </p>

                  {/* Progress Stats */}
                  <div className="space-y-3 mt-4 mb-4">
                    <div className="flex items-center justify-between text-sm bg-black/30 rounded-lg px-3 py-2">
                      <span className="text-amber-300/70 font-serif">Points:</span>
                      <span className="text-amber-400 font-bold flex items-center gap-1">
                        <Trophy className="w-4 h-4 text-amber-500" />
                        {points}
                      </span>
                    </div>
                    <div className="flex items-center justify-between text-sm bg-black/30 rounded-lg px-3 py-2">
                      <span className="text-amber-300/70 font-serif">Solved:</span>
                      <span className="text-amber-400 font-bold flex items-center gap-1">
                        <Target className="w-4 h-4 text-amber-500" />
                        {questionsSolved}
                      </span>
                    </div>
                  </div>

                  {/* Start Button */}
                  <button className="w-full mt-4 py-3 rounded-lg bg-gradient-to-r from-amber-900/80 to-amber-800/80 
                                   text-amber-100 font-bold font-serif border border-amber-700/50
                                   hover:from-amber-800 hover:to-amber-700 hover:border-amber-500
                                   hover:shadow-lg hover:shadow-amber-600/30
                                   transition-all duration-300">
                    {points > 0 ? 'Continue Investigation' : 'Begin Trek'}
                  </button>
                </div>
              </motion.div>
            );
          })}
        </div>

        {/* Progress Summary - Detective Theme */}
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.5 }}
          className="mt-16 bg-gradient-to-b from-stone-900/70 to-stone-950/70 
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
