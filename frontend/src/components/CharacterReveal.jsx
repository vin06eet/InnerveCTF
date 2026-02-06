import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Trophy, Film, Lock } from 'lucide-react';
import supabase from '../config/supabaseClient';
import { useCookies } from 'react-cookie';
import EmblemAnimation from './EmblemAnimation';

export default function CharacterReveal() {
  const [cookies] = useCookies(['userId']);
  const userId = cookies.userId;
  const [unlockedMovies, setUnlockedMovies] = useState([]);
  const [showFinalModal, setShowFinalModal] = useState(false);
  const [showLockedModal, setShowLockedModal] = useState(false);
  const [characterAnswer, setCharacterAnswer] = useState('');
  const [hasRevealed, setHasRevealed] = useState(false);
  const [revealData, setRevealData] = useState(null);
  const [showEmblemAnimation, setShowEmblemAnimation] = useState(false);

  useEffect(() => {
    if (!userId) return;
    fetchUnlockedMovies();
    checkCharacterReveal();
  }, [userId]);

  const fetchUnlockedMovies = async () => {
    try {
      const { data, error } = await supabase
        .from('trek_movies')
        .select('*')
        .eq('team_id', userId);

      if (error) throw error;
      setUnlockedMovies(data || []);
    } catch (error) {
      console.error('Error fetching movies:', error);
    }
  };

  const checkCharacterReveal = async () => {
    try {
      const { data, error } = await supabase
        .from('character_reveals')
        .select('*')
        .eq('team_id', userId)
        .maybeSingle();

      if (error && error.code !== 'PGRST116') throw error;
      
      if (data) {
        setHasRevealed(true);
        setRevealData(data);
      }
    } catch (error) {
      console.error('Error checking character reveal:', error);
    }
  };

  const handleCharacterSubmit = async () => {
    if (!characterAnswer.trim()) {
      alert('❌ Please enter your deduction!');
      return;
    }

    try {
      // SECURE: Validate character name on backend (prevents answer exposure)
      const { data: validationData, error: validationError } = await supabase
        .rpc('validate_character_name', {
          p_trek_name: 'movies', // Currently hardcoded for movies trek
          p_character_name: characterAnswer.trim()
        });

      if (validationError) {
        console.error('Validation error:', validationError);
        alert('Validation failed. Please try again.');
        return;
      }

      if (!validationData.valid) {
        alert('❌ Incorrect! The detective still eludes you...');
        return;
      }

      // Save the reveal with validated character name
      const { data, error } = await supabase
        .from('character_reveals')
        .insert({
          team_id: userId,
          trek_id: validationData.trek_id,
          character_name: validationData.character_name,
          revealed_at: new Date().toISOString()
        })
        .select()
        .single();

      if (error) throw error;

      setRevealData(data);
      setHasRevealed(true);
      setShowFinalModal(false); // Close the modal
      setShowEmblemAnimation(true); // Show emblem animation
      
      // Hide animation after it completes (approximately 10 seconds)
      setTimeout(() => {
        setShowEmblemAnimation(false);
      }, 10000);
    } catch (error) {
      console.error('Error submitting character:', error);
      alert('Submission failed. Please try again.');
    }
  };

  // PRODUCTION: Final Clue only unlocks after 4000 points in ML, Dev, and Systems treks (not DSA)
  // User must unlock movies in Dev + ML + Systems (3 movies total)
  // Excludes DSA trek (movie_number 4)
  const canRevealCharacter = unlockedMovies.filter(m => m.movie_number !== 4).length === 3;

  const handleButtonClick = () => {
    if (canRevealCharacter && !hasRevealed) {
      setShowFinalModal(true);
    } else if (!hasRevealed) {
      setShowLockedModal(true);
    }
  };

  return (
    <>
      {/* Emblem Animation Overlay */}
      <AnimatePresence>
        {showEmblemAnimation && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="fixed inset-0 z-[100]"
          >
            <EmblemAnimation />
          </motion.div>
        )}
      </AnimatePresence>

      {/* Top Right Button - Always Visible */}
      {!hasRevealed && (
        <motion.button
          initial={{ opacity: 0, x: 20 }}
          animate={{ opacity: 1, x: 0 }}
          onClick={handleButtonClick}
          disabled={!canRevealCharacter}
          className={`fixed top-24 right-6 z-40 px-6 py-3 rounded-lg font-bold font-serif
                   border-2 transition-all duration-300 shadow-xl flex items-center gap-2
                   ${canRevealCharacter 
                     ? 'bg-gradient-to-r from-amber-500 to-amber-600 text-black border-amber-400 hover:from-amber-400 hover:to-amber-500 hover:shadow-2xl hover:shadow-amber-500/50 cursor-pointer animate-pulse' 
                     : 'bg-stone-900/80 text-amber-600/50 border-stone-700/50 cursor-not-allowed backdrop-blur-sm'
                   }`}
        >
          {canRevealCharacter ? (
            <>
              <Film className="w-5 h-5" />
              The Final Clue
            </>
          ) : (
            <>
              <Lock className="w-5 h-5" />
              Sealed Case File
            </>
          )}
        </motion.button>
      )}

      {/* Success Display - Top Right */}
      {hasRevealed && revealData && (
        <motion.div
          initial={{ opacity: 0, x: 20 }}
          animate={{ opacity: 1, x: 0 }}
          className="fixed top-24 right-6 z-40 bg-gradient-to-b from-stone-900/95 to-stone-950/95 
                   backdrop-blur-md border-2 border-amber-600/70 rounded-xl p-4 shadow-2xl max-w-xs"
        >
          <div className="text-center">
            <Trophy className="w-10 h-10 text-amber-400 mx-auto mb-2" />
            <h3 className="text-xl font-bold text-amber-400 font-serif mb-1">
              Case Closed!
            </h3>
            <p className="text-sm text-amber-200 font-serif">
              <span className="text-amber-100 font-bold">{revealData.character_name}</span>
            </p>
            <p className="text-amber-300/70 font-serif italic text-xs mt-1">
              Mystery Solved ✓
            </p>
          </div>
        </motion.div>
      )}

      {/* Locked Modal - Sherlock Theme */}
      <AnimatePresence>
        {showLockedModal && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="fixed inset-0 bg-black bg-opacity-90 z-50 flex items-center justify-center p-4"
            onClick={() => setShowLockedModal(false)}
          >
            <motion.div
              initial={{ scale: 0.9, y: 20 }}
              animate={{ scale: 1, y: 0 }}
              exit={{ scale: 0.9, y: 20 }}
              onClick={(e) => e.stopPropagation()}
              className="bg-gradient-to-b from-stone-900/95 to-stone-950/95 
                       backdrop-blur-md border-2 border-stone-700/70 rounded-xl 
                       p-8 max-w-2xl w-full relative shadow-2xl"
            >
              {/* Decorative corners */}
              <div className="absolute top-0 left-0 w-24 h-24 border-l-2 border-t-2 border-stone-700/50 rounded-tl-2xl pointer-events-none" />
              <div className="absolute bottom-0 right-0 w-24 h-24 border-r-2 border-b-2 border-stone-700/50 rounded-br-2xl pointer-events-none" />
              
              <div className="text-center mb-6 relative z-10">
                <Lock className="w-20 h-20 text-stone-500 mx-auto mb-4" />
                <h2 className="text-4xl font-bold text-stone-400 font-serif mb-3">
                  Sealed Case File
                </h2>
                <p className="text-xl text-stone-500 font-serif italic mb-4">
                  "Patience, my dear Watson..."
                </p>
              </div>

              <div className="bg-black/40 rounded-lg p-6 border border-stone-800/50 relative z-10 mb-6">
                <p className="text-amber-400/80 font-serif text-lg mb-4 text-center">
                  This investigation requires <span className="font-bold text-amber-300">THREE pieces of evidence</span>.
                </p>
                
                <div className="grid grid-cols-3 gap-3 mb-4">
                  {['ML Trek', 'Dev Trek', 'Systems Trek'].map((trek, idx) => {
                    // Map to correct movie numbers: ML=1, Dev=2, Systems=3
                    const movieNumber = idx + 1;
                    const isUnlocked = unlockedMovies.some(m => m.movie_number === movieNumber);
                    return (
                      <div 
                        key={idx}
                        className={`p-3 rounded border text-center font-serif ${
                          isUnlocked 
                            ? 'bg-amber-950/30 border-amber-800/50 text-amber-400' 
                            : 'bg-stone-900/30 border-stone-800/50 text-stone-600'
                        }`}
                      >
                        {isUnlocked ? '✓' : '🔒'} {trek}
                      </div>
                    );
                  })}
                </div>

                <div className="text-center">
                  <p className="text-stone-400 font-serif text-sm mb-2">
                    Evidence Collected: <span className="text-amber-400 font-bold">{unlockedMovies.filter(m => m.movie_number !== 4).length}/3</span>
                  </p>
                  <p className="text-stone-500 font-serif italic text-xs">
                    Reach 4000 points in each trek to unlock their movie clue
                  </p>
                </div>
              </div>

              <div className="bg-stone-950/50 rounded-lg p-4 border border-stone-800/30 relative z-10">
                <p className="text-stone-400 font-serif italic text-center text-sm leading-relaxed">
                  "The case remains sealed until all evidence is gathered. Return once you've unlocked all four cinematic mysteries, and the final truth shall be revealed."
                </p>
                <p className="text-stone-500 font-serif text-xs text-center mt-2">
                  - From the files of 221B Baker Street
                </p>
              </div>

              <button
                onClick={() => setShowLockedModal(false)}
                className="mt-6 w-full py-3 rounded-lg bg-stone-800/80 text-stone-300
                         font-bold font-serif border border-stone-700/50
                         hover:bg-stone-700/80 hover:border-stone-600/50
                         transition-all duration-300 relative z-10"
              >
                Return to Investigation
              </button>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>

      {/* Final Character Modal */}
      <AnimatePresence>
        {showFinalModal && !hasRevealed && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="fixed inset-0 bg-black bg-opacity-95 z-50 flex items-center justify-center p-4 overflow-y-auto"
            onClick={() => setShowFinalModal(false)}
          >
            <motion.div
              initial={{ scale: 0.9, y: 20 }}
              animate={{ scale: 1, y: 0 }}
              exit={{ scale: 0.9, y: 20 }}
              onClick={(e) => e.stopPropagation()}
              className="bg-gradient-to-b from-stone-900/95 to-stone-950/95 
                       backdrop-blur-md border-2 border-amber-600/70 rounded-xl 
                       p-8 max-w-4xl w-full relative shadow-2xl shadow-amber-900/50 my-8 max-h-[90vh] overflow-y-auto"
            >
              {/* Decorative corners */}
              <div className="absolute top-0 left-0 w-24 h-24 border-l-2 border-t-2 border-amber-700/50 rounded-tl-2xl pointer-events-none" />
              <div className="absolute bottom-0 right-0 w-24 h-24 border-r-2 border-b-2 border-amber-700/50 rounded-br-2xl pointer-events-none" />
              
              <div className="text-center mb-6 relative z-10">
                <Film className="w-20 h-20 text-amber-400 mx-auto mb-4 animate-pulse" />
                <h2 className="text-4xl font-bold text-amber-400 font-serif mb-3">
                  The Final Deduction
                </h2>
                <p className="text-xl text-amber-200 font-serif italic mb-2">
                  "The truth lies in plain sight..."
                </p>
                <p className="text-amber-300/80 font-serif text-sm">
                  Three pieces of evidence. One hidden truth. What connects them all?
                </p>
              </div>

              {/* Movie Grid - No labels */}
              <div className="mb-6 relative z-10">
                {/* First Row - 2 images */}
                <div className="grid grid-cols-2 gap-4 mb-4">
                  {[
                    { img: '/ml-movie.png' },
                    { img: '/systems-movie.png' }
                  ].map((movie, idx) => (
                    <div key={idx} className="bg-black/40 rounded-lg p-3 border border-amber-900/50 hover:border-amber-700/70 transition-all">
                      <div className="bg-gradient-to-br from-amber-900/30 to-stone-900/40 rounded overflow-hidden border border-amber-800/30 justify-center align-middle">
                        <img
                          src={movie.img}
                          alt={`Evidence ${idx + 1}`}
                          className="w-full h-auto object-contain"
                          onError={(e) => {
                            e.target.style.display = 'none';
                            const parent = e.target.parentElement;
                            parent.innerHTML = `
                              <div class="flex items-center justify-center p-8">
                                <svg class="w-16 h-16 text-amber-600/50" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 4v16M17 4v16M3 8h4m10 0h4M3 12h18M3 16h4m10 0h4M4 20h16a1 1 0 001-1V5a1 1 0 00-1-1H4a1 1 0 00-1 1v14a1 1 0 001 1z"></path>
                                </svg>
                              </div>
                            `;
                          }}
                        />
                      </div>
                    </div>
                  ))}
                </div>
                
                {/* Second Row - 1 centered image */}
                <div className="flex justify-center">
                  <div className="w-1/2 bg-black/40 rounded-lg p-3 border border-amber-900/50 hover:border-amber-700/70 transition-all">
                    <div className="bg-gradient-to-br from-amber-900/30 to-stone-900/40 rounded overflow-hidden border border-amber-800/30">
                      <img
                        src="/dev-movie.png"
                        alt="Evidence 3"
                        className="w-full h-auto object-contain"
                        onError={(e) => {
                          e.target.style.display = 'none';
                          const parent = e.target.parentElement;
                          parent.innerHTML = `
                            <div class="flex items-center justify-center p-8">
                              <svg class="w-16 h-16 text-amber-600/50" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 4v16M17 4v16M3 8h4m10 0h4M3 12h18M3 16h4m10 0h4M4 20h16a1 1 0 001-1V5a1 1 0 00-1-1H4a1 1 0 00-1 1v14a1 1 0 001 1z"></path>
                              </svg>
                            </div>
                          `;
                        }}
                      />
                    </div>
                  </div>
                </div>
              </div>

              {/* Detective Quote */}
              <div className="bg-amber-950/30 rounded-lg p-4 mb-6 border border-amber-800/40 relative z-10">
                <p className="text-amber-300/90 font-serif italic text-center text-sm leading-relaxed">
                  "You have all the information you need. Observe carefully what binds these mysteries together..."
                </p>
                <p className="text-amber-500/70 font-serif text-xs text-center mt-2">
                  - The Hidden Connection
                </p>
              </div>

              {/* Character Input */}
              <div className="bg-black/40 rounded-lg p-6 mb-6 border border-amber-900/50 relative z-10">
                <label className="block text-amber-400 text-xl font-bold mb-3 font-serif text-center">
                  🎭 The Common Thread
                </label>
                <p className="text-amber-300/80 font-serif text-center mb-4 text-sm">
                  What is the singular connection between these three pieces of evidence?
                </p>
                <input
                  type="text"
                  value={characterAnswer}
                  onChange={(e) => setCharacterAnswer(e.target.value)}
                  placeholder="Enter your deduction..."
                  className="w-full px-4 py-3 bg-stone-950/80 border-2 border-amber-800/50 
                           rounded-lg text-amber-100 placeholder-amber-700/50 
                           focus:border-amber-500 focus:outline-none focus:ring-2 focus:ring-amber-600/30
                           font-serif text-lg transition-all"
                  onKeyPress={(e) => {
                    if (e.key === 'Enter') {
                      handleCharacterSubmit();
                    }
                  }}
                />
                <p className="text-amber-500/60 text-sm mt-3 font-serif italic text-center">
                  💡 The answer lies not in what you see, but in who connects them all...
                </p>
              </div>

              {/* Submit Button */}
              <button
                onClick={handleCharacterSubmit}
                className="w-full py-4 rounded-lg bg-gradient-to-r from-amber-800 to-amber-700 
                         text-amber-100 font-bold text-lg font-serif border-2 border-amber-600
                         hover:from-amber-700 hover:to-amber-600 hover:border-amber-500
                         hover:shadow-lg hover:shadow-amber-600/50
                         transition-all duration-300 relative z-10"
              >
                🔍 Submit Final Deduction
              </button>

              <div className="mt-4 text-center relative z-10">
                <button
                  onClick={() => setShowFinalModal(false)}
                  className="text-amber-500/60 hover:text-amber-400/80 text-sm font-serif italic transition-colors"
                >
                  Return to investigation...
                </button>
              </div>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>
    </>
  );
}
